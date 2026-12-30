#!/usr/bin/env python3
"""Generate site/ from site-src/. Usage: build-site.py [--check | --og | --strings | --deploy | --indexnow]

Templates hold both languages side by side as [[English||中文]]; {{name}} is a variable.
The home page also exists in each EXTRA language that has site-src/i18n/<lang>.json, a map from
the English half of a pair to its translation; --strings prints the map to fill in.
--check rebuilds in memory, fails if site/ is stale and verifies the output.
--og re-renders the share images with local Google Chrome.
--deploy checks, uploads site/ to Cloudflare Pages, waits for it to go live, then runs --indexnow.
--indexnow submits the sitemap URLs to IndexNow; run it only after deploying.
"""
import concurrent.futures, datetime, hashlib, html, json, pathlib, re, ssl, subprocess, sys, tempfile, time, urllib.request
import xml.etree.ElementTree as ET
from html.parser import HTMLParser

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "site-src", ROOT / "site"
SITE = "https://fusebar.clothpath.com"
REPO = "https://github.com/huanglizhuo/FuseBar"
BARTENDER = "https://www.macbartender.com/"
LANGS = ("en", "zh")  # every page
EXTRA = ("ja", "fr", "es")  # home page only
CODE = {"en": "en", "zh": "zh-Hans", "ja": "ja", "fr": "fr", "es": "es"}
OG_LOCALE = {"en": "en_US", "zh": "zh_CN", "ja": "ja_JP", "fr": "fr_FR", "es": "es_ES"}
NAMES = {"en": "English", "zh": "中文", "ja": "日本語", "fr": "Français", "es": "Español"}
MONTHS = ("January", "February", "March", "April", "May", "June", "July", "August",
          "September", "October", "November", "December")
GUIDES = ("keep-mac-awake", "switch-audio-output-mac", "switch-apps-without-dock", "open-mac-apps-by-typing")
PAGES = {"home": "/", "privacy": "/privacy/", "changelog": "/changelog/",
         "fusebar-vs-bartender": "/fusebar-vs-bartender/", **{g: f"/{g}/" for g in GUIDES}}
# Screenshot on each page's share image; pages not listed show the home panel.
CARD_SHOTS = {"keep-mac-awake": "side-keep-awake", "switch-audio-output-mac": "side-sound",
              "switch-apps-without-dock": "coding", "open-mac-apps-by-typing": "search"}
DEFINITION = "[[FuseBar is a free, native macOS menu bar app that puts system status, app switching, sound, Bluetooth, input sources and Keep Awake into one menu bar ring.||FuseBar 是一款免费的原生 macOS 菜单栏应用，把系统状态、应用切换、声音、蓝牙、输入源和保持唤醒收进菜单栏的一颗圆环。]]"
# The app is one JSON-LD entity in every language, so its text is not translated.
FEATURES = [
    "Battery, Wi-Fi and sound status in one menu bar ring",
    "Switch and open apps from one search box, by name, initials or pinyin",
    "Switch sound outputs and connect paired Bluetooth devices",
    "Change input sources",
    "Keep Awake: indefinitely, 1 or 5 hours, or until a set time",
    "Coding layout with project shortcuts",
]
# Date the intro video was first committed.
VIDEO_UPLOADED = "2026-12-27T01:43:59+08:00"
VIDEO_SECONDS = 20
# Only "/" redirects, and only on an explicit choice or (with none) a Chinese browser.
REDIRECT = """  <script>try{var s=localStorage.getItem('fusebar-lang');if(s==='zh'||(!s&&/^zh/i.test(navigator.language)))location.replace('/zh/'+location.search+location.hash)}catch(e){}</script>
"""
GLOBE = """<svg class="globe-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <circle cx="12" cy="12" r="9"></circle>
            <ellipse cx="12" cy="12" rx="4" ry="9"></ellipse>
            <path d="M3 12h18"></path>
          </svg>"""


class Strings(dict):
    """One language's translations; records what the build asks for and what is missing."""
    def __init__(self, *args):
        super().__init__(*args)
        self.used, self.missing = {}, {}

    def translate(self, english):
        self.used[english] = True
        found = self.get(english, "")
        # A straight quote the English does not have would break an HTML attribute.
        if not found.strip() or ('"' in found and '"' not in english):
            self.missing[english] = True
            return english
        return found


class Collect(Strings):
    """For --strings: every string is "translated" to itself, leaving used as the full list."""
    def translate(self, english):
        self.used[english] = True
        return english


I18N = {}


def read(name):
    return (SRC / name).read_text(encoding="utf-8")


def load_translations():
    return {lang: Strings(json.loads(read(f"i18n/{lang}.json")))
            for lang in EXTRA if (SRC / f"i18n/{lang}.json").is_file()}


def render(text, lang, values):
    def pick(match):
        pair = match[1].split("||")
        if len(pair) != 2 or not all(s.strip() for s in pair):
            raise SystemExit(f"missing translation: [[{match[1]}]]")
        return pair[LANGS.index(lang)] if lang in LANGS else I18N[lang].translate(pair[0])

    def variable(match):
        if match[1] not in values:
            raise SystemExit("unknown placeholder: {{%s}}" % match[1])
        return values[match[1]]

    # Variables inside a translated pair are resolved after the language is picked.
    out = re.sub(r"\{\{(\w+)\}\}", variable, re.sub(r"\[\[(.*?)\]\]", pick, text, flags=re.S))
    for token in ("[[", "]]", "{{", "}}", "||"):
        if token in re.sub(r"<(script|style)[\s\S]*?</\1>", "", out):
            raise SystemExit(f"unresolved {token!r} in output")
    return out


def long_date(iso, lang):
    day = datetime.date.fromisoformat(iso)
    if lang == "en":
        return f"{day:%B} {day.day}, {day.year}"
    if lang == "zh":
        return f"{day.year} 年 {day.month} 月 {day.day} 日"
    months = [I18N[lang].translate(m) for m in MONTHS]
    return I18N[lang].translate("{month} {day}, {year}").format(
        month=months[day.month - 1], day="1er" if lang == "fr" and day.day == 1 else day.day, year=day.year)


def languages(page):
    return LANGS + tuple(lang for lang in EXTRA if lang in I18N) if page == "home" else LANGS


def path_for(page, lang):
    return ("" if lang == "en" else "/" + lang) + PAGES[page]


def alternates(page):
    links = [(CODE[lang], SITE + path_for(page, lang)) for lang in languages(page)]
    return links + [("x-default", SITE + path_for(page, "en"))]


def shot(lang):
    return "" if lang == "en" else "-" + lang


def screenshots(lang):
    return [f"{SITE}/assets/img/{name}{shot(lang)}.webp" for name in ("home-panel", "side-wifi", "search", "coding")]


def fallback(text):
    """Screenshots not rendered in a language fall back to the English file."""
    return re.sub(r"(assets/img/[\w-]+?)-(?:zh|ja|fr|es)(-640)?\.webp",
                  lambda m: m[0] if (OUT / m[0]).is_file() else f"{m[1]}{m[2] or ''}.webp", text)


def plain(markup):
    return " ".join(html.unescape(re.sub(r"<[^>]+>", "", markup)).split())


def intro_video(main):
    found = re.search(r'<h2 id="intro-title">(.*?)</h2>.*?<p class="intro__desc"[^>]*>(.*?)</p>', main, re.S)
    if not found:
        raise SystemExit("home.html: intro title or description not found for VideoObject")
    return plain(found[1]), plain(found[2])


def graph(page, lang, values, releases, lastmod):
    url, latest = values["url"], releases[0]
    person, website, app = {"@id": SITE + "/#author"}, {"@id": SITE + "/#website"}, {"@id": SITE + "/#app"}
    title, description = html.unescape(values["title"]), html.unescape(values["description"])
    image = {"@type": "ImageObject", "url": values["og_image"]}
    webpage = {"@type": "WebPage", "@id": url + "#webpage", "url": url, "name": title,
               "description": description, "inLanguage": values["lang"], "dateModified": lastmod,
               "isPartOf": website, "primaryImageOfPage": image, "about": app}
    nodes = [
        {"@type": "WebSite", **website, "name": "FuseBar", "url": SITE + "/",
         "inLanguage": [CODE[x] for x in languages("home")], "publisher": person},
        {"@type": "Person", **person, "name": "Huang Lizhuo", "alternateName": "huanglizhuo",
         "url": "https://github.com/huanglizhuo"},
        {
            "@type": "SoftwareApplication",
            **app,
            "name": "FuseBar",
            "description": DEFINITION[2:].split("||")[0],
            "url": SITE + "/",
            "image": SITE + "/assets/img/og-en.png",
            "screenshot": screenshots(lang),
            "featureList": FEATURES,
            "applicationCategory": "UtilitiesApplication",
            "operatingSystem": "macOS 14 or later",
            "softwareVersion": latest["version"],
            "fileSize": values["zip_size"],
            "datePublished": releases[-1]["date"],
            "dateModified": latest["date"],
            "releaseNotes": SITE + PAGES["changelog"],
            "downloadUrl": values["download_url"],
            "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
            "inLanguage": ["en", "zh-Hans", "ja", "fr", "es"],
            "author": person,
            "sameAs": REPO,
        },
        webpage,
    ]
    if page == "home":
        name, summary = intro_video(values["main"])
        webpage["mainEntity"] = app
        nodes.append({
            "@type": "VideoObject",
            "@id": url + "#video",
            "name": name,
            "description": summary,
            "thumbnailUrl": SITE + "/assets/img/intro-poster.webp",
            "uploadDate": VIDEO_UPLOADED,
            "duration": f"PT{VIDEO_SECONDS}S",
            "contentUrl": SITE + "/assets/fusebar-intro.mp4",
        })
    else:
        crumbs = [("FuseBar", SITE + path_for("home", lang)), (html.unescape(values["crumb"]), url)]
        webpage["breadcrumb"] = {"@id": url + "#breadcrumb"}
        nodes.append({"@type": "BreadcrumbList", "@id": url + "#breadcrumb", "itemListElement": [
            {"@type": "ListItem", "position": i, "name": n, "item": u} for i, (n, u) in enumerate(crumbs, 1)]})
    if "published" in values:
        article = {
            "@type": "Article",
            "@id": url + "#article",
            "headline": title,
            "description": description,
            "inLanguage": values["lang"],
            "datePublished": values["published"],
            "dateModified": values["updated"],
            "author": person,
            "publisher": person,
            "mainEntityOfPage": {"@id": url + "#webpage"},
            "image": values["og_image"],
            "about": app,
        }
        if page == "fusebar-vs-bartender":
            article["mentions"] = {"@type": "SoftwareApplication", "name": "Bartender", "url": BARTENDER,
                                   "operatingSystem": "macOS"}
        nodes.append(article)
    questions = re.findall(r'<div class="faq__item"[^>]*>\s*<h3[^>]*>(.*?)</h3>(.*?)</div>', values["main"], re.S)
    if questions:
        nodes.append({"@type": "FAQPage", "@id": url + "#faqpage", "inLanguage": values["lang"],
                      "isPartOf": {"@id": url + "#webpage"}, "mainEntity": [
                          {"@type": "Question", "name": plain(q),
                           "acceptedAnswer": {"@type": "Answer", "text": plain(a)}} for q, a in questions]})
    data = {"@context": "https://schema.org", "@graph": nodes}
    return ('  <script type="application/ld+json">\n'
            + json.dumps(data, ensure_ascii=False, indent=2).replace("<", "\\u003c")
            + "\n  </script>\n")


class Markdown(HTMLParser):
    """Converts a page's <main> to Markdown. Covers the elements the templates use."""
    BLOCKS = {"main", "section", "article", "div", "figure", "figcaption", "picture", "video",
              "p", "h1", "h2", "h3", "h4", "ul", "ol", "li", "dl", "dt", "dd"}
    SKIP = {"svg", "script", "style", "button", "nav"}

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


def stylesheet():
    css = re.sub(r"/\*.*?\*/", "", read("landing.css"), flags=re.S)
    return "<style>\n" + re.sub(r"\s*\n\s*", "\n", css).strip() + "\n</style>"


def language_switch(page, lang, values):
    if len(languages(page)) == 2:
        other = "zh" if lang == "en" else "en"
        return render(f'''<a class="lang-btn" id="lang-btn" href="{path_for(page, other)}" hreflang="{CODE[other]}" data-lang="{other}" title="[[切换到中文||Switch to English]]" aria-label="[[English — 切换到中文||中文 — Switch to English]]">
          {GLOBE}
          <span>{NAMES[lang]}</span>
        </a>''', lang, values)
    items = "".join(
        f'            <li><a href="{path_for(page, x)}" hreflang="{CODE[x]}" lang="{CODE[x]}" data-lang="{x}"'
        + (' aria-current="true"' if x == lang else "") + f">{NAMES[x]}</a></li>\n" for x in languages(page))
    return render(f'''<details class="lang-menu">
          <summary class="lang-btn" aria-label="{NAMES[lang]} — [[Language||语言]]">
          {GLOBE}
          <span>{NAMES[lang]}</span>
          </summary>
          <ul>
{items}          </ul>
        </details>''', lang, values)


def release_entries(releases, lang):
    out = ""
    for r in releases:
        name = f'<a href="{REPO}/releases/tag/v{r["version"]}">{r["version"]}</a>'
        items = "".join(f"      <li>{html.escape(t, quote=False)}</li>\n" for t in r[lang])
        out += (f'    <h2 id="{anchor(r)}">{name} <time datetime="{r["date"]}">{r["date"]}</time></h2>\n'
                f"    <ul>\n{items}    </ul>\n")
    return out


def anchor(release):
    return "v" + release["version"].replace(".", "-")


def atom(lang, releases):
    url, changelog = SITE + path_for("home", lang) + "feed.xml", SITE + path_for("changelog", lang)
    title = render("[[FuseBar releases||FuseBar 版本更新]]", lang, {})
    entries = ""
    for r in releases:
        items = "<ul>" + "".join(f"<li>{html.escape(t)}</li>" for t in r[lang]) + "</ul>"
        entries += (f'  <entry>\n    <id>{changelog}#{anchor(r)}</id>\n    <title>FuseBar {r["version"]}</title>\n'
                    f'    <updated>{r["date"]}T00:00:00Z</updated>\n'
                    f'    <link rel="alternate" type="text/html" href="{changelog}#{anchor(r)}"/>\n'
                    f'    <content type="html">{html.escape(items)}</content>\n  </entry>\n')
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<feed xmlns="http://www.w3.org/2005/Atom" xml:lang="{CODE[lang]}">\n'
            f"  <id>{url}</id>\n  <title>{title}</title>\n  <updated>{releases[0]['date']}T00:00:00Z</updated>\n"
            "  <author><name>Huang Lizhuo</name><uri>https://github.com/huanglizhuo</uri></author>\n"
            f'  <link rel="self" type="application/atom+xml" href="{url}"/>\n'
            f'  <link rel="alternate" type="text/html" href="{changelog}"/>\n{entries}</feed>\n')


def sitemap(lastmod, videos):
    urls = ""
    for page in PAGES:
        links = "".join(f'    <xhtml:link rel="alternate" hreflang="{code}" href="{href}"/>\n'
                        for code, href in alternates(page))
        for lang in languages(page):
            media = ""
            if page == "home":
                media = "".join(f"    <image:image><image:loc>{src}</image:loc></image:image>\n"
                                for src in screenshots(lang))
                name, summary = (html.escape(t, quote=False) for t in videos[lang])
                media += ("    <video:video>\n"
                          f"      <video:thumbnail_loc>{SITE}/assets/img/intro-poster.webp</video:thumbnail_loc>\n"
                          f"      <video:title>{name}</video:title>\n"
                          f"      <video:description>{summary}</video:description>\n"
                          f"      <video:content_loc>{SITE}/assets/fusebar-intro.mp4</video:content_loc>\n"
                          f"      <video:duration>{VIDEO_SECONDS}</video:duration>\n"
                          f"      <video:publication_date>{VIDEO_UPLOADED}</video:publication_date>\n"
                          "    </video:video>\n")
            urls += (f"  <url>\n    <loc>{SITE}{path_for(page, lang)}</loc>\n"
                     f"    <lastmod>{lastmod[page]}</lastmod>\n{links}{media}  </url>\n")
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
            'xmlns:xhtml="http://www.w3.org/1999/xhtml" '
            'xmlns:image="http://www.google.com/schemas/sitemap-image/1.1" '
            'xmlns:video="http://www.google.com/schemas/sitemap-video/1.1">\n' + urls + "</urlset>\n")


def llms(releases, meta):
    latest = releases[0]
    out = (f"# FuseBar\n\n> {DEFINITION[2:].split('||')[0]}\n\n"
           "- Free: no account, ads, subscription, in-app purchase or analytics.\n"
           "- macOS 14 or later, Apple silicon and Intel; signed with Developer ID and notarized by Apple.\n"
           f"- Current version {latest['version']}, released {latest['date']}, from [GitHub Releases]({REPO}/releases).\n"
           "- Interface languages: English, Simplified Chinese, Japanese, French and Spanish.\n"
           "- It never hides, moves or changes other apps' menu bar icons.\n"
           "- Keep Awake does not keep a Mac awake with the lid closed.\n"
           f"- Source code is public at {REPO}; the repository has no license file.\n")
    for lang in languages("home"):
        out += f"\n## Pages in {NAMES[lang]}\n\n" + "".join(
            f"- [{title}]({url}): {description}\n" for x, title, url, description in meta if x == lang)
    return out


def build():
    """Returns ({path under site/: text}, {share image name: the HTML to screenshot})."""
    releases = json.loads(read("releases.json"))
    latest = releases[0]
    version = latest["version"]
    if not isinstance(latest.get("zip_bytes"), int):
        raise SystemExit(f'releases.json: the latest entry ({version}) needs an integer "zip_bytes"')
    sources = {}
    for page in PAGES:
        head, _, body = read(f"{page}.html").partition("\n\n")
        sources[page] = dict(line.split(": ", 1) for line in head.splitlines()), body
    css = stylesheet()
    script = "/assets/landing.js?v=" + hashlib.sha256((OUT / "assets/landing.js").read_bytes()).hexdigest()[:10]
    files, cards, lastmod, videos, meta = {}, {}, {}, {}, []
    for lang in languages("home"):
        base = "/zh" if lang == "zh" else ""  # other languages link to the English subpages
        for page, (front, body) in sources.items():
            if lang not in languages(page):
                continue
            values = {
                "lang": CODE[lang],
                "base": base,
                "shot": shot(lang),
                "version": version,
                "date": latest["date"],
                "date_en": long_date(latest["date"], "en" if lang == "zh" else lang),
                "date_zh": long_date(latest["date"], "zh"),
                "download_url": f"{REPO}/releases/download/v{version}/FuseBar-{version}-macOS.zip",
                "zip_size": f'{latest["zip_bytes"] / 1_000_000:.1f} MB',
                "releases": release_entries(releases, lang) if page == "changelog" else "",
                "url": SITE + path_for(page, lang),
                "brand_href": "#top" if page == "home" else base + "/",
                "section": "" if page == "home" else base + "/",
                "redirect": REDIRECT if (page, lang) == ("home", "en") else "",
                "md_path": path_for(page, lang) + "index.md",
                "feed": ("/zh" if lang == "zh" else "") + "/feed.xml",
                "script": script,
                "sticky": "",
            }
            values["definition"] = render(DEFINITION, lang, values)
            for key, value in front.items():
                values[key] = html.escape(render(value, lang, values))
            if "updated" not in values:
                raise SystemExit(f'{page}.html: front matter needs "updated: YYYY-MM-DD"')
            datetime.date.fromisoformat(values["updated"])
            if page in ("home", "changelog"):  # both change with every release
                values["updated"] = max(values["updated"], latest["date"])
            lastmod[page] = values["updated"]
            if page != "home":
                if "crumb" not in values:
                    raise SystemExit(f'{page}.html: front matter needs "crumb:"')
                values["breadcrumb"] = render(
                    '<nav class="breadcrumb" aria-label="[[Breadcrumb||面包屑导航]]"><ol>'
                    '<li><a href="{{base}}/">FuseBar</a></li><li aria-current="page">{{crumb}}</li></ol></nav>',
                    lang, values)
                values["byline"] = render(
                    '<p class="byline">[[By ||作者：]]<a href="https://github.com/huanglizhuo">Huang Lizhuo</a> · '
                    '[[Updated||更新于]] <time datetime="{{updated}}">' + long_date(values["updated"], lang)
                    + "</time></p>", lang, values)
                related = [(path_for(x, lang), html.escape(render(sources[x][0]["crumb"], lang, values)))
                           for x in (*GUIDES, "fusebar-vs-bartender") if x != page]
                related.append((path_for("home", lang), render("[[FuseBar home page||FuseBar 首页]]", lang, values)))
                values["related"] = (render('<h2 id="related">[[Related pages||相关页面]]</h2>', lang, values) + '<ul class="related">'
                                     + "".join(f'<li><a href="{u}">{n}</a></li>' for u, n in related) + "</ul>")
            values["main"] = render(body, lang, values)

            # Share image: home and privacy share one per language.
            own = page not in ("home", "privacy")
            values["og_image"] = f"{SITE}/assets/img/og-{page + '-' if own else ''}{lang}.png"
            values["og_alt"] = (values["crumb"] + render("[[: FuseBar screenshot with sample data||：FuseBar 示例数据截图]]", lang, values)
                                if own else render(
                "[[FuseBar, a free Mac menu bar app, with its panel shown with sample data||FuseBar，免费 Mac 菜单栏工具，配示例数据的面板图]]",
                lang, values))
            if page != "privacy":
                if own:
                    heading = plain(re.search(r"<h1[^>]*>(.*?)</h1>", values["main"], re.S)[1])
                    width = len(heading) + sum("\u2e80" <= c <= "\u9fff" for c in heading)  # CJK counts double
                    size = 68 if width <= 18 else 56 if width <= 36 else 46
                    heading = html.escape(heading, quote=False)
                else:
                    heading = render("[[More room for code.||少一排图标，<br>多一块屏幕。]]", lang, values)
                    size = 76 if lang == "en" else 62
                name = CARD_SHOTS.get(page, "home-panel")
                cards[values["og_image"].rsplit("/", 1)[1]] = render(read("og.html"), lang, {
                    "lang": CODE[lang], "heading": heading, "size": str(size), "img": (OUT / "assets/img").as_uri(),
                    "card": name + shot(lang), "fit": "wide" if name.startswith("side-") else "tall"})

            article = "published" in values
            head = [f'<meta property="og:type" content="{"article" if article else "website"}">']
            if article:
                datetime.date.fromisoformat(values["published"])
                head += [f'<meta property="article:published_time" content="{values["published"]}">',
                         f'<meta property="article:modified_time" content="{values["updated"]}">']
            head.append(f'<meta property="og:locale" content="{OG_LOCALE[lang]}">')
            head += [f'<meta property="og:locale:alternate" content="{OG_LOCALE[x]}">'
                     for x in languages(page) if x != lang]
            values["og_meta"] = "".join(f"  {line}\n" for line in head)
            values["alternates"] = "".join(f'  <link rel="alternate" hreflang="{code}" href="{href}">\n'
                                           for code, href in alternates(page))
            values["lang_switch"] = language_switch(page, lang, values)
            if page == "home":
                values["sticky"] = render(read("sticky.html"), lang, values)
                videos[lang] = intro_video(values["main"])
            values["jsonld"] = graph(page, lang, values, releases, lastmod[page])
            out = path_for(page, lang)[1:]
            files[out + "index.html"] = render(read("base.html"), lang, values).replace("<!-- css -->", css)
            label = render("[[Updated: ||更新日期：]]", lang, values)
            files[out + "index.md"] = (f'Canonical: {values["url"]}\n\n{label}{lastmod[page]}\n\n'
                                       + Markdown(values["main"], values["url"]).result())
            meta.append((lang, html.unescape(values["title"]), SITE + values["md_path"],
                         html.unescape(values["description"])))
    missing = {lang: list(strings.missing) for lang, strings in I18N.items() if strings.missing}
    if missing:
        raise SystemExit("missing or unusable translations (site-src/i18n/<lang>.json):\n"
                         + json.dumps(missing, ensure_ascii=False, indent=2))
    files["404.html"] = read("404.html").replace("<!-- css -->", css)
    files["robots.txt"] = f"User-agent: *\nAllow: /\n\nSitemap: {SITE}/sitemap.xml\n"
    files["sitemap.xml"] = sitemap(lastmod, videos)
    for lang in LANGS:
        files[path_for("home", lang)[1:] + "feed.xml"] = atom(lang, releases)
    files["llms.txt"] = llms(releases, meta)
    return ({name: fallback(text) for name, text in files.items()},
            {name: fallback(text) for name, text in cards.items()})


class Page(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.tags, self.ids, self.refs = [], set(), []
        self.faq, self.depth, self.question = [], 0, False  # visible [question, answer] pairs
        self.feed(text)
        self.faq = [[" ".join(q.split()), " ".join(a.split())] for q, a in self.faq]

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        self.tags.append((tag, a))
        if "id" in a:
            self.ids.add(a["id"])
        self.refs += [a[k] for k in ("href", "src", "poster") if a.get(k)]
        self.refs += [part.split()[0] for part in (a.get("srcset") or "").split(",") if part.strip()]
        if tag == "div" and (self.depth or a.get("class") == "faq__item"):
            if not self.depth:
                self.faq.append(["", ""])
            self.depth += 1
        elif self.depth and tag == "h3":
            self.question = True

    def handle_endtag(self, tag):
        if tag == "div" and self.depth:
            self.depth -= 1
        elif tag == "h3":
            self.question = False

    def handle_data(self, data):
        if self.depth:
            self.faq[-1][0 if self.question else 1] += data


def target_of(path):
    path = path.partition("?")[0]
    return path[1:] + ("index.html" if path.endswith("/") else "")


def check(files, cards):
    stale = [n for n, t in files.items() if not (OUT / n).is_file() or (OUT / n).read_text(encoding="utf-8") != t]
    assert not stale, f"site/ is stale, run Scripts/build-site.py: {stale}"
    for lang, strings in I18N.items():
        unused = [key for key in strings if key not in strings.used]
        assert not unused, f"site-src/i18n/{lang}.json: unused keys {unused}"
    for name, markup in cards.items():
        for image in re.findall(r'src="file://[^"]*?/(assets/img/[^"]+)"', markup):
            assert (OUT / image).is_file(), f"{name}: missing {image}"
    pages = {n: Page(t) for n, t in files.items() if n.endswith(".html")}
    version = json.loads(read("releases.json"))[0]["version"]
    download = f"{REPO}/releases/download/v{version}/FuseBar-{version}-macOS.zip"
    assert download in pages["index.html"].refs, "home: missing latest download link"
    keys = key_files()
    assert len(keys) == 1 and keys[0].read_text(encoding="utf-8").strip() == keys[0].stem, f"IndexNow key: {keys}"

    def exists(name, ref):
        path, _, fragment = ref.partition("#")
        target = name
        if path:
            assert path.startswith("/"), f"{name}: relative reference {ref}"
            target = target_of(path)
            assert target in files or (OUT / target).is_file(), f"{name}: missing {ref}"
        return target, fragment

    # Every absolute URL of this site, wherever it appears (JSON-LD, meta, XML, Markdown, llms.txt).
    for name, text in files.items():
        for path in re.findall(re.escape(SITE) + r"(/[^\s\"'<>()\[\]#]*)", text):
            exists(name, path.rstrip(".,:;"))

    links_by_url = {}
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
            target, fragment = exists(name, ref)
            if fragment:
                assert fragment in pages[target].ids, f"{name}: missing anchor {ref}"
        assert not count("link", rel="stylesheet"), f"{name}: stylesheet must be inline"
        entities = []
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

            entities = json.loads(block)["@graph"]
            walk(entities)
            assert used <= defined, f"{name}: unresolved JSON-LD @id {used - defined}"
        faq = [[q["name"], q["acceptedAnswer"]["text"]]
               for node in entities if node["@type"] == "FAQPage" for q in node["mainEntity"]]
        assert faq == page.faq, f"{name}: FAQ JSON-LD differs from the visible questions"
        if name == "404.html":
            continue
        md = name.removesuffix("html") + "md"
        assert md in files, f"{name}: no Markdown version"
        assert [a["href"] for a in count("link", rel="alternate", type="text/markdown")] == ["/" + md], name
        assert len(count("link", rel="alternate", type="application/atom+xml")) == 1, f"{name}: feed link"
        url = SITE + "/" + name.removesuffix("index.html")
        assert [node["url"] for node in entities if node["@type"] == "WebPage"] == [url], f"{name}: WebPage"
        assert len(count("meta", name="description")) == 1, name
        assert [a["href"] for a in count("link", rel="canonical")] == [url], f"{name}: canonical"
        links_by_url[url] = {a["hreflang"]: a["href"] for a in count("link", rel="alternate") if "hreflang" in a}
        assert url in links_by_url[url].values(), name
        assert links_by_url[url].get("x-default") == links_by_url[url].get("en"), f"{name}: x-default"
        assert count("meta", property="og:image") and count("meta", property="og:image:alt"), name
    for url, links in links_by_url.items():
        for href in links.values():
            assert links_by_url.get(href) == links, f"hreflang not reciprocal: {url} -> {href}"

    ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9", "x": "http://www.w3.org/1999/xhtml",
          "a": "http://www.w3.org/2005/Atom"}
    listed = {}
    for node in ET.fromstring(files["sitemap.xml"].encode()).findall("s:url", ns):
        listed[node.findtext("s:loc", namespaces=ns)] = {
            link.get("hreflang"): link.get("href") for link in node.findall("x:link", ns)}
    assert listed == links_by_url, "sitemap does not match the indexable pages and their hreflang"
    for name in (n for n in files if n.endswith("feed.xml")):
        feed = ET.fromstring(files[name].encode())
        for element in ("a:id", "a:title", "a:updated", "a:author/a:name", "a:link", "a:entry"):
            assert feed.find(element, ns) is not None, f"{name}: no {element}"
        for entry in feed.findall("a:entry", ns):
            assert all(entry.findtext(f"a:{e}", namespaces=ns) for e in ("id", "title", "updated", "content")), name
            target, fragment = exists(name, entry.find("a:link", ns).get("href").removeprefix(SITE))
            assert fragment in pages[target].ids, f"{name}: missing anchor {fragment}"


def key_files():
    return [p for p in OUT.glob("*.txt") if re.fullmatch(r"[0-9a-f]{32}", p.stem)]


def indexnow(files):
    key = key_files()[0].stem
    urls = re.findall(r"<loc>(.*?)</loc>", files["sitemap.xml"])
    body = {"host": SITE.removeprefix("https://"), "key": key,
            "keyLocation": f"{SITE}/{key}.txt", "urlList": urls}
    request = urllib.request.Request("https://api.indexnow.org/indexnow", json.dumps(body).encode(),
                                     {"Content-Type": "application/json; charset=utf-8"})
    # python.org builds of Python ship without root certificates; use the ones macOS provides.
    context = ssl.create_default_context(cafile="/etc/ssl/cert.pem")
    with urllib.request.urlopen(request, timeout=30, context=context) as response:
        print(f"IndexNow: HTTP {response.status} for {len(urls)} URLs")


def share_images(cards):
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

    def shoot(card):
        name, markup = card
        with tempfile.TemporaryDirectory() as tmp:
            page = pathlib.Path(tmp) / "og.html"
            page.write_text(markup, encoding="utf-8")
            subprocess.run([chrome, "--headless", "--hide-scrollbars", "--force-device-scale-factor=1",
                            "--window-size=1200,630", "--allow-file-access-from-files",
                            f"--user-data-dir={tmp}/profile", "--no-first-run",
                            f"--screenshot={OUT}/assets/img/{name}", page.as_uri()],
                           check=True, capture_output=True, timeout=60)

    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(shoot, cards.items()))
    print(f"rendered {len(cards)} share images")


def deploy(files, cards):
    check(files, cards)
    if subprocess.run(["npx", "wrangler", "pages", "deploy", "site", "--project-name", "fusebar",
                       "--branch", "main"], cwd=ROOT).returncode:
        raise SystemExit("deploy failed: wrangler")
    # Cloudflare may add its analytics script before </body>, so compare only up to </main>.
    expected = files["index.html"].partition("</main>")[0]
    context = ssl.create_default_context(cafile="/etc/ssl/cert.pem")
    pages = re.findall(r"<loc>(.*?)</loc>", files["sitemap.xml"])
    end, problem = time.monotonic() + 120, ""
    while time.monotonic() < end:
        problem = ""
        try:
            request = urllib.request.Request(f"{SITE}/?deploy={int(time.time())}",
                                             headers={"User-Agent": "fusebar-build-site"})
            with urllib.request.urlopen(request, timeout=15, context=context) as response:
                current = response.read().decode("utf-8").partition("</main>")[0] == expected
            if current:
                # New pages can return 404 for a few seconds after the home page updates.
                for problem in pages:
                    urllib.request.urlopen(urllib.request.Request(
                        problem, headers={"User-Agent": "fusebar-build-site"}), timeout=15, context=context).close()
                print(f"live site serves the new home page and all {len(pages)} sitemap pages")
                break
            problem = "still serving a different home page"
        except (OSError, UnicodeDecodeError) as error:
            problem = f"{problem} {error}".strip()
        time.sleep(5)
    else:
        raise SystemExit(f"deployed, but {SITE}/ did not fully update within 2 minutes ({problem}); "
                         "IndexNow not submitted")
    indexnow(files)


if __name__ == "__main__":
    if "--strings" in sys.argv:
        I18N.update(ja=Collect())
        build()
        print(json.dumps(dict.fromkeys(I18N["ja"].used, ""), ensure_ascii=False, indent=2))
        sys.exit()
    I18N.update(load_translations())
    files, cards = build()
    if "--og" in sys.argv:
        share_images(cards)
    if "--check" in sys.argv:
        check(files, cards)
        print(f"site/ is up to date; {len(files)} files checked")
    elif "--deploy" in sys.argv:
        deploy(files, cards)
    elif "--indexnow" in sys.argv:
        indexnow(files)
    else:
        for name, text in files.items():
            (OUT / name).parent.mkdir(parents=True, exist_ok=True)
            (OUT / name).write_text(text, encoding="utf-8")
        print(f"wrote {len(files)} files")
