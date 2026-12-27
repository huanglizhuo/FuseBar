#!/usr/bin/env python3
"""Generate site/ from site-src/. Usage: build-site.py [--check | --og | --indexnow]

Templates hold both languages side by side as [[English||中文]]; {{name}} is a variable.
--check rebuilds in memory, fails if site/ is stale and verifies the output.
--og re-renders the share images with local Google Chrome.
--indexnow submits the sitemap URLs to IndexNow; run it only after deploying.
"""
import datetime, html, json, pathlib, re, subprocess, sys, tempfile, urllib.request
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
CRUMBS = {"privacy": "[[Privacy policy||隐私政策]]", "changelog": "[[Changelog||更新日志]]",
          "fusebar-vs-bartender": "[[FuseBar vs Bartender||FuseBar 和 Bartender 对比]]"}
FEATURES = [
    "[[Battery, Wi-Fi and sound status in one menu bar ring||一个菜单栏圆环显示电量、Wi-Fi 和声音状态]]",
    "[[Switch and open apps from one search box, by name, initials or pinyin||一个搜索框按名称、首字母或拼音打开和切换应用]]",
    "[[Switch sound outputs and connect paired Bluetooth devices||切换声音输出、连接已配对的蓝牙设备]]",
    "[[Change input sources||切换输入源]]",
    "[[Keep Awake: indefinitely, 1 or 5 hours, or until a set time||保持唤醒：不限时、1 或 5 小时，或直到设定时刻]]",
    "[[Coding layout with project shortcuts||带项目入口的编码布局]]",
]
SCREENSHOTS = [f"{SITE}/assets/img/{name}.webp" for name in ("home-panel", "side-wifi", "search", "coding")]
# Date the intro video was first committed.
VIDEO_UPLOADED = "2026-12-27T01:43:59+08:00"
ARTICLE_PUBLISHED = "2026-12-27"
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


def graph(page, lang, values, releases):
    url, latest = values["url"], releases[0]
    person, website = {"@id": SITE + "/#author"}, SITE + "/#website"
    nodes = [
        {"@type": "WebSite", "@id": website, "name": "FuseBar", "url": SITE + "/",
         "inLanguage": ["en", "zh-Hans"], "publisher": person},
        {"@type": "Person", **person, "name": "Huang Lizhuo", "alternateName": "huanglizhuo",
         "url": "https://github.com/huanglizhuo"},
    ]
    if page == "home":
        video = re.search(r'<h2 id="intro-title">(.*?)</h2>.*?<p class="intro__desc"[^>]*>(.*?)</p>',
                          values["main"], re.S)
        if not video:
            raise SystemExit("home.html: intro title or description not found for VideoObject")
        name, description = (html.unescape(re.sub(r"<[^>]+>", "", t)) for t in video.groups())
        nodes += [{
            "@type": "SoftwareApplication",
            "@id": SITE + "/#app",
            "name": "FuseBar",
            "description": DEFINITION[lang],
            "url": url,
            "image": values["og_image"],
            "screenshot": SCREENSHOTS,
            "featureList": [render(f, lang, values) for f in FEATURES],
            "applicationCategory": "UtilitiesApplication",
            "operatingSystem": "macOS 14 or later",
            "softwareVersion": latest["version"],
            "fileSize": values["zip_size"],
            "datePublished": releases[-1]["date"],
            "dateModified": latest["date"],
            "releaseNotes": SITE + path_for("changelog", lang),
            "downloadUrl": values["download_url"],
            "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
            "inLanguage": ["en", "zh-Hans", "ja", "fr", "es"],
            "author": person,
            "sameAs": REPO,
        }, {
            "@type": "VideoObject",
            "@id": url + "#video",
            "name": name,
            "description": description,
            "thumbnailUrl": SITE + "/assets/img/intro-poster.webp",
            "uploadDate": VIDEO_UPLOADED,
            "duration": "PT20S",
            "contentUrl": SITE + "/assets/fusebar-intro.mp4",
        }]
    else:
        crumbs = [("FuseBar", SITE + path_for("home", lang)), (render(CRUMBS[page], lang, values), url)]
        nodes.append({"@type": "BreadcrumbList", "@id": url + "#breadcrumb", "itemListElement": [
            {"@type": "ListItem", "position": i, "name": n, "item": u} for i, (n, u) in enumerate(crumbs, 1)]})
    if page == "fusebar-vs-bartender":
        nodes.append({
            "@type": "Article",
            "@id": url + "#article",
            "headline": html.unescape(values["title"]),
            "description": html.unescape(values["description"]),
            "inLanguage": values["lang"],
            "datePublished": ARTICLE_PUBLISHED,
            "dateModified": values["updated"],
            "author": person,
            "publisher": person,
            "mainEntityOfPage": url,
            "image": values["og_image"],
        })
    data = {"@context": "https://schema.org", "@graph": nodes}
    return ('  <script type="application/ld+json">\n'
            + json.dumps(data, ensure_ascii=False, indent=2).replace("<", "\\u003c")
            + "\n  </script>\n")


class Markdown(HTMLParser):
    """Converts a page's <main> to Markdown. Covers the elements the templates use."""
    BLOCKS = {"main", "section", "article", "div", "figure", "figcaption", "picture", "video",
              "p", "h1", "h2", "h3", "h4", "ul", "ol", "li", "dl", "dt", "dd"}
    SKIP = {"svg", "script", "style", "button"}

    def __init__(self, text, url):
        super().__init__()
        self.url, self.blocks, self.text, self.marks = url, [], "", []
        self.skip, self.lists, self.rows = 0, [], []
        self.feed(text)
        self.flush()

    def flush(self, prefix="", item=False):
        text = " ".join(self.text.split())
        self.text = ""
        if text:
            if item and self.lists[-1][0] == "ol":
                text = re.sub(r"^\d+\.\s*", "", text)  # the template already numbers its steps
            self.blocks.append((prefix + text, item))

    def absolute(self, ref):
        return self.url + ref if ref.startswith("#") else SITE + ref if ref.startswith("/") else ref

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag in self.SKIP:
            self.skip += 1
        if self.skip:
            return
        if tag in self.BLOCKS or tag == "table":
            self.flush()
        if tag in ("ul", "ol"):  # ponytail: flat lists only, track depth if a template ever nests them
            self.lists.append([tag, 0])
        elif tag == "tr":
            self.rows.append([])
        elif tag in ("td", "th"):
            self.text = ""
        elif tag == "img":
            self.text += f' ![{a.get("alt", "")}]({self.absolute(a["src"])}) '
        elif tag == "br":
            self.text += " "
        elif tag in ("a", "strong", "code", "span"):
            self.marks.append((len(self.text), a))

    def handle_endtag(self, tag):
        if tag in self.SKIP:
            self.skip -= 1
            return
        if self.skip:
            return
        if tag in ("a", "strong", "code", "span"):
            start, a = self.marks.pop()
            head, inner = self.text[:start], self.text[start:].strip()
            if tag == "a" and a.get("href"):
                self.text = f'{head}[{inner}]({self.absolute(a["href"])})'
            elif tag == "strong":
                # Trailing punctuation stays outside, or CommonMark will not close the bold before CJK text.
                core = inner.rstrip(":：。.")
                self.text = f"{head}**{core}**{inner[len(core):]}"
            elif tag == "code":
                self.text = f"{head}`{inner}`"
            elif a.get("class") in ("key-label", "step-term"):
                self.text += " — "
        elif tag in ("td", "th"):
            self.rows[-1].append(" ".join(self.text.split()).replace("|", "\\|"))
            self.text = ""
        elif tag == "table":
            lines = ["| " + " | ".join(row) + " |" for row in self.rows]
            lines.insert(1, "|" + " --- |" * len(self.rows[0]))
            self.blocks.append(("\n".join(lines), False))
            self.text, self.rows = "", []
        elif tag == "li":
            kind = self.lists[-1]
            kind[1] += 1
            self.flush(f"{kind[1]}. " if kind[0] == "ol" else "- ", item=True)
        elif tag == "dt":
            self.text = f"**{self.text.strip()}**"
            self.flush()
        elif tag[0] == "h" and tag[1:].isdigit():
            self.flush("#" * int(tag[1]) + " ")
        elif tag in self.BLOCKS:
            self.flush()
            if tag in ("ul", "ol"):
                self.lists.pop()

    def handle_data(self, data):
        if not self.skip:
            self.text += re.sub(r"\s+", " ", data)

    def result(self):
        out, was_item = "", False
        for block, item in self.blocks:
            out += ("" if not out else "\n" if item and was_item else "\n\n") + block
            was_item = item
        return out + "\n"


def build():
    releases = json.loads(read("releases.json"))
    latest = releases[0]
    date = datetime.date.fromisoformat(latest["date"])
    version = latest["version"]
    if not isinstance(latest.get("zip_bytes"), int):
        raise SystemExit(f'releases.json: the latest entry ({version}) needs an integer "zip_bytes"')
    files, lastmod = {}, {}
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
                "download_url": f"{REPO}/releases/download/v{version}/FuseBar-{version}-macOS.zip",
                "zip_size": f'{latest["zip_bytes"] / 1_000_000:.1f} MB',
                "releases": entries,
                "url": SITE + path_for(page, lang),
                "url_en": SITE + path_for(page, "en"),
                "url_zh": SITE + path_for(page, "zh"),
                "alt_path": path_for(page, "en" if lang == "zh" else "zh"),
                "og_image": f"{SITE}/assets/img/og-{lang}.png",
                "brand_href": "#top" if page == "home" else base + "/",
                "section": "" if page == "home" else base + "/",
                "redirect": REDIRECT if (page, lang) == ("home", "en") else "",
                "md_path": path_for(page, lang) + "index.md",
                "sticky": "",
            }
            if page == "changelog":
                values["updated"] = latest["date"]
            head, _, body = read(f"{page}.html").partition("\n\n")
            for line in head.splitlines():
                key, _, value = line.partition(": ")
                values[key] = html.escape(render(value, lang, values))
            values["main"] = render(body, lang, values)
            if "updated" not in values:
                raise SystemExit(f'{page}.html: front matter needs "updated: YYYY-MM-DD"')
            datetime.date.fromisoformat(values["updated"])
            lastmod[page] = max(values["updated"], latest["date"]) if page == "home" else values["updated"]
            if page == "home":
                values["sticky"] = render(read("sticky.html"), lang, values)
            values["jsonld"] = graph(page, lang, values, releases)
            out = path_for(page, lang)[1:]
            files[out + "index.html"] = render(read("base.html"), lang, values)
            label = render("[[Updated: ||更新日期：]]", lang, values)
            files[out + "index.md"] = (f'Canonical: {values["url"]}\n\n{label}{lastmod[page]}\n\n'
                                       + Markdown(values["main"], values["url"]).result())
    files["404.html"] = read("404.html")
    files["robots.txt"] = f"User-agent: *\nAllow: /\n\nSitemap: {SITE}/sitemap.xml\n"
    urls = ""
    for page in PAGES:
        links = "".join(
            f'    <xhtml:link rel="alternate" hreflang="{code}" href="{SITE}{path_for(page, lang)}"/>\n'
            for code, lang in (("en", "en"), ("zh-Hans", "zh"), ("x-default", "en")))
        images = "".join(f"    <image:image><image:loc>{src}</image:loc></image:image>\n"
                         for src in SCREENSHOTS) if page == "home" else ""
        urls += "".join(f"  <url>\n    <loc>{SITE}{path_for(page, lang)}</loc>\n"
                        f"    <lastmod>{lastmod[page]}</lastmod>\n{links}{images}  </url>\n" for lang in LANGS)
    files["sitemap.xml"] = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
                            'xmlns:xhtml="http://www.w3.org/1999/xhtml" '
                            'xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">\n' + urls + "</urlset>\n")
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
    version = json.loads(read("releases.json"))[0]["version"]
    download = f"{REPO}/releases/download/v{version}/FuseBar-{version}-macOS.zip"
    assert download in pages["index.html"].refs, "home: missing latest download link"
    keys = key_files()
    assert len(keys) == 1 and keys[0].read_text(encoding="utf-8").strip() == keys[0].stem, f"IndexNow key: {keys}"
    alternates = {}
    for name, page in pages.items():
        def count(tag, **attrs):
            return [a for t, a in page.tags if t == tag and all(a.get(k) == v for k, v in attrs.items())]

        assert len(count("title")) == 1 and len(count("h1")) == 1, name
        for ref in page.refs:
            assert "/releases/download/" not in ref or ref == download, f"{name}: old download {ref}"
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
            defined, used = set(), set()

            def walk(node):
                if isinstance(node, dict):
                    if "@id" in node:
                        (used if len(node) == 1 else defined).add(node["@id"])
                    node = list(node.values())
                if isinstance(node, list):
                    for child in node:
                        walk(child)

            walk(json.loads(block))
            assert used <= defined, f"{name}: unresolved JSON-LD @id {used - defined}"
        if name == "404.html":
            continue
        md = name.removesuffix("html") + "md"
        assert md in files, f"{name}: no Markdown version"
        assert [a["href"] for a in count("link", rel="alternate", type="text/markdown")] == ["/" + md], name
        url = SITE + "/" + name.removesuffix("index.html")
        assert len(count("meta", name="description")) == 1, name
        assert [a["href"] for a in count("link", rel="canonical")] == [url], f"{name}: canonical"
        alternates[url] = {a["hreflang"]: a["href"] for a in count("link", rel="alternate") if "hreflang" in a}
        assert set(alternates[url]) == {"en", "zh-Hans", "x-default"}, name
        assert url in alternates[url].values(), name
        for a in count("meta", property="og:image"):
            assert (OUT / a["content"][len(SITE) + 1:]).is_file(), f"{name}: missing share image"
    for url, links in alternates.items():
        for href in links.values():
            assert alternates.get(href) == links, f"hreflang not reciprocal: {url} -> {href}"
    locs = re.findall(r"<loc>(.*?)</loc>", files["sitemap.xml"])
    assert sorted(locs) == sorted(alternates), "sitemap does not match the indexable pages"


def key_files():
    return [p for p in OUT.glob("*.txt") if re.fullmatch(r"[0-9a-f]{32}", p.stem)]


def indexnow(files):
    key = key_files()[0].stem
    urls = re.findall(r"<loc>(.*?)</loc>", files["sitemap.xml"])
    body = {"host": SITE.removeprefix("https://"), "key": key,
            "keyLocation": f"{SITE}/{key}.txt", "urlList": urls}
    request = urllib.request.Request("https://api.indexnow.org/indexnow", json.dumps(body).encode(),
                                     {"Content-Type": "application/json; charset=utf-8"})
    with urllib.request.urlopen(request, timeout=30) as response:
        print(f"IndexNow: HTTP {response.status} for {len(urls)} URLs")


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
    elif "--indexnow" in sys.argv:
        indexnow(files)
    else:
        for name, text in files.items():
            (OUT / name).parent.mkdir(parents=True, exist_ok=True)
            (OUT / name).write_text(text, encoding="utf-8")
        print(f"wrote {len(files)} files")
