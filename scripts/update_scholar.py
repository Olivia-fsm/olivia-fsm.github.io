#!/usr/bin/env python3
"""
Fetch citation counts from a public Google Scholar profile and save them as JSON.

Used by .github/workflows/scholar.yml (once a day), and can be run by hand from the
repository root to refresh the snapshot that ships with the site:

    python3 scripts/update_scholar.py

Only the Python standard library is needed. If Google Scholar does not answer with a
normal profile page (it sometimes refuses automated requests), nothing is written and
the exit code is 2, so the previous numbers stay in place.
"""

import argparse
import datetime
import html
import json
import os
import re
import sys
import urllib.error
import urllib.request

DEFAULT_USER = 'YFJJxpQAAAAJ'
PROFILE = 'https://scholar.google.com/citations?user={user}&hl=en&cstart=0&pagesize=100'
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_OUT = os.path.join(ROOT, 'assets', 'data', 'scholar.json')


def fetch(url):
    request = urllib.request.Request(url, headers={
        'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36',
        'Accept-Language': 'en-US,en;q=0.9',
    })
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode('utf-8', 'replace')


def plain(fragment):
    """Text of an HTML fragment."""
    return html.unescape(re.sub(r'<[^>]+>', '', fragment)).strip()


def parse(page):
    # The table in the profile sidebar: citations, h-index and i10-index, each as "all" and "recent".
    stats = [int(n) for n in re.findall(r'<td class="gsc_rsb_std">(\d+)</td>', page)]
    if len(stats) < 6:
        raise ValueError('the citation table is missing (blocked request or changed page layout)')

    papers = []
    for row in re.findall(r'<tr class="gsc_a_tr">(.*?)</tr>', page, re.S):
        title = re.search(r'class="gsc_a_at"[^>]*>(.*?)</a>', row, re.S)
        if not title:
            continue
        cited = re.search(r'<a href="([^"]*)"[^>]*class="gsc_a_ac[^"]*"[^>]*>(.*?)</a>', row, re.S)
        year = re.search(r'class="gsc_a_h gsc_a_hc gs_ibl">(\d{4})<', row)
        count = re.sub(r'\D', '', plain(cited.group(2))) if cited else ''
        link = html.unescape(cited.group(1)) if cited else ''
        papers.append({
            'title': plain(title.group(1)),
            'citations': int(count) if count else 0,
            'year': int(year.group(1)) if year else None,
            'cites_url': link if link.startswith('https://scholar.google.com/') else '',
        })

    if not papers:
        raise ValueError('no publications found on the profile page')

    papers.sort(key=lambda paper: (-paper['citations'], paper['title']))
    return {'citations': stats[0], 'h_index': stats[2], 'i10_index': stats[4], 'papers': papers}


def main():
    parser = argparse.ArgumentParser(description=__doc__.strip().split('\n')[0])
    parser.add_argument('--user', default=DEFAULT_USER, help='Google Scholar user id (the "user=" part of the profile link)')
    parser.add_argument('--out', default=DEFAULT_OUT, help='where to write the JSON file')
    args = parser.parse_args()

    try:
        data = parse(fetch(PROFILE.format(user=args.user)))
    except (urllib.error.URLError, ValueError, OSError) as error:
        print('Google Scholar numbers not updated: %s' % error, file=sys.stderr)
        return 2

    result = {
        'source': 'https://scholar.google.com/citations?user=%s' % args.user,
        'updated': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%d'),
    }
    result.update(data)

    out_dir = os.path.dirname(os.path.abspath(args.out))
    os.makedirs(out_dir, exist_ok=True)
    with open(args.out, 'w', encoding='utf-8') as handle:
        json.dump(result, handle, ensure_ascii=False, indent=2)
        handle.write('\n')

    print('%d citations, h-index %d, i10-index %d, %d publications -> %s'
          % (result['citations'], result['h_index'], result['i10_index'], len(result['papers']), args.out))
    return 0


if __name__ == '__main__':
    sys.exit(main())
