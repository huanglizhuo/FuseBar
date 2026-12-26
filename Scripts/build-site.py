#!/usr/bin/env python3
"""Generate site/ from site-src/. Usage: build-site.py [--check | --og]

Templates hold both languages side by side as [[English||中文]]; {{name}} is a variable.
--check rebuilds in memory, fails if site/ is stale and verifies the output.
--og re-renders the share images with local Google Chrome.
"""
import datetime, html, json, pathlib, re, subprocess, sys, tempfile
from html.parser import HTMLParser

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "site-src", ROOT / "site"
SITE = "https://fusebar.clothpath.com"
REPO = "https://github.com/huanglizhuo/FuseBar"
LANGS = ("en", "zh")
PAGES = {"home": "/", "privacy": "/privacy/", "changelog": "/changelog/",
         "fusebar-vs-bartender": "/fusebar-vs-bartender/"}
DEFINITION = {
    "en": "FuseBar is a free, native macOS menu bar app that puts system status, app switching, sound, Bluetooth, input sources and Keep Awake into one menu bar ring.",
    "zh": "FuseBar 是一款免费的原生 macOS 菜单栏应用，把系统状态、应用切换、声音、蓝牙、输入源和保持唤醒收进菜单栏的一颗圆环。",
}
# Only "/" redirects, and only on an explicit choice or (with none) a Chinese browser.
REDIRECT = """  <script>try{var s=localStorage.getItem('fusebar-lang');if(s==='zh'||(!s&&/^zh/i.test(navigator.language)))location.replace('/zh/'+location.search+location.hash)}catch(e){}</script>
"""


def read(name):
    return (SRC / name).read_text(encoding="utf-8")


def render(text, lang, values):
    def pick(match):
        pair = match[1].split("||")
        if len(pair) != 2 or not all(s.strip() for s in pair):
            raise SystemExit(f"missing translation: [[{match[1]}]]")
        return pair[LANGS.index(lang)]

    def variable(match):
        if match[1] not in values:
            raise SystemExit("unknown placeholder: {{%s}}" % match[1])
        return values[match[1]]

    # Variables inside a translated pair are resolved after the language is picked.
    out = re.sub(r"\{\{(\w+)\}\}", variable, re.sub(r"\[\[(.*?)\]\]", pick, text, flags=re.S))
    for token in ("[[", "]]", "{{", "}}", "||"):
        if token in re.sub(r"<script[\s\S]*?</script>", "", out):
            raise SystemExit(f"unresolved {token!r} in output")
    return out


def path_for(page, lang):
    return ("/zh" if lang == "zh" else "") + PAGES[page]


def build():
    releases = json.loads(read("releases.json"))
    latest = releases[0]
    date = datetime.date.fromisoformat(latest["date"])
    files = {}
    for lang in LANGS:
        base = "/zh" if lang == "zh" else ""
        for page in PAGES:
            entries = "".join(
                '    <h2>{v} <time datetime="{d}">{d}</time></h2>\n    <ul>\n{items}    </ul>\n'.format(
                    v=r["version"], d=r["date"],
                    items="".join(f"      <li>{html.escape(t, quote=False)}</li>\n" for t in r[lang]))
                for r in releases)
            values = {
                "lang": "zh-Hans" if lang == "zh" else "en",
                "base": base,
                "version": latest["version"],
                "date": latest["date"],
                "date_en": f"{date:%B} {date.day}, {date.year}",
                "date_zh": f"{date.year} 年 {date.month} 月 {date.day} 日",
                "definition": DEFINITION[lang],
                "releases": entries,
                "url": SITE + path_for(page, lang),
                "url_en": SITE + path_for(page, "en"),
                "url_zh": SITE + path_for(page, "zh"),
                "alt_path": path_for(page, "en" if lang == "zh" else "zh"),
                "og_image": f"{SITE}/assets/img/og-{lang}.png",
                "brand_href": "#top" if page == "home" else base + "/",
                "section": "" if page == "home" else base + "/",
                "redirect": REDIRECT if (page, lang) == ("home", "en") else "",
                "jsonld": "",
                "sticky": "",
            }
            head, _, body = read(f"{page}.html").partition("\n\n")
            for line in head.splitlines():
                key, _, value = line.partition(": ")
                values[key] = html.escape(render(value, lang, values))
            values["main"] = render(body, lang, values)
            if page == "home":
                values["sticky"] = render(read("sticky.html"), lang, values)
                data = {
                    "@context": "https://schema.org",
                    "@type": "SoftwareApplication",
                    "name": "FuseBar",
                    "description": DEFINITION[lang],
                    "url": values["url"],
                    "image": values["og_image"],
                    "applicationCategory": "UtilitiesApplication",
                    "operatingSystem": "macOS 14 or later",
                    "softwareVersion": latest["version"],
                    "downloadUrl": REPO + "/releases/latest",
                    "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
                    "inLanguage": ["en", "zh-Hans", "ja", "fr", "es"],
                    "author": {"@type": "Person", "name": "huanglizhuo", "url": "https://github.com/huanglizhuo"},
                    "sameAs": REPO,
                }
                values["jsonld"] = ('  <script type="application/ld+json">\n'
                                    + json.dumps(data, ensure_ascii=False, indent=2).replace("<", "\\u003c")
                                    + "\n  </script>\n")
            files[path_for(page, lang)[1:] + "index.html"] = render(read("base.html"), lang, values)
    files["404.html"] = read("404.html")
    files["robots.txt"] = f"User-agent: *\nAllow: /\n\nSitemap: {SITE}/sitemap.xml\n"
    urls = ""
    for page in PAGES:
        links = "".join(
            f'    <xhtml:link rel="alternate" hreflang="{code}" href="{SITE}{path_for(page, lang)}"/>\n'
            for code, lang in (("en", "en"), ("zh-Hans", "zh"), ("x-default", "en")))
        urls += "".join(f"  <url>\n    <loc>{SITE}{path_for(page, lang)}</loc>\n{links}  </url>\n" for lang in LANGS)
    files["sitemap.xml"] = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
                            'xmlns:xhtml="http://www.w3.org/1999/xhtml">\n' + urls + "</urlset>\n")
    return files


class Page(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.tags, self.ids, self.refs = [], set(), []
        self.feed(text)

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        self.tags.append((tag, a))
        if "id" in a:
            self.ids.add(a["id"])
        self.refs += [a[k] for k in ("href", "src", "poster") if a.get(k)]
        self.refs += [part.split()[0] for part in (a.get("srcset") or "").split(",") if part.strip()]


def check(files):
    stale = [n for n, t in files.items() if not (OUT / n).is_file() or (OUT / n).read_text(encoding="utf-8") != t]
    assert not stale, f"site/ is stale, run Scripts/build-site.py: {stale}"
    pages = {n: Page(t) for n, t in files.items() if n.endswith(".html")}
    alternates = {}
    for name, page in pages.items():
        def count(tag, **attrs):
            return [a for t, a in page.tags if t == tag and all(a.get(k) == v for k, v in attrs.items())]

        assert len(count("title")) == 1 and len(count("h1")) == 1, name
        for ref in page.refs:
            if ref.startswith(SITE):
                ref = ref[len(SITE):]
            if ref.startswith(("https:", "mailto:")):
                continue
            path, _, anchor = ref.partition("#")
            target = name
            if path:
                assert path.startswith("/"), f"{name}: relative reference {ref}"
                target = path[1:] + ("index.html" if path.endswith("/") else "")
                assert (OUT / target).is_file(), f"{name}: missing {ref}"
            if anchor:
                assert anchor in pages[target].ids, f"{name}: missing anchor {ref}"
        for block in re.findall(r'<script type="application/ld\+json">(.*?)</script>', files[name], re.S):
            json.loads(block)
        if name == "404.html":
            continue
        url = SITE + "/" + name.removesuffix("index.html")
        assert len(count("meta", name="description")) == 1, name
        assert [a["href"] for a in count("link", rel="canonical")] == [url], f"{name}: canonical"
        alternates[url] = {a["hreflang"]: a["href"] for a in count("link", rel="alternate")}
        assert set(alternates[url]) == {"en", "zh-Hans", "x-default"}, name
        assert url in alternates[url].values(), name
        for a in count("meta", property="og:image"):
            assert (OUT / a["content"][len(SITE) + 1:]).is_file(), f"{name}: missing share image"
    for url, links in alternates.items():
        for href in links.values():
            assert alternates.get(href) == links, f"hreflang not reciprocal: {url} -> {href}"
    locs = re.findall(r"<loc>(.*?)</loc>", files["sitemap.xml"])
    assert sorted(locs) == sorted(alternates), "sitemap does not match the indexable pages"


def share_images():
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    for lang in LANGS:
        with tempfile.TemporaryDirectory() as tmp:
            page = pathlib.Path(tmp) / "og.html"
            page.write_text(render(read("og.html"), lang, {"lang": "zh-Hans" if lang == "zh" else "en",
                                                           "img": (OUT / "assets/img").as_uri()}), encoding="utf-8")
            subprocess.run([chrome, "--headless", "--hide-scrollbars", "--force-device-scale-factor=1",
                            "--window-size=1200,630", "--allow-file-access-from-files",
                            f"--screenshot={OUT}/assets/img/og-{lang}.png", page.as_uri()],
                           check=True, capture_output=True)


if __name__ == "__main__":
    if "--og" in sys.argv:
        share_images()
    files = build()
    if "--check" in sys.argv:
        check(files)
        print(f"site/ is up to date; {len(files)} files checked")
    else:
        for name, text in files.items():
            (OUT / name).parent.mkdir(parents=True, exist_ok=True)
            (OUT / name).write_text(text, encoding="utf-8")
        print(f"wrote {len(files)} files")
