(() => {
  const root = document.documentElement;
  let lang = 'en';
  try {
    const saved = localStorage.getItem('fusebar-site-lang');
    if (saved === 'zh' || saved === 'en') {
      lang = saved;
    } else {
      const systemLang = navigator.language || (navigator.languages && navigator.languages[0]) || '';
      lang = systemLang.toLowerCase().startsWith('zh') ? 'zh' : 'en';
    }
  } catch {
    const systemLang = navigator.language || '';
    lang = systemLang.toLowerCase().startsWith('zh') ? 'zh' : 'en';
  }

  const meta = {
    en: {
      title: 'FuseBar — More room for code on macOS',
      description: 'FuseBar puts system status, app switching, sound, Bluetooth, input sources, and Keep Awake into one compact menu bar ring. Free, native, and notarized for macOS 14+.',
      label: '中文',
      buttonText: 'English',
      buttonTitle: 'Switch to Chinese'
    },
    zh: {
      title: 'FuseBar — 把屏幕留给代码',
      description: 'FuseBar 把系统状态、应用切换、声音、蓝牙、输入源和保持唤醒收进菜单栏的一颗圆环。免费、原生，经 Apple 公证，支持 macOS 14 及以上。',
      label: 'English',
      buttonText: '中文',
      buttonTitle: '切换到英文'
    }
  };

  function applyLang(next) {
    lang = next === 'zh' ? 'zh' : 'en';
    root.lang = lang === 'zh' ? 'zh-Hans' : 'en';
    document.querySelectorAll('[data-en][data-zh]').forEach((el) => {
      el.textContent = el.dataset[lang];
    });
    document.querySelectorAll('[data-en-label]').forEach((el) => {
      el.setAttribute('aria-label', el.dataset[`${lang}Label`]);
    });
    document.querySelectorAll('[data-en-alt]').forEach((el) => {
      el.alt = el.dataset[`${lang}Alt`];
    });
    document.title = meta[lang].title;
    document.querySelector('meta[name="description"]').setAttribute('content', meta[lang].description);
    const langBtn = document.getElementById('lang-btn');
    document.getElementById('lang-btn-text').textContent = meta[lang].buttonText;
    langBtn.setAttribute('aria-label', meta[lang].buttonTitle);
    langBtn.title = meta[lang].buttonTitle;
    try {
      localStorage.setItem('fusebar-site-lang', lang);
    } catch {}
  }

  document.getElementById('lang-btn').addEventListener('click', () => applyLang(lang === 'en' ? 'zh' : 'en'));

  const stickyCta = document.getElementById('sticky-cta');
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

  applyLang(lang);
})();
