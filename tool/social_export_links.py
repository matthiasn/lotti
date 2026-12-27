"""Do export ZIPs hold links to your own posts, and how does Facebook word a
post on somebody's timeline? Prints field names, the shape of web addresses,
and sentences with every name blanked out. Never a post, a name or an address.
Reads the ZIPs, writes nothing, uses no network.
Usage: python3 tool/social_export_links.py facebook-*.zip instagram-*.zip
"""
import collections, json, re, sys, zipfile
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

if len(sys.argv) < 2:
    sys.exit(__doc__)
titles = []
for path in sys.argv[1:]:
    with zipfile.ZipFile(path) as z:
        for name in sorted(z.namelist()):
            slashed = '/' + name
            if POSTS.search(slashed):
                items = json.loads(z.read(name))
                titles += [plain(i['title']) for i in items
                           if isinstance(i, dict) and isinstance(i.get('title'), str)]
            elif LABELLED.search(slashed):
                seen = collections.Counter()
                labelled(json.loads(z.read(name)), seen)
                print(f"\n-- {name.rsplit('/', 1)[1]}")
                for (label, key, kind), n in sorted(seen.items(), key=lambda it: -it[1]):
                    # A name of a field comes again and again.
                    if n >= 3:
                        print(f'{n:6}  {label[:40]} ({key}): {kind}')
if titles:
    print(f"\n-- titles of {len(titles)} Facebook posts, names blanked out")
    for sentence, n in blanked(titles).most_common(25):
        if n >= 3:
            print(f'{n:6}  {sentence}')
