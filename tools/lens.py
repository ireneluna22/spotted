#!/usr/bin/env python3
"""Google Lens (via SerpApi) for one Spotted watch photo.
Usage: python3 tools/lens.py <watch_id> [country]   -> prints JSON list of product/listing matches.
Key is read from $SERPAPI_KEY or /mnt/project-files/spotted-private/serpapi_key (never commit it)."""
import json, os, sys, urllib.parse, urllib.request

wid = sys.argv[1]
country = {"uk": "gb"}.get((sys.argv[2] if len(sys.argv) > 2 else "uk"), sys.argv[2] if len(sys.argv) > 2 else "gb")
key = os.environ.get("SERPAPI_KEY") or open("/mnt/project-files/spotted-private/serpapi_key").read().strip()
img = f"https://raw.githubusercontent.com/ireneluna22/spotted/main/watches/{wid}.jpg"
q = urllib.parse.urlencode({"engine": "google_lens", "url": img, "country": country, "api_key": key})
with urllib.request.urlopen(f"https://serpapi.com/search.json?{q}", timeout=90) as r:
    d = json.load(r)
if d.get("error"):
    sys.exit(f"SerpApi error: {d['error']}")
out = []
for m in d.get("visual_matches", []):
    price = m.get("price") or {}
    out.append({"title": m.get("title"), "link": m.get("link"), "source": m.get("source"),
                "price": price.get("value"), "in_stock": m.get("in_stock"), "thumbnail": m.get("thumbnail")})
print(json.dumps(out, indent=1))
