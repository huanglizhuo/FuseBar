(() => {
  // Remember the language only when the visitor picks one; read by the redirect on "/".
  const remember = (event) => {
    try {
      localStorage.setItem('fusebar-lang', event.currentTarget.dataset.lang);
    } catch {}
  };
  document.querySelectorAll('a[data-lang]').forEach((link) => {
    link.addEventListener('click', remember);
    link.addEventListener('auxclick', (event) => event.button === 1 && remember(event));
  });

  const stickyCta = document.getElementById('sticky-cta');
  if (!stickyCta) return;
  let heroInView = true;
  let installInView = false;
  function updateStickyCta() {
    const show = !heroInView && !installInView;
    stickyCta.classList.toggle('is-visible', show);
    stickyCta.setAttribute('aria-hidden', show ? 'false' : 'true');
    stickyCta.inert = !show;
  }

  if ('IntersectionObserver' in window) {
    const heroEl = document.querySelector('.hero');
    const installEl = document.getElementById('install');
    const ctaObserver = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.target === heroEl) heroInView = entry.isIntersecting;
        if (entry.target === installEl) installInView = entry.isIntersecting;
      });
      updateStickyCta();
    }, { threshold: 0 });
    ctaObserver.observe(heroEl);
    ctaObserver.observe(installEl);
  } else {
    stickyCta.style.display = 'none';
  }
})();
