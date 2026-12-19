# Spotted: daily alert check (instructions for Claude)

Alerts are based on **the photo**, not on Maria's description. The description (`hint`) is only a tie-breaker.

## Files
- `data/watchlist.json`: `{"updated", "watches": [ {id, photo, label, visual, queries, hint?, max_price, currency, country, added} ]}`
  - `photo`: path of the saved photo in this repo, e.g. `watches/<id>.jpg`
  - `label`: short name shown in the app, written by Claude from the photo (e.g. "Cream cable-knit cardigan, gold buttons")
  - `visual`: Claude's detailed description of the item in the photo (garment type, colour, fabric, pattern, cut, neckline,
    sleeves, buttons/hardware, logos or visible brand cues, any distinctive details). Used to judge whether a listing matches.
  - `queries`: 3 to 5 search phrasings derived from the photo (with a likely brand if one is recognisable), from specific to broad
- `data/seen.json`: `{"keys": {watch_id: [listing URLs already reported]}}`
- `data/alerts.json`: `{"updated", "alerts": [ {id, watch_id, title, link, source, price?, match, found_at} ]}`

## Adding a watch
Maria pastes "Add this to my Spotted alert list … {json}" with the photo attached (uploads land in
`/mnt/project-files/uploads/hearth/`), or the JSON has `"photo": "link"` with an `image_url`.
1. Look at the photo. If several garments are visible and her `hint` doesn't say which, ask her which one.
2. Save it as `watches/<id>.jpg` (convert to JPEG, max 1200 px). Note: the repo is public, so the photo is too.
3. Write `label`, `visual`, `queries` from what you see. Add the entry (replace any with the same id), set `added` and `updated`.
4. Run the check below for that watch right away, commit and push.

## Daily check
For each watch:
1. Run Google Lens on the photo: `python3 tools/lens.py <id> <country>` (the photo must already be pushed to main).
   The SerpApi key lives in `/mnt/project-files/spotted-private/serpapi_key`, never in this public repo.
   Free plan = 250 searches/month: one Lens call per watch per day. If there are more than 8 watches, rotate so each
   watch gets Lens every few days. Matches with a price or on Vinted/eBay/Depop/shops are strong candidates (photo matches).
2. Always also run WebSearch (standard) for each of the watch's `queries`: once with `allowed_domains` set to that country's
   Vinted, eBay and `depop.com` (uk: vinted.co.uk / ebay.co.uk; es: vinted.es / ebay.es; etc.), and once unrestricted to catch shop restocks.
3. Keep only individual item pages (eBay `/itm/`, Vinted `/items/`, Depop `/products/`, a shop's product page).
   Judge each candidate against `visual`, not just the query words: the title/snippet must agree with the photo on garment type
   and colour, and must not contradict distinctive details (pattern, hardware, length, brand). Record the reason in `match`
   as a few words, e.g. "Lens photo match" or "same cable knit + gold buttons, Zara". Drop weak or generic matches; it is
   better to send nothing than a wrong alert. Respect `max_price` when a price is visible. Never invent prices.
4. Any kept URL not in `seen.json` for that watch is a new alert (max 8 per watch per run). Alert id = `<watch_id>-<first 10 hex of sha1(url)>`.
   Add new alerts to the top of `alerts.json`, add URLs to `seen.json`, keep the newest 300 alerts, set `updated` to now
   even when nothing is new.
5. Validate the JSON files parse, commit "Daily alert check", push to main.
6. Report: watches checked, new alerts, one line per watch with something new.
