/* ===========================================================================
   Shift-layout for ps-dispatch-kortene
   ---------------------------------------------------------------------------
   Kalles fra index.js idet et kort (varsel eller menykort) monteres, og
   flytter de ferdige elementene inn i Shift-oppsettet:

     [ mørk topplinje ]  KODE  PRIORITET ..................... TID
     [ hvit flate     ]  TITTEL
                         adresse | navn/kallesignal | reg
                         Operasjonssentral: informasjon
     [ mørk bunnlinje ]  E  HOLD INNE FOR Å RYKKE UT        (bare varsler)

   Elementene flyttes, de lages ikke på nytt, så Svelte oppdaterer fortsatt
   teksten i dem (tid, enheter osv.). Utseendet styres fra shift-theme.css.
   =========================================================================== */
window._sdLay = function (card, HA, HL, TP, HP, TRD, ND, PD, DD, LD, DV1, DV2, FD, isMenu) {
  try {
    card.classList.add('sd-card', isMenu ? 'sd-card--menu' : 'sd-card--alert');
    if (!isMenu && card.parentElement) {
      // Beholderne rundt varslene, så de kan plasseres fra shift-theme.css.
      card.parentElement.classList.add('sd-stack');
      if (card.parentElement.parentElement) card.parentElement.parentElement.classList.add('sd-stack-wrap');
    }

    HA.classList.add('sd-head');
    HL.classList.add('sd-head-left');
    HL.appendChild(HP);              // prioritet rett etter koden
    TRD.classList.add('sd-time');
    HA.appendChild(TRD);             // tid helt til høyre

    var body = document.createElement('div');
    body.className = 'sd-body';
    TP.classList.add('sd-title');
    body.appendChild(TP);

    var meta = document.createElement('div');
    meta.className = 'sd-meta';
    [LD, ND, PD].forEach(function (el) {
      if (!el) return;
      el.classList.add('sd-meta-item');
      meta.appendChild(el);
    });
    body.appendChild(meta);

    if (DD) {
      DD.classList.add('sd-info');
      body.appendChild(DD);
    }

    HA.parentNode.insertBefore(body, HA.nextSibling);
    if (DV1) DV1.classList.add('sd-hide');
    if (DV2) DV2.classList.add('sd-hide');
    if (FD) FD.classList.add('sd-foot');
  } catch (err) {
    console.log('[ps-dispatch] shift-layout: ' + err.message);
  }
};

/* ===========================================================================
   Inn- og ut-animasjon
   ---------------------------------------------------------------------------
   _sdCard: varslene glir inn fra siden og toner frem mens kortet åpner seg i
   høyden, så kortene under glir ned i stedet for å hoppe. Ut er det samme
   baklengs: kortet glir ut, toner bort og lukker seg, og resten glir opp.
   _sdPanel: CAD-menyen toner inn med en kort glid.
   Brukes av index.js via Svelte sin transition-mekanisme.
   =========================================================================== */
(function () {
  function easeOutQuart(t) { return 1 - Math.pow(1 - t, 4); }

  window._sdCard = function (node) {
    return {
      duration: 420,
      easing: easeOutQuart,
      css: function (t, u) {
        var h = node.scrollHeight;
        var fade = Math.min(1, t * 1.6);
        return 'opacity:' + fade +
          ';transform:translateX(' + (u * 3.2).toFixed(3) + 'rem)' +
          ';max-height:' + (t * h).toFixed(1) + 'px' +
          ';margin-bottom:' + (t * 0.6).toFixed(3) + 'rem';
      }
    };
  };

  window._sdPanel = function () {
    return {
      duration: 320,
      easing: easeOutQuart,
      css: function (t, u) {
        return 'opacity:' + t + ';transform:translateX(' + (u * 2.4).toFixed(3) + 'rem)';
      }
    };
  };
})();

/* ===========================================================================
   Maks antall varsler på skjermen
   ---------------------------------------------------------------------------
   Viser maks SD_MAX_ALERTS kort samtidig. Kortet for oppdraget du er meldt på
   (det uten "Hold inne"-linja) vises alltid og teller som ett av kortene.
   Resten fylles med de nyeste varslene; eldre varsler tones ut og lukkes
   (klassen sd-overflow) og dukker opp igjen hvis det blir ledig plass før
   de utløper. Er oppdragskortet skjult med /toggleoffdispatch, tar det ikke
   plass.
   =========================================================================== */
(function () {
  var SD_MAX_ALERTS = 2;

  function isPinned(card) {
    var f = card.querySelector('[data-dispatch-footer]');
    return !!f && f.style.display === 'none';
  }

  function limit() {
    var stacks = document.querySelectorAll('#app .sd-stack');
    for (var s = 0; s < stacks.length; s++) {
      var cards = [];
      var kids = stacks[s].children;
      for (var i = 0; i < kids.length; i++) {
        if (kids[i].classList && kids[i].classList.contains('sd-card--alert')) cards.push(kids[i]);
      }
      var slots = SD_MAX_ALERTS;
      cards.forEach(function (c) {
        if (isPinned(c) && c.style.visibility !== 'hidden') slots--;
      });
      // DOM-rekkefølgen er nyeste først.
      cards.forEach(function (c) {
        if (isPinned(c)) { c.classList.remove('sd-overflow'); return; }
        if (slots > 0) { c.classList.remove('sd-overflow'); slots--; }
        else c.classList.add('sd-overflow');
      });
    }
  }

  // Sikring: ringen rundt E (._hrsv) skal aldri bli hengende igjen når det
  // ikke lenger finnes et synlig varsel å rykke ut på.
  function cleanupHoldRing() {
    var ring = document.querySelector('._hrsv');
    if (!ring) return;
    var cards = document.querySelectorAll('#app .sd-card--alert');
    for (var i = 0; i < cards.length; i++) {
      var c = cards[i];
      if (!isPinned(c) && !c.classList.contains('sd-overflow') && c.style.visibility !== 'hidden') return;
    }
    document.querySelectorAll('._hrsv').forEach(function (el) { el.remove(); });
  }

  var queued = false;
  function schedule() {
    if (queued) return;
    queued = true;
    requestAnimationFrame(function () { queued = false; limit(); cleanupHoldRing(); });
  }

  function start() {
    var app = document.getElementById('app') || document.body;
    new MutationObserver(schedule).observe(app, { childList: true, subtree: true });
    setInterval(function () { limit(); cleanupHoldRing(); }, 250); // fanger opp at et kort blir festet/skjult
    schedule();
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
