/* ===========================================================================
   /dispatchinfo -- forklaringspanel i samme design som dispatchkortene.
   Åpnes fra client/dispatchinfo.lua. Lukkes med ESC eller lukkeknappen.
   Stilene ligger nederst i shift-theme.css (.sdi-*).
   =========================================================================== */
(function () {
  var root = null;

  function resName() {
    return typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'ps-dispatch';
  }
  function post(name) {
    fetch('https://' + resName() + '/' + name, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: '{}'
    }).catch(function () {});
  }
  function esc(s) {
    return String(s).replace(/[&<>"]/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c];
    });
  }

  function sections(rk, mk) {
    var K = function (k) { return '<kbd>' + esc(k) + '</kbd>'; };
    return [
      { icon: 'fa-bell', title: 'Varsler',
        body: 'Nye oppdrag dukker opp øverst på skjermen. Topplinja viser <b>koden</b>, ' +
              '<b>prioriteten</b> og hvor lenge siden det kom inn. Under står hva det gjelder, adressen og eventuell melding fra operasjonssentralen.',
        extra: '<div class="sdi-prio"><span class="sdi-chip sdi-chip--danger">HØY</span><span class="sdi-chip sdi-chip--warning">MEDIUM</span><span class="sdi-chip sdi-chip--success">LAV</span></div>' },
      { icon: 'fa-location-arrow', title: 'Rykke ut',
        body: 'Hold ' + K(rk) + ' inne i 1,5 sekunder på det siste varselet. Du får GPS-punkt, blir meldt på oppdraget, og kortet blir liggende på skjermen. ' +
              'Du kan bare være på <b>ett oppdrag om gangen</b>.' },
      { icon: 'fa-location-dot', title: 'På stedet',
        body: 'Status går automatisk fra <span class="sdi-muted">RYKKER UT</span> til <span class="sdi-accent">PÅ STEDET</span> når du er innenfor ca. 200 meter. ' +
              'Alle på oppdraget ser hvem som er på vei og hvem som er fremme.' },
      { icon: 'fa-list', title: 'CAD-menyen',
        body: 'Trykk ' + K(mk) + ' eller skriv <b>/dispatch</b> for å se de siste oppdragene. Klikk på et oppdrag for å se enhetene og ' +
              '<b>melde deg på eller av</b>. Oppdrag eldre enn 10 minutter regnes som løst og kan ikke meldes på.' },
      { icon: 'fa-sliders', title: 'Knappene i menyen',
        body: '<div class="sdi-btns">' +
              '<span><i class="fas fa-arrows-rotate"></i>Oppdater listen</span>' +
              '<span><i class="fas fa-volume-high"></i>Demp lyden på varsler</span>' +
              '<span><i class="fas fa-bell"></i>Slå varsler av eller på</span>' +
              '<span><i class="fas fa-ban"></i>Fjern dispatch-blips på kartet</span>' +
              '</div>' },
      { icon: 'fa-clock', title: 'Avslutning',
        body: 'Et oppdrag avsluttes automatisk etter <b>30 minutter</b>, og alle enheter blir meldt av. Vil du ut før det, åpner du menyen og velger <b>Meld deg av oppdrag</b>.' }
    ];
  }

  function build(d) {
    var rk = (d && d.respondKey) || 'E', mk = (d && d.menuKey) || 'J';
    var cards = sections(rk, mk).map(function (s, i) {
      return '<section class="sdi-card">' +
        '<header class="sdi-card-head"><span class="sdi-num">' + (i + 1) + '</span><i class="fas ' + s.icon + '"></i><h3>' + s.title + '</h3></header>' +
        '<div class="sdi-card-body"><p>' + s.body + '</p>' + (s.extra || '') + '</div>' +
        '</section>';
    }).join('');

    var cmds = [
      ['/dispatch', 'Åpner CAD-menyen'],
      ['/dispatchinfo', 'Viser denne forklaringen'],
      ['/toggleoffdispatch', 'Skjuler kortet for oppdraget du er på'],
      ['/toggleondispatch', 'Viser kortet igjen']
    ].map(function (c) {
      return '<div class="sdi-cmd"><code>' + c[0] + '</code><span>' + c[1] + '</span></div>';
    }).join('');

    var el = document.createElement('div');
    el.className = 'sdi-backdrop';
    el.innerHTML =
      '<div class="sdi-panel" role="dialog" aria-label="Slik fungerer dispatchen">' +
        '<div class="sdi-head">' +
          '<div class="sdi-head-left"><h2>Slik fungerer dispatchen</h2></div>' +
          '<button class="sdi-close" type="button" aria-label="Lukk"><i class="fas fa-xmark"></i></button>' +
        '</div>' +
        '<div class="sdi-grid">' + cards + '</div>' +
        '<div class="sdi-cmds"><h4>Kommandoer</h4><div class="sdi-cmd-list">' + cmds + '</div></div>' +
        '<div class="sdi-foot"><kbd>ESC</kbd>Lukk<span class="sdi-sep"></span>Tastene kan endres under Innstillinger → Tastaturbindinger → FiveM</div>' +
      '</div>';
    el.querySelector('.sdi-close').addEventListener('click', function () { post('closeDispatchInfo'); hide(); });
    el.addEventListener('mousedown', function (e) { if (e.target === el) { post('closeDispatchInfo'); hide(); } });
    return el;
  }

  function show(d) {
    hide();
    root = build(d);
    document.body.appendChild(root);
  }
  function hide() {
    if (root && root.parentNode) root.parentNode.removeChild(root);
    root = null;
  }

  window.addEventListener('message', function (e) {
    var m = e.data || {};
    if (m.action !== 'shiftDispatchInfo') return;
    if (m.data && m.data.open) show(m.data); else hide();
  });
  window.addEventListener('keydown', function (e) {
    if (root && (e.key === 'Escape' || e.code === 'Escape')) { post('closeDispatchInfo'); hide(); }
  });
})();
