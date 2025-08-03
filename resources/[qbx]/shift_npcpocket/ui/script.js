// Variabler for animasjon
let direction = 1;                // 1 = høyre, -1 = venstre
let speed = 2;                    // pilens hastighet
let animationFrame = null;        // referanse til requestAnimationFrame

// Henter elementene fra HTML
const arrow = document.getElementById('arrow');
const green = document.getElementById('green');
const bar = document.querySelector('.bar'); // selve progressbaren

/**
 * Starter pil-animasjonen
 */
function animate() {
    const arrowLeft = parseFloat(arrow.style.left || 0);
    let nextPos = arrowLeft + speed * direction;

    // Snu retning hvis vi treffer kanten
    if (nextPos < 0 || nextPos > 296) direction *= -1;

    arrow.style.left = nextPos + 'px';
    animationFrame = requestAnimationFrame(animate);
}

/**
 * Stopper pil-animasjonen
 */
function stopAnimation() {
    if (animationFrame) {
        cancelAnimationFrame(animationFrame);
        animationFrame = null;
    }
}

/**
 * Lytter etter meldinger fra Lua
 * action=start: viser UI og starter animasjon
 * action=stop: skjuler UI og stopper animasjon
 */
window.addEventListener('message', function(event) {
    if (event.data.action === 'start') {
        // Hent random bredde og plassering fra Lua
        const zoneWidth = event.data.zoneWidth || 20; // bredde i prosent
        const zoneLeft = event.data.zoneLeft || 40;   // venstre margin i prosent

        // Oppdater CSS
        green.style.width = zoneWidth + '%';
        green.style.left = zoneLeft + '%';

        // Reset pilen til start
        arrow.style.left = '0px';
        speed = event.data.speed || 2; // evt random hastighet fra Lua

        // Vis UI og start animasjon
        bar.style.display = 'block';
        stopAnimation(); // sikkerhet: stopp gammel animasjon
        animate();
    }
    else if (event.data.action === 'stop') {
        // Skjul UI og stopp animasjon
        stopAnimation();
        bar.style.display = 'none';
    }
});

/**
 * Når spilleren trykker SPACE: sjekk om pilen er inni den grønne sonen
 * Hvis ja: send success til Lua, ellers send fail
 */
document.addEventListener('keydown', (e) => {
    if (e.code === 'Space') {
        const arrowRect = arrow.getBoundingClientRect();
        const greenRect = green.getBoundingClientRect();

        if (arrowRect.left >= greenRect.left && arrowRect.right <= greenRect.right) {
            fetch(`https://${GetParentResourceName()}/success`, { method: 'POST' });
        } else {
            fetch(`https://${GetParentResourceName()}/fail`, { method: 'POST' });
        }
    }
});

// ... som før ...
const cancelButton = document.getElementById('cancel');

cancelButton.addEventListener('click', () => {
    stopAnimation();
    bar.style.display = 'none';
    fetch(`https://${GetParentResourceName()}/cancel`, { method: 'POST' });
});
