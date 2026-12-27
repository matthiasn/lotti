"""Do export ZIPs hold links to your own posts, and how does Facebook word a
post on somebody's timeline? Prints field names, the shape of web addresses,
and sentences with every name blanked out. Never a post, a name or an address.
Reads the ZIPs, writes nothing, uses no network.
With the JSON and the HTML export of Facebook together it also says whether the
links of the one can be matched with the posts of the other.
Usage: python3 tool/social_export_links.py facebook-*.zip instagram-*.zip
"""
import collections, html.parser, json, re, sys, zipfile
from urllib.parse import urlsplit

LABELLED = re.compile(r'/(media/(posts|other_content)|posts/posts_on_other_pages_and_profiles)\.json$')
POSTS = re.compile(r'/posts/your_posts[^/]*\.json$')
# Words with a capital that are no names.
KEPT = {'Chronik', 'Timeline', 'Facebook', 'Instagram', 'Beitrag', 'Foto', 'Fotos', 'Video', 'Videos', 'Link',
        'Status', 'Album', 'Gruppe', 'Veranstaltung', 'Seite', 'Profil', 'Profilbild', 'Titelbild'}

def plain(text):
    try:
        return text.encode('latin-1').decode('utf-8')
    except UnicodeError:
        return text

def shape(value):
    """What kind of value it is, without any of it."""
    if isinstance(value, bool) or value is None:
        return type(value).__name__
    if isinstance(value, (int, float)):
        return 'number'
    if not value.strip():
        return 'empty'
    if re.fullmatch(r'\d+', value):
        return 'digits (id?)' if len(value) > 11 else 'digits'
    if not re.match(r'https?://', value):
        return 'text'
    url = urlsplit(value)
    host = url.hostname or ''
    own = re.fullmatch(r'(.*\.)?(facebook|instagram|fb)\.(com|me)', host)
    words = {'posts', 'permalink.php', 'photo.php', 'photo', 'story.php', 'p', 'reel', 'tv', 'videos', 'groups', 'watch'}
    path = '/'.join(s if s in words else '…' for s in url.path.strip('/').split('/') if s)
    return f"address {'of ' + host if own else 'elsewhere'}{f'/{path}' if own else ''}{'?…' if url.query else ''}"

def labelled(node, seen):
    if isinstance(node, dict):
        label = node.get('label')
        for key in ('value', 'href', 'timestamp_value'):
            if isinstance(label, str) and key in node:
                seen[(plain(label), key, shape(node[key]))] += 1
        for value in node.values():
            labelled(value, seen)
    elif isinstance(node, list):
        for value in node:
            labelled(value, seen)

def blanked(titles):
    split = [re.findall(r"\w+|['’]s?\b|[^\w\s]", t) for t in titles]
    often = collections.Counter(w for words in split for w in set(words))
    out = collections.Counter()
    for words in split:
        kept = [w if not re.match(r'\w', w) or w in KEPT or (w.islower() and w.isalpha() and often[w] >= 5)
                else '…' for w in words]
        out[re.sub(r'…( …)+', '…', ' '.join(kept))] += 1
    return out

HTML_POSTS = re.compile(r'/posts/your_posts[^/]*\.html$')

class Links(html.parser.HTMLParser):
    """The web links of a page with their text, and the classes around them."""
    VOID = {'br', 'img', 'meta', 'link', 'input', 'hr', 'source', 'wbr', 'col'}

    def __init__(self):
        super().__init__()
        self.open, self.links, self.link = [], [], None

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag not in self.VOID:
            self.open.append(tag + ''.join('.' + c for c in (attrs.get('class') or '').split()
                                           if re.fullmatch(r'_[\w-]{1,8}', c)))
        if tag == 'a' and (attrs.get('href') or '').startswith('http'):
            self.link = [attrs['href'], '', ' > '.join(self.open[-3:])]

    def handle_endtag(self, tag):
        if tag == 'a' and self.link:
            self.links.append(self.link)
            self.link = None
        for n in range(len(self.open) - 1, -1, -1):
            if self.open[n].split('.')[0] == tag:
                del self.open[n:]
                break

    def handle_data(self, data):
        if self.link:
            self.link[1] += data

def is_time(text):
    return len(text) < 60 and re.search(r'\b\d{4}\b', text) and re.search(r'\d{1,2}[:.]\d{2}', text)

def clock(text):
    """Minute and second, which are the same in nearly every time zone."""
    found = re.search(r'\d{1,2}[:.](\d{2})(?:[:.](\d{2}))?', text)
    return found and (int(found[1]), int(found[2]) if found[2] else None)

def compare(times, stamps):
    print(f'\n-- {len(times)} linked times in HTML, {len(stamps)} posts in JSON')
    def same(time, stamp):
        minute, second = time
        return minute == stamp // 60 % 60 and second in (None, stamp % 60)
    for name, order in (('as they come', stamps), ('newest first', sorted(stamps, reverse=True)),
                        ('oldest first', sorted(stamps))):
        n = sum(same(t, s) for t, s in zip(times, order))
        print(f'{n:6}  match one to one, {name}')
    print(f'{sum(any(same(t, s) for s in stamps) for t in times):6}  have a post of the same minute and second')

if len(sys.argv) < 2:
    sys.exit(__doc__)
titles, stamps, times = [], [], []
for path in sys.argv[1:]:
    with zipfile.ZipFile(path) as z:
        for name in sorted(z.namelist()):
            slashed = '/' + name
            if POSTS.search(slashed):
                items = json.loads(z.read(name))
                stamps += [i['timestamp'] for i in items if isinstance(i, dict) and isinstance(i.get('timestamp'), int)]
                titles += [plain(i['title']) for i in items
                           if isinstance(i, dict) and isinstance(i.get('title'), str)]
            elif HTML_POSTS.search(slashed):
                page = Links()
                page.feed(z.read(name).decode('utf-8', 'replace'))
                seen = collections.Counter()
                for href, text, place in page.links:
                    text = ' '.join(text.split())
                    if is_time(text):
                        times.append(clock(text))
                        text = re.sub(r'[^\W\d]+', lambda w: 'A' * len(w[0]), re.sub(r'\d', '9', text))
                    else:
                        text = 'other text'
                    seen[(shape(href), text, place)] += 1
                print('\n-- links in the HTML posts')
                for (kind, text, place), n in seen.most_common(25):
                    print(f'{n:6}  {kind} | {text} | {place}')
            elif LABELLED.search(slashed):
                seen = collections.Counter()
                labelled(json.loads(z.read(name)), seen)
                print(f"\n-- {name.rsplit('/', 1)[1]}")
                for (label, key, kind), n in sorted(seen.items(), key=lambda it: -it[1]):
                    # A name of a field comes again and again.
                    if n >= 3:
                        print(f'{n:6}  {label[:40]} ({key}): {kind}')
if times and stamps:
    compare(times, stamps)
if titles:
    print(f"\n-- titles of {len(titles)} Facebook posts, names blanked out")
    for sentence, n in blanked(titles).most_common(25):
        if n >= 3:
            print(f'{n:6}  {sentence}')
