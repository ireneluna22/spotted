# Photo search helper

Cloudflare Worker `spotted-search` (free plan) at https://spotted-search.spotted-c676ec.workers.dev/.
The app POSTs a photo (+ `x-passcode` header); the worker runs Google Lens via SerpApi and returns matches.
Secrets `SERPAPI_KEY` and `APP_PASSCODE` are stored in Cloudflare only. Only requests from ireneluna22.github.io are allowed by the browser.
