import { useCallback, useEffect, useState, type ReactNode } from 'react';
import { me as demoMe, posts as seed } from '../data';
import * as I from '../icons';
import { fetchNui } from '../nui';
import { useStore } from '../store';
import { Avatar, Icon, Search, ShareSheet, SkeletonList, Spacer, bgOf } from '../ui';
import { CameraSheet, PhotoPicker } from '../ui/camera';

type Post = { key: number; id: number; name: string; handle: string; initials: string; avatar?: string; time: string; text: string; rts: number; favs: number; faved?: boolean; rted?: boolean; saved?: boolean; photo?: string; place?: string; repost?: string; replyTo?: string };
type Profile = { id?: number; name: string; handle: string; initials: string; bio: string; photo?: string; following: number; followers: number; isFollowing?: boolean; hidden?: 'mute' | 'block' | null; biz?: boolean };
type Notif = { kind: 'fav' | 'reply' | 'rt' | 'follow'; name: string; handle: string; photo?: string; snippet?: string; time: string };
type Tab = 'hjem' | 'varsler' | 'utforsk' | 'meg';
type ListView = 'bokmerker' | 'dempet' | 'blokkert';
const RED = 'var(--app)';
const hair = { borderBottom: '1px solid var(--line)' };
const initialsOf = (n: string) => n.split(' ').map((w) => w[0] ?? '').join('').slice(0, 2).toUpperCase();
const ago = (ts: number) => {
  const d = Math.max(0, Date.now() / 1000 - ts);
  if (d < 60) return 'nå';
  if (d < 3600) return `${Math.floor(d / 60)}m`;
  if (d < 86400) return `${Math.floor(d / 3600)}t`;
  if (d < 172800) return 'I går';
  return new Date(ts * 1000).toLocaleDateString('nb-NO', { day: 'numeric', month: 'short' });
};

// Fra serveren til det UI-en viser.
type ServerPost = { key: number; id: number; name: string; handle: string; avatar?: string; ts: number; text: string; photo?: string; place?: string; replyTo?: string; favs: number; rts: number; faved: boolean; rted: boolean; saved: boolean; repost?: string };
const toPost = (p: ServerPost): Post => ({ ...p, initials: initialsOf(p.name), time: ago(p.ts) });
type ServerProfile = Omit<Profile, 'initials'>;
const toProfile = (p: ServerProfile): Profile => ({ ...p, initials: initialsOf(p.name) });

// Testdata i nettleseren.
const PEOPLE: Profile[] = [
  { name: 'Emma V.', handle: '@emmav', initials: 'EV', bio: 'Fotograf. Bygdøy og omegn.', following: 210, followers: 1840 },
  { name: 'Amir K.', handle: '@amirk', initials: 'AK', bio: 'Kaffe, biler og Grünerløkka.', following: 88, followers: 412 },
  { name: 'Oslo Bilpleie', handle: '@oslobilpleie', initials: 'OB', bio: 'Polering og service. Åpent 08–22.', following: 12, followers: 960 },
  { name: 'Mia Berg', handle: '@miaberg', initials: 'MB', bio: 'Karl Johan er min stue.', following: 301, followers: 655 },
];
const DEMO_TOPICS = [{ tag: '#AkerBrygge', n: 128 }, { tag: '#Holmenkollen', n: 86 }, { tag: '#Grünerløkka', n: 64 }];
const DEMO_NOTIFS: Notif[] = [
  { kind: 'fav', name: 'Emma V.', handle: '@emmav', snippet: 'Noen som skal på Holmenkollen i kveld?', time: '4m' },
  { kind: 'reply', name: 'Amir K.', handle: '@amirk', snippet: 'Jeg blir med, møtes ved T-banen?', time: '12m' },
  { kind: 'follow', name: 'Oslo Bilpleie', handle: '@oslobilpleie', time: '3t' },
];
const NOTIF_ICON = { fav: I.faStar, reply: I.faReply, rt: I.faRetweet, follow: I.faUserPlus };
const NOTIF_TEXT = { fav: 'likte innlegget ditt', reply: 'svarte deg', rt: 'delte innlegget ditt', follow: 'begynte å følge deg' };
const demoPosts = (): Post[] => (seed as unknown as Omit<Post, 'id' | 'key'>[]).map((p, i) => ({ ...p, id: i + 1, key: i + 1 }));
const DEMO_ACCOUNTS: Profile[] = [
  { id: 1, name: demoMe.name, handle: demoMe.handle, initials: demoMe.initials, bio: 'Oslo. Biler og god mat.', following: 142, followers: 318 },
  { id: 2, name: 'Oslo Bilpleie', handle: '@oslobilpleie', initials: 'OB', bio: 'Polering og service. Åpent 08–22.', following: 12, followers: 960, biz: true },
];

export default function Lifeinvader() {
  const { ask, showToast, live } = useStore();
  const [accounts, setAccounts] = useState<Profile[] | null>(live ? null : DEMO_ACCOUNTS);
  const [active, setActive] = useState(0);
  const profile = accounts?.[active];
  const acc = profile?.id;
  const [feed, setFeed] = useState<Post[] | null>(live ? null : demoPosts());
  const [mePosts, setMePosts] = useState<Post[]>([]);
  const [tab, setTab] = useState<Tab>('hjem');
  const [compose, setCompose] = useState<null | { replyTo?: string }>(null);
  const [menu, setMenu] = useState(false);
  const [list, setList] = useState<ListView | null>(null);
  const [editing, setEditing] = useState(false);
  const [viewing, setViewing] = useState<{ profile: Profile; posts: Post[] } | null>(null);
  const [share, setShare] = useState<Post | null>(null);

  // Oppstart: kontoene (personlig + bedrift), så feeden for den aktive.
  useEffect(() => {
    if (!live) return;
    fetchNui<ServerProfile[] | false>('liInit').then((r) => setAccounts(r ? r.map(toProfile) : []));
  }, [live]);
  const loadFeed = useCallback(() => {
    if (!live || !acc) return;
    fetchNui<ServerPost[] | false>('liFeed', { account: acc }).then((r) => setFeed(r ? r.map(toPost) : []));
  }, [live, acc]);
  const loadMe = useCallback(() => {
    if (!live || !acc) return;
    fetchNui<{ profile: ServerProfile; posts: ServerPost[] } | false>('liProfile', { account: acc }).then((r) => {
      if (!r) return;
      setMePosts(r.posts.map(toPost));
      setAccounts((a) => a && a.map((x, i) => (i === active ? toProfile(r.profile) : x)));
    });
  }, [live, acc, active]);
  useEffect(() => { loadFeed(); }, [loadFeed]);
  useEffect(() => { if (tab === 'meg') loadMe(); }, [tab, loadMe]);

  if (live && accounts && accounts.length === 0) return <div className="page"><div className="pad-top" /><Empty icon={I.faUserGroup} text="Lifeinvader er ikke tilgjengelig" /></div>;
  if (!accounts || !profile) return <div className="page"><Spacer h={60} /><div style={{ padding: 16 }}><SkeletonList rows={4} height={90} /></div></div>;

  const mine = (p: Post) => p.handle === profile.handle;
  const updateAll = (id: number, fn: (p: Post) => Post) => {
    setFeed((ps) => ps && ps.map((p) => (p.id === id ? fn(p) : p)));
    setMePosts((ps) => ps.map((p) => (p.id === id ? fn(p) : p)));
    setViewing((v) => v && { ...v, posts: v.posts.map((p) => (p.id === id ? fn(p) : p)) });
  };
  const call = (name: string, data: Record<string, unknown>) => (live ? fetchNui(name, { account: acc, ...data }) : Promise.resolve(true));
  const openProfile = async (handle: string) => {
    if (handle === profile.handle) return setTab('meg');
    if (!live) {
      const p = PEOPLE.find((x) => x.handle === handle);
      if (p) setViewing({ profile: p, posts: (feed ?? []).filter((x) => x.handle === handle) });
      return;
    }
    const r = await fetchNui<{ profile: ServerProfile; posts: ServerPost[] } | false>('liProfile', { account: acc, handle });
    if (r) setViewing({ profile: toProfile(r.profile), posts: r.posts.map(toPost) });
  };
  const actions: Actions = {
    reply: (p) => setCompose({ replyTo: p.handle }),
    // Serveren sier nei hvis kontoen har blokkert deg: da rulles endringen tilbake.
    rt: (p) => {
      updateAll(p.id, (x) => ({ ...x, rted: !x.rted, rts: x.rts + (x.rted ? -1 : 1) }));
      call('liRepost', { post: p.id, on: !p.rted }).then((ok) => { if (!ok) { updateAll(p.id, (x) => ({ ...x, rted: p.rted, rts: p.rts })); showToast('Du kan ikke dele dette innlegget'); } });
    },
    fav: (p) => {
      updateAll(p.id, (x) => ({ ...x, faved: !x.faved, favs: x.favs + (x.faved ? -1 : 1) }));
      call('liLike', { post: p.id, on: !p.faved }).then((ok) => { if (!ok) { updateAll(p.id, (x) => ({ ...x, faved: p.faved, favs: p.favs })); showToast('Du kan ikke like dette innlegget'); } });
    },
    save: (p) => { updateAll(p.id, (x) => ({ ...x, saved: !x.saved })); call('liBookmark', { post: p.id, on: !p.saved }); showToast(p.saved ? 'Fjernet fra bokmerker' : 'Lagt i bokmerker'); },
    share: (p) => setShare(p),
    del: (p) => ask('Slette innlegget?', () => {
      setFeed((ps) => ps && ps.filter((x) => x.id !== p.id));
      setMePosts((ps) => ps.filter((x) => x.id !== p.id));
      call('liDelete', { post: p.id });
    }),
    open: (p) => openProfile(p.handle),
  };

  if (compose) return (
    <Compose profile={profile} replyTo={compose.replyTo} onCancel={() => setCompose(null)} onPost={async (text, photo, place) => {
      const replyTo = compose.replyTo;
      if (!live) {
        const p: Post = { key: Date.now(), id: Date.now(), initials: profile.initials, name: profile.name, handle: profile.handle, time: 'nå', text, photo, place, rts: 0, favs: 0, replyTo };
        setFeed((f) => [p, ...(f ?? [])]); setCompose(null); return;
      }
      const r = await fetchNui<ServerPost | { error: string } | false>('liPost', { account: acc, text, photo, place, replyTo });
      if (!r || 'error' in r) return showToast(r && 'error' in r ? (r.error === 'blokkert' ? 'Du kan ikke svare denne kontoen' : 'Vent litt før du poster igjen') : 'Kunne ikke dele innlegget');
      setFeed((f) => [toPost(r), ...(f ?? [])]);
      setCompose(null);
    }} />
  );
  if (editing) return <EditProfile profile={profile} onBack={() => setEditing(false)} onSave={async (p) => {
    if (!live) { setAccounts(accounts.map((x, i) => (i === active ? p : x))); setEditing(false); return; }
    const r = await fetchNui<ServerProfile | { error: string } | false>('liSaveProfile', { account: acc, name: p.name, handle: p.handle, bio: p.bio, photo: p.photo ?? false });
    if (!r || 'error' in r) return showToast(r && 'error' in r ? ({ opptatt: 'Brukernavnet er tatt', ikke_sjef: 'Bare sjefen kan endre bedriftsprofilen', ugyldig: 'Navn og brukernavn må fylles ut (minst tre tegn)' }[r.error] ?? 'Kunne ikke lagre profilen') : 'Kunne ikke lagre profilen');
    setAccounts(accounts.map((x, i) => (i === active ? toProfile(r) : x)));
    setEditing(false);
  }} />;
  if (list) return <Lists view={list} account={acc} posts={feed ?? []} mine={mine} a={actions} onBack={() => setList(null)} />;
  if (menu) return <Menu accounts={accounts} active={active} onBack={() => setMenu(false)} onEdit={() => { setMenu(false); setEditing(true); }}
    onSwitch={(k) => { setActive(k); setMenu(false); setTab('hjem'); setFeed(live ? null : demoPosts()); showToast(`Du er nå ${accounts[k].handle}`); }} onList={(l) => { setMenu(false); setList(l); }} />;
  if (viewing) {
    const v = viewing.profile;
    const isMuted = v.hidden === 'mute', isBlocked = v.hidden === 'block', following = !!v.isFollowing;
    const setV = (p: Partial<Profile>) => setViewing((x) => x && { ...x, profile: { ...x.profile, ...p } });
    return (
      <div className="page">
        <Spacer h={48} />
        <div className="row gap12" style={{ height: 52, padding: '0 16px', flex: 'none', ...hair }}>
          <button aria-label="Tilbake" className="back" onClick={() => setViewing(null)}><Icon i={I.faArrowLeft} /></button><span className="t-m fill">{v.name}</span>
          <button aria-label={isMuted ? 'Opphev demping' : 'Demp'} className="back" onClick={() => { setV({ hidden: isMuted ? null : 'mute' }); call('liHide', { handle: v.handle, kind: 'mute', on: !isMuted }); showToast(isMuted ? 'Dempingen er opphevet' : `${v.handle} er dempet`); }} style={{ color: isMuted ? RED : undefined }}><Icon i={I.faVolumeXmark} /></button>
          <button aria-label={isBlocked ? 'Opphev blokkering' : 'Blokker'} className="back" style={{ color: isBlocked ? RED : undefined }}
            onClick={() => (isBlocked
              ? (setV({ hidden: null }), call('liHide', { handle: v.handle, kind: 'block', on: false }), showToast('Blokkeringen er opphevet'))
              : ask(`Blokkere ${v.handle}?`, () => { setV({ hidden: 'block', isFollowing: false }); call('liHide', { handle: v.handle, kind: 'block', on: true }); showToast(`${v.handle} er blokkert`); }, 'Blokker'))}>
            <Icon i={I.faBan} />
          </button>
        </div>
        <div className="col fill" style={{ overflowY: 'auto', paddingBottom: 44 }}>
          <ProfileHead p={v} action={isBlocked ? <span className="chip" style={{ color: RED, fontWeight: 600 }}>Blokkert</span> : (
            <button className="chip" onClick={() => { setV({ isFollowing: !following, followers: v.followers + (following ? -1 : 1) }); call('liFollow', { handle: v.handle, on: !following }); }}
              style={following ? { background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--line)' } : { background: RED, color: '#fff', fontWeight: 600 }}>
              {following ? 'Følger' : 'Følg'}
            </button>
          )} />
          {isBlocked ? <Empty icon={I.faBan} text="Du har blokkert denne kontoen" /> : viewing.posts.map((p) => <PostRow key={p.key} p={p} own={false} a={actions} />)}
          {!isBlocked && viewing.posts.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen innlegg ennå</div>}
        </div>
      </div>
    );
  }

  const shown = (feed ?? []).filter((p) => live || true);
  return (
    <div className="page">
      <Spacer h={48} />
      <div className="row" style={{ height: 52, padding: '0 16px', justifyContent: 'space-between', flex: 'none', ...hair }}>
        <button aria-label="Meny" onClick={() => setMenu(true)}><Icon i={I.faBars} size={16} color="var(--ts)" /></button>
        <span style={{ fontSize: 17, fontWeight: 700 }}>{{ hjem: 'Hjem', varsler: 'Varsler', utforsk: 'Utforsk', meg: 'Meg' }[tab]}</span>
        <button aria-label="Nytt innlegg" onClick={() => setCompose({})}><Icon i={I.faFeather} size={18} color={RED} /></button>
      </div>
      <div className="col fill" style={{ overflowY: 'auto' }}>
        {tab === 'hjem' && <Feed posts={feed ? shown : null} profile={profile} a={actions} mine={mine} onCompose={() => setCompose({})} />}
        {tab === 'varsler' && <Varsler account={acc} onOpen={openProfile} />}
        {tab === 'utforsk' && <Utforsk account={acc} posts={feed ?? []} a={actions} mine={mine} onOpen={openProfile} />}
        {tab === 'meg' && (
          <>
            <ProfileHead p={profile} action={<button className="chip" onClick={() => setEditing(true)} style={{ background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--line)', fontWeight: 600 }}>Rediger profil</button>} />
            {(live ? mePosts : (feed ?? []).filter(mine)).map((p) => <PostRow key={p.key} p={p} own={mine(p)} a={actions} />)}
            {(live ? mePosts : (feed ?? []).filter(mine)).length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 30 }}>Ingen innlegg ennå</div>}
          </>
        )}
      </div>
      <div className="row" style={{ height: 60, borderTop: '1px solid var(--line)', justifyContent: 'space-around', marginBottom: 28, flex: 'none' }}>
        {([['hjem', 'Hjem', I.faHouse], ['varsler', 'Varsler', I.faAt], ['utforsk', 'Utforsk', I.faHashtag], ['meg', 'Meg', I.faUser]] as const).map(([k, l, ic]) => (
          <button key={k} className={`tab${tab === k ? ' on' : ''}`} onClick={() => { setTab(k); if (k === 'hjem') loadFeed(); }}><Icon i={ic} />{l}</button>
        ))}
      </div>
      <ShareSheet open={!!share} what="Innlegget" payload={share && { kind: 'text', text: `${share.name} ${share.handle} på Lifeinvader: ${share.text}`, photo: share.photo }} onClose={() => setShare(null)} />
    </div>
  );
}

type Actions = { reply: (p: Post) => void; rt: (p: Post) => void; fav: (p: Post) => void; save: (p: Post) => void; share: (p: Post) => void; del: (p: Post) => void; open: (p: Post) => void };

const Empty = ({ icon, text }: { icon: typeof I.faBan; text: string }) => (
  <div className="col center gap10" style={{ padding: '70px 20px', color: 'var(--tm)' }}><Icon i={icon} size={26} /><span className="t-body">{text}</span></div>
);

function Feed({ posts, profile, a, mine, onCompose }: { posts: Post[] | null; profile: Profile; a: Actions; mine: (p: Post) => boolean; onCompose: () => void }) {
  return (
    <>
      <button className="row gap12" style={{ padding: '12px 16px', flex: 'none', ...hair }} onClick={onCompose}>
        <Avatar initials={profile.initials} photo={profile.photo} size={36} square />
        <span className="fill t-body muted" style={{ textAlign: 'left' }}>Hva skjer?</span>
        <Icon i={I.faCamera} size={15} color="var(--tm)" />
      </button>
      {!posts ? <div style={{ padding: 16 }}><SkeletonList rows={4} height={90} /></div> : posts.map((p) => <PostRow key={p.key} p={p} own={mine(p)} a={a} />)}
      {posts && posts.length === 0 && <Empty icon={I.faFeather} text="Ingen innlegg ennå. Vær den første!" />}
    </>
  );
}

function PostRow({ p, own, a }: { p: Post; own: boolean; a: Actions }) {
  return (
    <div className="col gap6" style={{ padding: '12px 16px 10px', flex: 'none', ...hair }}>
      {p.repost && <span className="row gap6 t-small muted" style={{ paddingLeft: 56, fontSize: 11 }}><Icon i={I.faRetweet} size={11} />{p.repost} delte dette</span>}
      <div className="row gap12" style={{ alignItems: 'flex-start' }}>
        <button aria-label={p.name} onClick={() => a.open(p)}><Avatar initials={p.initials} photo={p.avatar} size={44} square /></button>
        <div className="col fill gap4" style={{ minWidth: 0 }}>
          <div className="row gap6"><span style={{ fontSize: 14, fontWeight: 700 }}>{p.name}</span><span className="t-small muted fill ellip">{p.handle}</span><span className="t-small muted">{p.time}</span></div>
          {p.replyTo && <span className="t-small muted">Svar til <span style={{ color: RED }}>{p.replyTo}</span></span>}
          <span className="t-body" style={{ lineHeight: 1.35, overflowWrap: 'anywhere' }}>{p.text}</span>
          {p.photo && <div className="card center" style={{ height: 130, borderRadius: 6, background: bgOf(p.photo) }} />}
          {p.place && <span className="row gap6 t-small muted"><Icon i={I.faLocationDot} size={11} />{p.place}</span>}
          <div className="row" style={{ gap: 22, paddingTop: 4, color: 'var(--tm)', fontSize: 12 }}>
            <button aria-label="Svar" className="row gap6" onClick={() => a.reply(p)}><Icon i={I.faReply} size={13} /></button>
            <button aria-label="Del videre" className="row gap6" style={{ color: p.rted ? 'var(--tp)' : undefined }} onClick={() => a.rt(p)}><Icon i={I.faRetweet} size={13} />{p.rts}</button>
            <button aria-label="Lik" className="row gap6" style={{ color: p.faved ? RED : undefined }} onClick={() => a.fav(p)}><Icon i={p.faved ? I.faStar : I.farStar} size={13} />{p.favs}</button>
            <button aria-label="Bokmerke" style={{ color: p.saved ? 'var(--tp)' : undefined }} onClick={() => a.save(p)}><Icon i={I.faBookmark} size={12} /></button>
            <button aria-label="Del" onClick={() => a.share(p)}><Icon i={I.faShareNodes} size={13} /></button>
            {own && <button aria-label="Slett" onClick={() => a.del(p)} style={{ marginLeft: 'auto' }}><Icon i={I.faTrash} size={12} /></button>}
          </div>
        </div>
      </div>
    </div>
  );
}

function ProfileHead({ p, action }: { p: Profile; action: ReactNode }) {
  return (
    <div className="col" style={{ flex: 'none', ...hair }}>
      <div style={{ height: 90, background: 'linear-gradient(135deg, var(--raised), var(--card))' }} />
      <div className="col gap6" style={{ padding: '0 16px 14px' }}>
        <div className="row" style={{ justifyContent: 'space-between', alignItems: 'flex-end', marginTop: -32 }}>
          <div style={{ borderRadius: 12, boxShadow: '0 0 0 4px var(--bg-app)' }}><Avatar initials={p.initials} photo={p.photo} size={68} square /></div>
          {action}
        </div>
        <div className="col" style={{ marginTop: 6 }}><span style={{ fontSize: 19, fontWeight: 700 }}>{p.name}</span><span className="t-small muted">{p.handle}</span></div>
        {p.bio && <span className="t-body">{p.bio}</span>}
        <div className="row gap12 t-small"><span><b style={{ color: 'var(--tp)' }}>{p.following}</b> følger</span><span><b style={{ color: 'var(--tp)' }}>{p.followers}</b> følgere</span></div>
      </div>
    </div>
  );
}

function Varsler({ account, onOpen }: { account?: number; onOpen: (h: string) => void }) {
  const live = useStore((s) => s.live);
  const [list, setList] = useState<Notif[] | null>(live ? null : DEMO_NOTIFS);
  useEffect(() => {
    if (!live || !account) return;
    fetchNui<(Omit<Notif, 'time'> & { ts: number })[] | false>('liNotifs', { account }).then((r) => setList(r ? r.map((n) => ({ ...n, time: ago(n.ts) })) : []));
  }, [live, account]);
  if (!list) return <div style={{ padding: 16 }}><SkeletonList rows={5} /></div>;
  if (list.length === 0) return <Empty icon={I.faAt} text="Ingen varsler ennå" />;
  return (
    <>
      {list.map((n, i) => (
        <button key={i} className="row gap12" onClick={() => onOpen(n.handle)} style={{ padding: '12px 16px', alignItems: 'flex-start', flex: 'none', textAlign: 'left', ...hair }}>
          <span className="center" style={{ width: 28, color: n.kind === 'fav' ? RED : 'var(--ts)', paddingTop: 2 }}><Icon i={NOTIF_ICON[n.kind] ?? I.faAt} size={15} /></span>
          <div className="col fill gap6" style={{ minWidth: 0 }}>
            <Avatar initials={initialsOf(n.name)} photo={n.photo} size={30} square />
            <span className="t-body"><b>{n.name}</b> {NOTIF_TEXT[n.kind] ?? ''}</span>
            {n.snippet && <span className="t-small muted ellip">{n.snippet}</span>}
          </div>
          <span className="t-small muted">{n.time}</span>
        </button>
      ))}
    </>
  );
}

function Utforsk({ account, posts, a, mine, onOpen }: { account?: number; posts: Post[]; a: Actions; mine: (p: Post) => boolean; onOpen: (h: string) => void }) {
  const live = useStore((s) => s.live);
  const [q, setQ] = useState('');
  const [topic, setTopic] = useState<string | null>(null);
  const [data, setData] = useState<{ people: Profile[]; topics: { tag: string; n: number }[] } | null>(live ? null : { people: PEOPLE, topics: DEMO_TOPICS });
  const [hits, setHits] = useState<Post[] | null>(null);
  useEffect(() => {
    if (!live || !account) return;
    const t = setTimeout(() => {
      fetchNui<{ people: ServerProfile[]; topics: { tag: string; n: number }[] } | false>('liExplore', { account, query: q.trim() })
        .then((r) => setData(r ? { people: r.people.map(toProfile), topics: r.topics } : { people: [], topics: [] }));
    }, q ? 300 : 0);
    return () => clearTimeout(t);
  }, [live, account, q]);
  useEffect(() => {
    if (!topic) return setHits(null);
    if (!live) return setHits(posts.filter((p) => p.text.toLowerCase().includes(topic.slice(1).toLowerCase())));
    fetchNui<ServerPost[] | false>('liTopic', { account, tag: topic }).then((r) => setHits(r ? r.map(toPost) : []));
  }, [topic, live, account, posts]);
  const follow = (p: Profile) => {
    setData((d) => d && { ...d, people: d.people.map((x) => (x.handle === p.handle ? { ...x, isFollowing: !x.isFollowing } : x)) });
    if (live) fetchNui('liFollow', { account, handle: p.handle, on: !p.isFollowing });
  };
  if (topic) return (
    <>
      <div className="row gap12" style={{ padding: '10px 16px', flex: 'none', ...hair }}>
        <button aria-label="Tilbake" className="back" onClick={() => setTopic(null)}><Icon i={I.faArrowLeft} /></button>
        <span className="t-btn">{topic}</span>
      </div>
      {!hits ? <div style={{ padding: 16 }}><SkeletonList rows={3} height={90} /></div>
        : hits.length ? hits.map((p) => <PostRow key={p.key} p={p} own={mine(p)} a={a} />) : <Empty icon={I.faHashtag} text={`Ingen innlegg om ${topic} ennå`} />}
    </>
  );
  const people = live ? data?.people ?? [] : (data?.people ?? []).filter((p) => (p.name + p.handle).toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="col gap10" style={{ padding: '14px 16px 30px' }}>
      <Search placeholder="Søk etter personer" value={q} onChange={setQ} />
      {!q && (data?.topics.length ?? 0) > 0 && (
        <>
          <span className="t-label" style={{ marginTop: 6 }}>Populært i Oslo</span>
          <div className="card col" style={{ padding: '2px 14px' }}>
            {data!.topics.map(({ tag, n }, i) => (
              <button key={tag} className="row" style={{ padding: '11px 0', borderTop: i ? '1px solid var(--line)' : 'none', textAlign: 'left' }} onClick={() => setTopic(tag)}>
                <div className="col fill"><span className="t-name">{tag}</span><span className="t-small muted">{n} innlegg</span></div>
                <Icon i={I.faChevronRight} size={11} color="var(--tm)" />
              </button>
            ))}
          </div>
        </>
      )}
      <span className="t-label" style={{ marginTop: 6 }}>{q ? 'Personer' : 'Forslag til deg'}</span>
      {!data ? <SkeletonList rows={3} /> : people.map((p) => (
        <div key={p.handle} className="list-card" style={{ borderRadius: 10 }}>
          <button onClick={() => onOpen(p.handle)}><Avatar initials={p.initials} photo={p.photo} size={40} square /></button>
          <button className="col fill" style={{ textAlign: 'left', minWidth: 0 }} onClick={() => onOpen(p.handle)}><span className="t-name ellip">{p.name}</span><span className="t-small">{p.handle}</span></button>
          <button className="chip" onClick={() => follow(p)} style={p.isFollowing ? { background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--line)' } : { background: RED, color: '#fff', fontWeight: 600 }}>{p.isFollowing ? 'Følger' : 'Følg'}</button>
        </div>
      ))}
      {data && people.length === 0 && <div className="t-small" style={{ textAlign: 'center', marginTop: 20 }}>Ingen treff</div>}
    </div>
  );
}

function Lists({ view, account, posts, mine, a, onBack }: { view: ListView; account?: number; posts: Post[]; mine: (p: Post) => boolean; a: Actions; onBack: () => void }) {
  const live = useStore((s) => s.live);
  const showToast = useStore((s) => s.showToast);
  const [data, setData] = useState<{ bookmarks: Post[]; muted: Profile[]; blocked: Profile[] } | null>(live ? null : { bookmarks: posts.filter((p) => p.saved), muted: [], blocked: [] });
  useEffect(() => {
    if (!live || !account) return;
    fetchNui<{ bookmarks: ServerPost[]; muted: ServerProfile[]; blocked: ServerProfile[] } | false>('liLists', { account })
      .then((r) => setData(r ? { bookmarks: r.bookmarks.map(toPost), muted: r.muted.map(toProfile), blocked: r.blocked.map(toProfile) } : { bookmarks: [], muted: [], blocked: [] }));
  }, [live, account]);
  const unhide = (p: Profile) => {
    const kind = view === 'dempet' ? 'mute' : 'block';
    setData((d) => d && { ...d, [view === 'dempet' ? 'muted' : 'blocked']: (view === 'dempet' ? d.muted : d.blocked).filter((x) => x.handle !== p.handle) });
    if (live) fetchNui('liHide', { account, handle: p.handle, kind, on: false });
    showToast(view === 'dempet' ? 'Dempingen er opphevet' : 'Blokkeringen er opphevet');
  };
  const people = view === 'dempet' ? data?.muted : data?.blocked;
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row gap12" style={{ height: 54, padding: '0 16px', flex: 'none', ...hair }}>
        <button aria-label="Tilbake" className="back" onClick={onBack}><Icon i={I.faArrowLeft} /></button>
        <span className="t-m">{{ bokmerker: 'Bokmerker', dempet: 'Dempede kontoer', blokkert: 'Blokkerte kontoer' }[view]}</span>
      </div>
      <div className="col fill" style={{ overflowY: 'auto', paddingBottom: 44 }}>
        {!data ? <div style={{ padding: 16 }}><SkeletonList rows={3} /></div> : view === 'bokmerker' ? (
          data.bookmarks.length ? data.bookmarks.map((p) => <PostRow key={p.key} p={p} own={mine(p)} a={a} />) : <Empty icon={I.faBookmark} text="Ingen bokmerker ennå" />
        ) : people && people.length ? people.map((p) => (
          <div key={p.handle} className="row gap12" style={{ padding: '12px 16px', ...hair }}>
            <Avatar initials={p.initials} photo={p.photo} size={40} square />
            <div className="col fill"><span className="t-name">{p.name}</span><span className="t-small">{p.handle}</span></div>
            <button className="chip on" style={{ fontWeight: 600 }} onClick={() => unhide(p)}>Opphev</button>
          </div>
        )) : <Empty icon={view === 'dempet' ? I.faVolumeXmark : I.faBan} text={view === 'dempet' ? 'Ingen dempede kontoer' : 'Ingen blokkerte kontoer'} />}
      </div>
    </div>
  );
}

function EditProfile({ profile, onBack, onSave }: { profile: Profile; onBack: () => void; onSave: (p: Profile) => void }) {
  const [p, setP] = useState(profile);
  const [pick, setPick] = useState(false);
  const handleOk = /^@[a-z0-9_.]{3,15}$/.test(p.handle);
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between', flex: 'none' }}>
        <button className="sec" onClick={onBack}>Avbryt</button><span className="t-btn">Rediger profil</span>
        <button style={{ color: RED, fontWeight: 700, opacity: p.name.trim() && handleOk ? 1 : 0.4 }} onClick={() => { if (p.name.trim() && handleOk) onSave({ ...p, initials: initialsOf(p.name) }); }}>Lagre</button>
      </div>
      <div className="scroll col gap12" style={{ paddingTop: 10 }}>
        <button className="col center gap8" style={{ alignSelf: 'center' }} onClick={() => setPick(true)}>
          <Avatar initials={initialsOf(p.name)} photo={p.photo} size={84} square />
          <span style={{ color: RED, fontSize: 13, fontWeight: 600 }}>Endre bilde</span>
        </button>
        <div><div className="field-label">Navn</div><input className="field" maxLength={30} value={p.name} onChange={(e) => setP({ ...p, name: e.target.value })} /></div>
        <div><div className="field-label">Brukernavn</div><input className="field" maxLength={16} value={p.handle} onChange={(e) => setP({ ...p, handle: '@' + e.target.value.replace(/^@+/, '').toLowerCase().replace(/[^a-z0-9_.]/g, '') })} /></div>
        <div><div className="field-label">Bio</div><textarea className="field" maxLength={160} style={{ height: 90, padding: 12, resize: 'none' }} placeholder="Fortell litt om deg selv" value={p.bio} onChange={(e) => setP({ ...p, bio: e.target.value })} /></div>
      </div>
      <PhotoPicker open={pick} title="Profilbilde" onClose={() => setPick(false)} onPick={(photo) => setP((x) => ({ ...x, photo }))} onRemove={p.photo ? () => setP((x) => ({ ...x, photo: undefined })) : undefined} />
    </div>
  );
}

const PLACES = ['Grünerløkka', 'Karl Johan', 'Aker Brygge', 'Holmenkollen', 'Grønland'];

function Compose({ profile, replyTo, onCancel, onPost }: { profile: Profile; replyTo?: string; onCancel: () => void; onPost: (t: string, photo?: string, place?: string) => void }) {
  const [text, setText] = useState(replyTo ? `${replyTo} ` : '');
  const [photo, setPhoto] = useState<string | undefined>();
  const [place, setPlace] = useState<string | undefined>();
  const [pick, setPick] = useState(false);
  const [cam, setCam] = useState(false);
  const [places, setPlaces] = useState(false);
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row" style={{ height: 48, padding: '0 18px', justifyContent: 'space-between' }}>
        <button className="sec" onClick={onCancel}>Avbryt</button>
        <button style={{ color: text.trim() ? RED : 'var(--tm)', fontWeight: 700 }} onClick={() => text.trim() && onPost(text.trim(), photo, place)}>{replyTo ? 'Svar' : 'Del'}</button>
      </div>
      <div className="col gap12 card" style={{ margin: '8px 16px', padding: 16, borderRadius: 14 }}>
        <div className="row gap10"><Avatar initials={profile.initials} photo={profile.photo} size={36} square /><div className="col"><span className="t-btn" style={{ fontSize: 14 }}>{profile.name}</span><span className="t-small muted">{replyTo ? `Svar til ${replyTo}` : profile.handle}</span></div></div>
        <textarea autoFocus maxLength={280} rows={4} placeholder="Hva skjer?" value={text} onChange={(e) => setText(e.target.value)} style={{ fontSize: 17, lineHeight: 1.35, resize: 'none', caretColor: RED, color: 'var(--tp)' }} />
        {photo && (
          <div style={{ height: 150, borderRadius: 10, background: bgOf(photo), position: 'relative' }}>
            <button aria-label="Fjern bilde" className="center" onClick={() => setPhoto(undefined)} style={{ position: 'absolute', right: 8, top: 8, width: 28, height: 28, borderRadius: 14, background: 'rgba(0,0,0,.6)', color: '#fff' }}><Icon i={I.faXmark} size={10} /></button>
          </div>
        )}
        {place && (
          <button className="row gap6 chip on" style={{ alignSelf: 'flex-start' }} onClick={() => setPlace(undefined)}><Icon i={I.faLocationDot} size={11} color={RED} />{place}<Icon i={I.faXmark} size={9} /></button>
        )}
        <div style={{ height: 1, background: 'var(--line)' }} />
        <div className="row gap8">
          <button className="row gap6 chip on" onClick={() => setPick(true)} style={{ background: 'var(--raised)' }}><Icon i={I.faImage} size={12} color={RED} />Bilde</button>
          <button className="row gap6 chip on" onClick={() => setCam(true)} style={{ background: 'var(--raised)' }}><Icon i={I.faCamera} size={12} color={RED} />Kamera</button>
          <button className="row gap6 chip on" onClick={() => setPlaces(!places)} style={{ background: 'var(--raised)' }}><Icon i={I.faLocationDot} size={12} color={RED} />Sted</button>
          <span className="fill" />
          <span className="t-small muted" style={{ fontSize: 11 }}>{text.length} / 280</span>
        </div>
        {places && (
          <div className="row gap6" style={{ flexWrap: 'wrap' }}>
            {PLACES.map((p) => <button key={p} className={`chip${place === p ? ' on' : ''}`} onClick={() => { setPlace(p); setPlaces(false); }}>{p}</button>)}
          </div>
        )}
      </div>
      <PhotoPicker open={pick} title="Velg bilde" onClose={() => setPick(false)} onPick={setPhoto} />
      <CameraSheet open={cam} onClose={() => setCam(false)} onShot={setPhoto} />
    </div>
  );
}

function Menu({ accounts, active, onBack, onEdit, onSwitch, onList }: { accounts: Profile[]; active: number; onBack: () => void; onEdit: () => void; onSwitch: (k: number) => void; onList: (l: ListView) => void }) {
  const ask = useStore((s) => s.ask);
  const profile = accounts[active];
  const row = (ic: typeof I.faBookmark, l: string, onClick: () => void, danger?: boolean) => (
    <button className="list-card" style={{ borderRadius: 10 }} onClick={onClick}><Icon i={ic} size={15} color={danger ? 'var(--danger-text)' : undefined} /><span className={`fill t-name${danger ? ' danger' : ''}`}>{l}</span><Icon i={I.faChevronRight} size={11} color="var(--tm)" /></button>
  );
  return (
    <div className="page">
      <Spacer h={50} />
      <div className="row gap12" style={{ height: 54, padding: '0 16px', borderBottom: '1px solid var(--line)' }}>
        <button aria-label="Tilbake" className="back" onClick={onBack}><Icon i={I.faArrowLeft} /></button><span className="t-m">Meny</span>
      </div>
      <div className="scroll col gap8" style={{ paddingTop: 16 }}>
        <button className="list-card" style={{ borderRadius: 10 }} onClick={onEdit}><Avatar initials={profile.initials} photo={profile.photo} size={44} square /><div className="col fill" style={{ textAlign: 'left' }}><span className="t-btn">{profile.name}</span><span className="t-small">{profile.handle}</span></div><Icon i={I.faPen} size={13} color="var(--ts)" /></button>
        {accounts.length > 1 && <>
          <div className="section-label" style={{ margin: '8px 2px 0', letterSpacing: 1, fontSize: 11 }}>BYTT KONTO</div>
          {accounts.map((p, k) => {
            const on = k === active;
            return (
              <button key={p.handle} className="list-card" style={{ borderRadius: 10, boxShadow: on ? 'inset 0 0 0 1px var(--app)' : undefined }} onClick={() => !on && onSwitch(k)}>
                <Avatar initials={p.initials} photo={p.photo} size={34} square />
                <div className="col fill" style={{ textAlign: 'left' }}><span className="t-name">{p.name}</span><span className="t-small">{p.handle}</span></div>
                {on ? <span className="t-small muted">Aktiv</span> : <span style={{ color: 'var(--app)', fontSize: 12, fontWeight: 600 }}>Bytt</span>}
              </button>
            );
          })}
        </>}
        <div className="section-label" style={{ margin: '8px 2px 0', letterSpacing: 1, fontSize: 11 }}>BIBLIOTEK</div>
        {row(I.faBookmark, 'Bokmerker', () => onList('bokmerker'))}
        {row(I.faVolumeXmark, 'Dempede kontoer', () => onList('dempet'))}
        {row(I.faBan, 'Blokkerte kontoer', () => onList('blokkert'))}
        <div className="section-label" style={{ margin: '8px 2px 0', letterSpacing: 1, fontSize: 11 }}>ØKT</div>
        {row(I.faRightFromBracket, 'Logg ut', () => ask('Logge ut av Lifeinvader?', () => { onBack(); useStore.getState().open(null); }, 'Logg ut'), true)}
      </div>
    </div>
  );
}
