import datetime
import json
import re
import sys

HEADING = re.compile(r'^## (\d{1,4}\.\d{1,4}\.\d{1,4}) — (\d{4}-\d{2}-\d{2})\s*$')


def parse_changelog(text):
    releases = []
    for line in text.splitlines():
        if line.startswith('## '):
            match = HEADING.match(line)
            if not match:
                raise ValueError(f'bad release heading: {line}')
            datetime.date.fromisoformat(match[2])
            releases.append({'version': match[1], 'date': match[2], 'changes': []})
        elif line.startswith('- '):
            if not releases:
                raise ValueError(f'change outside a release: {line}')
            releases[-1]['changes'].append(line[2:].strip())
    if not releases:
        raise ValueError('no releases')
    for release in releases:
        if not release['changes']:
            raise ValueError(f"release {release['version']} lists no changes")
    if len({release['version'] for release in releases}) != len(releases):
        raise ValueError('a version appears twice')
    return releases


if __name__ == '__main__':
    with open(sys.argv[1], encoding='utf-8') as source:
        print(json.dumps(parse_changelog(source.read()), ensure_ascii=False))
