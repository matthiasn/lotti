"""Print the shape of social export ZIPs: layout, counts, field names, types.

Never prints a value. Reads the ZIPs, writes nothing, uses no network.
Usage: python3 tool/social_export_shape.py facebook-*.zip instagram-*.zip
"""
import collections, json, re, sys, zipfile

MAX_JSON = 200 * 1024 * 1024
WANTED = re.compile(r'(post|album|uncategorized|photos|profile|personal_info|comment|reaction|like|stories|reels|media|signup)')
UNWANTED = re.compile(r'(messages|ads_|security|logged_info|connections|preferences|contacts|friends|search|location)')
# Folder words Meta uses. Any other folder could be an album or a person.
FOLDERS = re.compile(r'(your_facebook_activity|your_instagram_activity|your_activity_across_facebook|posts|media|album|'
                     r'photos_and_videos|videos|photos|stories|reels|profile|other|archived_posts|igtv|content|comments|'
                     r'comments_and_reactions|likes_and_reactions|likes|story_interactions|personal_information|'
                     r'profile_information|information_about_you|groups|events|pages|files|\d{6})')

def folders(parts):
    return [p if FOLDERS.fullmatch(p) else '…' for p in parts]

def general(name):
    *parts, leaf = name.split('/')
    if 'messages' in parts:
        return 'messages/…'
    stem, _, ext = leaf.rpartition('.')
    ext = ext.lower() if re.fullmatch(r'\w{1,5}', ext) else '?'
    if ext not in ('json', 'html', 'js'):
        return '/'.join(folders(parts) + [f'*.{ext}'])
    return '/'.join(folders(parts) + [re.sub(r'\d+', 'N', stem) + '.' + ext])

def walk(node, path, seen, facts):
    if isinstance(node, dict):
        for key, value in node.items():
            shown = key if re.fullmatch(r'[A-Za-z][A-Za-z_ \-()]{0,47}\d?', key) else '<other key>'
            if key == 'uri' and isinstance(value, str):
                facts['uris'].append(value)
            walk(value, f'{path}.{shown}', seen, facts)
    elif isinstance(node, list):
        seen[(path + '[]', 'list')] += 1
        stamps = [v['timestamp'] for v in node if isinstance(v, dict) and isinstance(v.get('timestamp'), int)]
        if len(stamps) > 1 and path.count('.') < 2:
            facts['stamps'].append((path, len(stamps), len(set(stamps))))
        for value in node:
            walk(value, path + '[]', seen, facts)
    else:
        kind = type(node).__name__
        if isinstance(node, str) and not node.isascii():
            try:
                node.encode('latin-1').decode('utf-8')
                kind = 'str, garbled, repairable'
            except UnicodeError:
                kind = 'str, not ASCII, left as is'
        seen[(path, kind)] += 1

zips = [zipfile.ZipFile(p) for p in sys.argv[1:]]
everything = {n for z in zips for n in z.namelist()}
for number, z in enumerate(zips, 1):
    infos = [i for i in z.infolist() if not i.is_dir()]
    print(f'\n=== archive {number} of {len(zips)}: {len(infos)} files, '
          f'{sum(i.file_size for i in infos) / 1e6:.0f} MB unpacked, '
          f'largest {max((i.file_size for i in infos), default=0) / 1e6:.0f} MB, '
          f'compression {sorted({i.compress_type for i in infos})}, '
          f'encrypted {any(i.flag_bits & 1 for i in infos)}')
    for name, n in sorted(collections.Counter(general(i.filename) for i in infos).items()):
        print(f'{n:6}  {name}')
    clips = [i.file_size / 1e6 for i in infos if re.search(r'\.(mp4|mov|m4v|webm|3gp|avi)$', i.filename.lower())]
    if clips:
        print(f'videos: {len(clips)}, {sum(clips):.0f} MB, largest {max(clips):.0f} MB, '
              + ', '.join(f'over {m} MB: {sum(c > m for c in clips)}' for m in (20, 50, 100, 500)))
    for i in infos:
        n = i.filename.lower()
        if not n.endswith('.json') or UNWANTED.search(n) or not WANTED.search(n):
            continue
        print(f'\n-- {general(i.filename)} ({i.file_size / 1e3:.0f} kB)')
        if i.file_size > MAX_JSON:
            print('   too large, skipped'); continue
        seen, facts = collections.Counter(), {'uris': [], 'stamps': []}
        try:
            walk(json.loads(z.read(i)), '$', seen, facts)
        except Exception as e:
            print('   could not be read:', type(e).__name__); continue
        for (p, kind), count in sorted(seen.items()):
            print(f'{count:7}  {p}: {kind}')
        uris = [u for u in facts['uris'] if not u.startswith('http')]
        if uris:
            tails = {u.rsplit('/', 1)[-1] for u in uris}
            print(f'   files named: {len(uris)}, different: {len(set(uris))}, different file names: {len(tails)}, '
                  f'in these ZIPs: {sum(u in everything for u in uris)}, '
                  f'types: {dict(collections.Counter(general(u).rpartition(".")[2] for u in uris))}')
        for p, total, distinct in facts['stamps']:
            print(f'   {p}: {total} with a timestamp, {distinct} different seconds')
