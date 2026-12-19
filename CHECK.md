# Spotted: daily alert check (instructions for Claude)

Run this once per scheduled firing. Files live next to this one (the app folder).

1. Read `data/watchlist.json`. It looks like
   `{"updated": "...", "watches": [{"id", "query", "max_price", "currency", "country", "image_url"?, "added"}]}`.
   If there are no watches, stop: write nothing.
2. Read `data/seen.json` (create `{"keys": {}}` if missing). `keys[watch_id]` is a list of listing URLs already reported.
3. For each watch, use WebSearch (standard mode) to look for listings currently for sale on second-hand and retail sites
   for that country: e.g. query = the watch query, with `allowed_domains` set to that country's
   `vinted.<tld>`, `ebay.<tld>` and `depop.com` (uk: vinted.co.uk / ebay.co.uk, es: vinted.es / ebay.es, etc.).
   Run a second search without domain limits to catch shops that restocked (Zara, Mango, ASOS, etc.).
   Keep only results that are individual item/product pages (eBay `/itm/`, Vinted `/items/`, Depop `/products/`,
   a shop's product page), that plausibly match the item, and, if `max_price` is set and a price is visible, are at or under it.
   Do not invent prices: only fill `price` if the search result shows one.
4. Any matching URL not already in `seen.json` for that watch is a new alert. Add it to the top of `data/alerts.json`:
   `{"id": "<watch_id>-<short hash of url>", "watch_id", "title", "link", "source" (eBay / Vinted / Depop / shop name),
   "price" (text like "£18", or omit), "found_at": "<now ISO>"}`. Cap at 8 new alerts per watch per run.
   Add the URL to `seen.json`. Keep `alerts.json` to the newest 300 alerts. Set `"updated"` to now in alerts.json
   even when nothing new was found.
5. Validate both files parse as JSON after writing (python3 -c "import json;json.load(open(...))").
6. Report: how many watches checked and how many new alerts, one line per watch that got something new.

Adding a watch (when Maria pastes "Add this to my Spotted alert list: {...}"): append that object to
`data/watchlist.json` `watches` (replace any entry with the same id), add `"added": "<now ISO>"`, set `"updated"`,
then run step 3 for just that watch right away so the first results show up.
Removing a watch: delete it from `watches` (leave its alerts).
