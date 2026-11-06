// shift_dialog: samtale med en karakter (han leder, du svarer) og jobb-oversikt.
// Replikkene til hver karakter ligger i characters/<id>.js.
const RES = typeof GetParentResourceName === "function" ? GetParentResourceName() : "shift_dialog";

const $ = (id) => document.getElementById(id);
const el = (tag, cls, text) => {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  if (text !== undefined) e.textContent = text;
  return e;
};

let S = null;          // status fra Lua (jobb, oppskrifter, jobbtyper, bearbeiding)
let replies = [];
let selected = 0;
let busy = false;
let typing = null;     // pågående skrivemaskin
let greeted = false;
let seen = {};         // hva han allerede har sagt i denne samtalen
let L = null;          // replikkene til karakteren man snakker med

function post(name, body) {
  return fetch(`https://${RES}/${name}`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify(body || {}),
  })
    .then((r) => r.json())
    .catch(() => ({}));
}

const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
// Liten forbokstav midt i en setning, men behold forkortelser (USB, C4)
const lc = (t) => (t && t.length > 1 && t[1] === t[1].toLowerCase() ? t[0].toLowerCase() + t.slice(1) : t);
const kr = (n) => `${Number(n || 0).toLocaleString("nb-NO")} kr`;
const amount = (g) => (g.money ? kr(g.need) : `${g.need} ${lc(g.label)}`);
const joinList = (arr) =>
  arr.length <= 1 ? arr.join("") : `${arr.slice(0, -1).join(", ")} og ${arr[arr.length - 1]}`;

// ---------- Visning ----------

function stepList(steps, current) {
  const ol = el("ol", "steps");
  steps.forEach((t, i) => {
    const li = el("li", "", t);
    if (current !== undefined) {
      if (i + 1 < current) li.classList.add("done");
      if (i + 1 === current) li.classList.add("current");
    }
    ol.append(li);
  });
  return ol;
}

function row(label, value, sub, bad) {
  const d = el("div", "reward" + (bad ? " missing" : ""));
  const right = el("div", "price");
  right.append(el("b", "", value));
  if (sub) right.append(el("small", "", sub));
  d.append(el("span", "", label), right);
  return d;
}

function select(i) {
  if (!replies.length) return;
  selected = (i + replies.length) % replies.length;
  [...$("options").children].forEach((b, idx) => b.classList.toggle("selected", idx === selected));
}

function showReplies() {
  const box = $("options");
  box.replaceChildren(
    ...replies.map((r, i) => {
      const b = el("button", r.kind || "");
      b.append(el("kbd", "", String(i + 1)), el("span", "", r.text));
      b.addEventListener("mouseenter", () => select(i));
      b.addEventListener("click", () => choose(i));
      return b;
    })
  );
  box.classList.remove("hidden");
  select(0);
}

function finishTyping() {
  if (!typing) return;
  clearInterval(typing.timer);
  $("speech").textContent = typing.text;
  typing = null;
  showReplies();
}

// Karakteren sier noe. node = { say, extra, replies }
function show(node, youSaid) {
  if (typing) clearInterval(typing.timer);

  $("you").textContent = youSaid ? `«${youSaid}»` : "";
  $("you").classList.toggle("hidden", !youSaid);
  $("extra").replaceChildren(...(node.extra || []));
  $("options").replaceChildren();
  $("options").classList.add("hidden");

  replies = node.replies || [];
  const text = node.say;
  const out = $("speech");
  out.textContent = "";

  let i = 0;
  typing = {
    text,
    timer: setInterval(() => {
      i += 2;
      out.textContent = text.slice(0, i);
      if (i >= text.length) finishTyping();
    }, 18),
  };
}

async function choose(i) {
  const r = replies[i];
  if (!r || busy) return;
  busy = true;
  try {
    await r.go(r.text);
  } finally {
    busy = false;
  }
}

function close() {
  post("close");
}

// ---------- Samtalen ----------

const say = {
  // Første replikk når du kommer bort til karakteren
  start(you) {
    const job = S.job;

    if (S.pending.ready.length) {
      return show(
        {
          say: L.ready,
          replies: [
            { text: "Gi meg dem.", kind: "primary", go: (t) => act("collect", {}, t) },
            { text: "Jeg henter dem senere.", go: close },
          ],
        },
        you
      );
    }

    if (job && job.done) {
      return show(
        {
          say: L.deliverPrompt,
          replies: [
            { text: "Den står rett ute.", kind: "primary", go: (t) => act("deliver", {}, t) },
            { text: "Jeg gir meg.", kind: "danger", go: (t) => say.confirmCancel(t) },
            { text: "Kommer straks.", go: close },
          ],
        },
        you
      );
    }

    if (job) {
      const area = job.areas[job.current - 1]; // Lua teller fra 1
      return show(
        {
          say: L.inProgress(job, area),
          extra: [el("h2", "", job.label), stepList(S.steps, 3)],
          replies: [
            { text: "Jeg er på saken.", go: close },
            { text: "Jeg gir meg.", kind: "danger", go: (t) => say.confirmCancel(t) },
          ],
        },
        you
      );
    }

    const greetings = (S.rep && L.greetByRep && L.greetByRep[S.rep.level]) || L.greet;
    const line = greeted ? pick(L.again) : pick(greetings);
    greeted = true;

    const r = [];
    if (S.recipes.length) r.push({ text: "Jeg trenger utstyr til et ran.", go: (t) => say.equipment(t) });
    if (S.jobTypes.length) r.push({ text: "Jeg ser etter arbeid.", go: (t) => say.work(t) });
    if (S.pending.waiting.length) r.push({ text: "Er tingene mine klare?", go: (t) => say.waiting(t) });
    r.push({ text: "Ingenting. Jeg går.", go: close });

    show({ say: line, replies: r }, you);
  },

  equipment(you) {
    const names = joinList(S.recipes.map((r) => r.phrase || lc(r.label)));
    const text = seen.equipment && L.equipmentAgain ? L.equipmentAgain(names) : L.equipment(names);
    seen.equipment = true;
    show(
      {
        say: text,
        replies: [
          ...S.recipes.map((r, i) => ({ text: `${r.label}.`, go: (t) => say.recipe(i, t) })),
          { text: "Glem det.", go: (t) => say.start(t) },
        ],
      },
      you
    );
  },

  recipe(i, you) {
    const r = S.recipes[i];
    const price = joinList(r.ingredients.map(amount));
    const rows = r.ingredients.map((g) =>
      row(g.label, g.money ? kr(g.need) : `${g.need}x`, `Du har ${g.money ? kr(g.have) : g.have}`, g.have < g.need)
    );
    const rep = [];
    if (r.canAfford) rep.push({ text: "Avtale. Jeg tar den.", kind: "primary", go: (t) => act("craft", { index: i + 1 }, t, i) });
    else rep.push({ text: "Det har jeg ikke.", go: (t) => say.short(i, t) });
    rep.push({ text: "Hva annet har du?", go: (t) => say.equipment(t) });

    show({ say: L.price(r.pitch, price), extra: [el("h2", "", "Pris"), ...rows], replies: rep }, you);
  },

  short(i, you) {
    const r = S.recipes[i];
    const missing = r.ingredients.filter((g) => g.have < g.need);
    const onlyMoney = missing.every((g) => g.money);
    const jobs = S.jobTypes.filter((j) => r.jobs.includes(j.id));

    if (!jobs.length || onlyMoney) {
      return show({ say: L.noCredit, replies: [{ text: "Greit.", go: (t) => say.start(t) }] }, you);
    }

    const what = joinList(missing.filter((g) => !g.money).map((g) => lc(g.label)));
    const needMoney = missing.some((g) => g.money);
    show(
      {
        say: L.missingMaterials(what) + (needMoney && L.alsoMoney ? L.alsoMoney : ""),
        replies: [
          ...jobs.map((j) => ({ text: `Hvordan får jeg ${lc(j.outputLabel)}?`, go: (t) => say.offer(j.id, t) })),
          { text: "Nei takk.", go: (t) => say.start(t) },
        ],
      },
      you
    );
  },

  work(you, again) {
    if (S.otherJob) {
      return show({ say: L.otherJob, replies: [{ text: "Greit.", go: (t) => say.start(t) }] }, you);
    }
    const jobs = joinList(S.jobTypes.map((j) => lc(j.label)));
    const text = (again || seen.work) && L.workAgain ? L.workAgain(jobs) : L.workIntro;
    seen.work = true;
    show(
      {
        say: text,
        replies: [
          ...S.jobTypes.map((j) => ({ text: `Jeg trenger ${lc(j.outputLabel)}.`, go: (t) => say.offer(j.id, t) })),
          { text: "Glem det.", go: (t) => say.start(t) },
        ],
      },
      you
    );
  },

  offer(id, you) {
    if (S.otherJob) return say.work(you);
    const j = S.jobTypes.find((x) => x.id === id);
    // Han lager fortsatt materialene fra forrige jobb, eller de er ikke hentet
    const p = S.pending || { ready: [], waiting: [] };
    if (p.waiting.length || p.ready.length) {
      const busy = p.waiting.length;
      const min = busy ? Math.min(...p.waiting.map((x) => x.minutes)) : 0;
      return show(
        {
          say: busy
            ? (L.stillWorking ? L.stillWorking(min) : `Jeg holder fortsatt på med det forrige. Kom tilbake om ${min} minutter.`)
            : (L.collectFirst || "Hent tingene dine først."),
          replies: busy
            ? [{ text: "Greit.", go: (t) => say.start(t) }]
            : [
                { text: "Gi meg dem.", kind: "primary", go: (t) => act("collect", {}, t) },
                { text: "Greit.", go: (t) => say.start(t) },
              ],
        },
        you
      );
    }

    const cd = (S.cooldowns || {})[id] || 0;
    if (cd > 0) {
      return show(
        {
          say: L.cooldown(Math.ceil(cd / 60)),
          replies: [
            { text: "Har du noe annet?", go: (t) => say.work(t, true) },
            { text: "Greit.", go: (t) => say.start(t) },
          ],
        },
        you
      );
    }
    const tool = j.hasTool ? L.hasTool : L.needTool(j.toolLabel);

    const info = [
      row("Verktøy", j.toolLabel, j.hasTool ? "Du har det" : "Du mangler det", !j.hasTool),
      row("Du får", j.outputLabel, `Klart ${j.minutes} min etter levering`),
      row("Levering", "I esker", "Sortert i bagasjerommet"),
    ];
    if (S.rep) {
      info.push(
        row(
          "Ditt rykte",
          S.rep.name,
          S.rep.next ? `${S.rep.count} av ${S.rep.next} jobber til ${lc(S.rep.nextName)}` : "Høyeste nivå"
        )
      );
    }

    const rep = j.hasTool
      ? [{ text: "Jeg er med.", kind: "primary", go: (t) => say.rules(id, t) }]
      : [{ text: "Jeg skaffer det og kommer tilbake.", go: close }];
    rep.push({ text: "Har du noe annet?", go: (t) => say.work(t, true) });

    show({ say: `${j.pitch} ${tool}`, extra: [el("h2", "", j.label), ...info], replies: rep }, you);
  },

  rules(id, you) {
    const j = S.jobTypes.find((x) => x.id === id);
    show(
      {
        say: L.rules(j.rawLabel),
        extra: [
          el("h2", "", L.rulesTitle),
          stepList([
            "Ta en eske ut av bagasjerommet",
            "Bruk esken og legg tingene oppi",
            "Sett esken tilbake i bagasjerommet",
            "Ingenting løst i bilen eller på deg",
          ]),
        ],
        replies: [
          { text: "Greit. Gi meg nøklene.", kind: "primary", go: (t) => act("startJob", { type: id }, t) },
          { text: "Glem det.", go: (t) => say.work(t) },
        ],
      },
      you
    );
  },

  started(you) {
    show({ say: L.started, replies: [{ text: "Skal bli.", kind: "primary", go: close }] }, you);
  },

  delivered(d, you) {
    let text = L.delivered(d);
    if (d.clean && L.cleanBonus) text += L.cleanBonus;
    if (d.repUp && L.repUp) text += L.repUp(d.repUp);
    const extra = [el("h2", "", "Levert"), row(d.label, `${d.count}x`, d.clean ? "Inkludert bonus for ren jobb" : `Klart om ${d.minutes} min`)];
    if (d.repUp) extra.push(row("Nytt rykte", d.repUp));
    show({ say: text, extra, replies: [{ text: "Jeg kommer tilbake.", kind: "primary", go: close }] }, you);
  },

  waiting(you) {
    const w = S.pending.waiting;
    const left = Math.min(...w.map((x) => x.minutes));
    show(
      {
        say: L.waiting(left),
        extra: [el("h2", "", "Under arbeid"), ...w.map((x) => row(x.label, `${x.count}x`, `Klart om ${x.minutes} min`))],
        replies: [{ text: "Greit.", go: (t) => say.start(t) }],
      },
      you
    );
  },

  collected(res, you) {
    const got = res.given || [];
    let text = got.length ? L.collected(joinList(got.map((g) => `${g.count} ${lc(g.label)}`))) : L.noRoom;
    if (got.length && res.full) text += L.collectedRest;

    const rep = [];
    if (S.recipes.length) rep.push({ text: "Jeg trenger mer utstyr.", go: (t) => say.equipment(t) });
    rep.push({ text: "Takk.", go: close });

    show(
      {
        say: text,
        extra: got.length ? [el("h2", "", "Du fikk"), ...got.map((g) => row(g.label, `${g.count}x`))] : [],
        replies: rep,
      },
      you
    );
  },

  crafted(res, you) {
    show(
      {
        say: L.crafted,
        extra: [el("h2", "", "Du fikk"), row(res.label, `${res.count}x`)],
        replies: [
          { text: "Har du noe mer?", go: (t) => say.equipment(t) },
          { text: "Takk.", go: close },
        ],
      },
      you
    );
  },

  confirmCancel(you) {
    show(
      {
        say: L.confirmCancel,
        replies: [
          { text: "Ja, jeg gir meg.", kind: "danger", go: (t) => act("cancelJob", {}, t) },
          { text: "Nei, jeg fullfører.", go: (t) => say.start(t) },
        ],
      },
      you
    );
  },

  error(msg, you) {
    show({ say: msg, replies: [{ text: "Greit.", go: (t) => say.start(t) }] }, you);
  },
};

async function act(id, extra, you, itemIndex) {
  const res = await post("action", Object.assign({ id }, extra || {}));
  if (res && res.recipes) S.recipes = res.recipes;

  if (!res || res.error) {
    if (id === "craft") {
      return show({ say: res.error, replies: [{ text: "Greit.", go: (t) => say.recipe(itemIndex, t) }] }, you);
    }
    return say.error((res && res.error) || "Noe gikk galt.", you);
  }

  if (id === "craft") return say.crafted(res.result, you);
  if (id === "startJob") return say.started(you);
  if (id === "deliver") {
    S.job = null;
    const d = res.delivered;
    if (d) S.pending.waiting.push({ label: d.label, count: d.count, minutes: d.minutes });
    return say.delivered(res.delivered, you);
  }
  if (id === "collect") {
    if (res.pending) S.pending = res.pending;
    if (res.cooldown > 0) for (const j of S.jobTypes) (S.cooldowns = S.cooldowns || {})[j.id] = res.cooldown;
    return say.collected(res, you);
  }
  if (id === "cancelJob") {
    S.job = null;
    return show({ say: L.cancelled, replies: [{ text: "...", go: close }] }, you);
  }
}

// ---------- Jobb-oversikt ----------

function renderTracker(t) {
  if (!t) {
    $("tracker").classList.add("hidden");
    return;
  }
  $("tracker").classList.remove("hidden");
  $("tracker-title").textContent = t.title || "Jobb";
  const st = $("tracker-step");
  st.replaceChildren(el("b", "", String(t.step)), el("span", "", t.steps[t.step - 1] || ""));
  $("tracker-count").textContent = `${t.loaded}/${t.total}`;
  $("tracker-bar").style.width = `${t.total ? (t.loaded / t.total) * 100 : 0}%`;
  $("tracker-place").textContent = t.place || "";
}

// ---------- Replikkene til karakteren (characters/<id>.js) ----------

// Replikker som er lister: hver gang de brukes, velges en tilfeldig variant.
// (greet, again og greetByRep plukkes fra direkte der de brukes.)
function wrapLines(raw) {
  const out = {};
  for (const [k, v] of Object.entries(raw)) {
    if (Array.isArray(v) && k !== "greet" && k !== "again") {
      Object.defineProperty(out, k, { get: () => pick(v), enumerable: true });
    } else {
      out[k] = v;
    }
  }
  return out;
}

function loadCharacter(id) {
  window.Characters = window.Characters || {};
  if (window.Characters[id]) return Promise.resolve(window.Characters[id]);
  return new Promise((resolve) => {
    const s = document.createElement("script");
    s.src = `characters/${id}.js`;
    s.onload = () => resolve(window.Characters[id]);
    s.onerror = () => resolve(null);
    document.body.appendChild(s);
  });
}

// ---------- Meldinger fra Lua ----------

window.addEventListener("message", async (e) => {
  const { action, data } = e.data || {};

  if (action === "openDialog") {
    const raw = await loadCharacter(data.character);
    L = raw ? wrapLines(raw) : null;
    if (!L) {
      console.error(`[shift_dialog] Fant ikke web/characters/${data.character}.js`);
      return close();
    }
    S = data;
    greeted = false;
    seen = {};
    $("name").textContent = data.name;
    $("place").textContent = data.place;
    $("dialog").classList.remove("hidden");
    $("keyhints").classList.remove("hidden");
    $("tracker").style.visibility = "hidden";
    say.start();
  } else if (action === "closeDialog") {
    if (typing) clearInterval(typing.timer);
    typing = null;
    $("dialog").classList.add("hidden");
    $("keyhints").classList.add("hidden");
    $("tracker").style.visibility = "";
    S = null;
  } else if (action === "tracker") {
    renderTracker(data);
  }
});

window.addEventListener("keydown", (e) => {
  if ($("dialog").classList.contains("hidden")) return;

  if (e.key === "Escape" || e.key === "Backspace") return close();

  // Hopp over skrivingen
  if (typing && (e.key === "Enter" || e.key === " " || /^[1-9]$/.test(e.key))) {
    finishTyping();
    return;
  }

  if (e.key === "ArrowDown") select(selected + 1);
  else if (e.key === "ArrowUp") select(selected - 1);
  else if (e.key === "Enter") choose(selected);
  else if (/^[1-9]$/.test(e.key)) {
    const i = Number(e.key) - 1;
    if (i < replies.length) {
      select(i);
      choose(i);
    }
  }
});

document.addEventListener("click", (e) => {
  if (typing && e.target.closest("#dialog") && !e.target.closest("button")) finishTyping();
});
