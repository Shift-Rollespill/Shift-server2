/* Shift: merker leiebiler (shift_bilutleie) i garasjelista.
   Bundelen er ferdig bygget, så vi rører ikke DOM-strukturen React styrer.
   Vi legger bare en klasse på skiltmerket (.badge.bg-black) når skiltet er et
   leiebilskilt (LEIE + tall, se Config.PlatePrefix i shift_bilutleie), og
   shift-theme.css tegner «Leiebil»-merket ved siden av med ::after. */
(function () {
    "use strict";
    // «LI 12345» (norsk skilt), og gamle «LEIE1234».
    var RENTAL = /^(LI \d+|LEIE\d+)$/;
    function mark(root) {
        var badges = (root || document).querySelectorAll(".badge.bg-black");
        for (var i = 0; i < badges.length; i++) {
            var b = badges[i];
            var rental = RENTAL.test((b.textContent || "").trim().toUpperCase());
            if (rental !== b.classList.contains("shift-rental")) b.classList.toggle("shift-rental", rental);
        }
    }
    var pending = false;
    new MutationObserver(function () {
        if (pending) return;
        pending = true;
        requestAnimationFrame(function () { pending = false; mark(); });
    }).observe(document.documentElement, { childList: true, subtree: true, characterData: true });
    document.addEventListener("DOMContentLoaded", function () { mark(); });
})();
