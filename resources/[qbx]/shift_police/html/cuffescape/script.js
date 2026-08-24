(() => {
  const root = document.getElementById('cuff-escape');
  const panel = document.getElementById('cuff-panel');
  const fill = document.getElementById('cuff-fill');
  const timelineFill = document.getElementById('cuff-timeline-fill');
  const statusText = document.getElementById('cuff-status-text');
  const rightText = document.getElementById('cuff-right');
  const arrows = document.querySelectorAll('.cuff-arrow');

  // Same channel-mix approach ox_inventory's WeightBar/durability-bar uses,
  // just blue (start) -> green (fully cuffed) instead of their palette.
  const BLUE = [0, 180, 200];
  const GREEN = [0, 163, 121];

  const mixColor = (percent) => {
    const t = Math.max(0, Math.min(100, percent)) / 100;
    const r = GREEN[0] * t + BLUE[0] * (1 - t);
    const g = GREEN[1] * t + BLUE[1] * (1 - t);
    const b = GREEN[2] * t + BLUE[2] * (1 - t);
    return `rgb(${r}, ${g}, ${b})`;
  };

  let hideTimeout = null;

  const setState = (state) => {
    panel.classList.remove('state-success', 'state-fail');
    if (state) panel.classList.add(`state-${state}`);
  };

  const show = () => {
    if (hideTimeout) {
      clearTimeout(hideTimeout);
      hideTimeout = null;
    }
    root.classList.remove('hidden');
    requestAnimationFrame(() => root.classList.add('visible'));
  };

  const hide = () => {
    root.classList.remove('visible');
    hideTimeout = setTimeout(() => root.classList.add('hidden'), 200);
  };

  const pulseArrow = (direction) => {
    const arrow = direction === 'left' ? arrows[0] : arrows[1];
    arrow.classList.remove('pulse');
    void arrow.offsetWidth;
    arrow.classList.add('pulse');
  };

  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.action) return;

    switch (data.action) {
      case 'cuffEscapeReady': {
        setState(null);
        fill.style.width = '0%';
        timelineFill.style.width = '100%';
        timelineFill.style.backgroundColor = mixColor(0);
        statusText.textContent = 'FESTES';
        rightText.textContent = 'GJØR DEG KLAR';
        show();
        break;
      }
      case 'startCuffEscape': {
        statusText.textContent = 'KJEMPER';
        break;
      }
      case 'updateCuffEscape': {
        const shownProgress = Math.max(0, Math.min(100, data.progress));
        fill.style.width = `${shownProgress}%`;

        const cuffPercent = Math.max(0, Math.min(100, data.cuffPercent));
        timelineFill.style.width = `${100 - cuffPercent}%`;
        timelineFill.style.backgroundColor = mixColor(cuffPercent);
        rightText.textContent = `${Math.round(cuffPercent)}%`;

        if (data.direction === 'left' || data.direction === 'right') {
          pulseArrow(data.direction);
        }
        break;
      }
      case 'stopCuffEscape': {
        if (data.success) {
          fill.style.width = '100%';
          timelineFill.style.width = '0%';
          statusText.textContent = 'FRI';
          rightText.textContent = '100%';
          setState('success');
        } else {
          timelineFill.style.width = '0%';
          timelineFill.style.backgroundColor = mixColor(100);
          statusText.textContent = 'FASTLÅST';
          rightText.textContent = '100%';
          setState('fail');
        }
        hide();
        break;
      }
      default:
        break;
    }
  });
})();
