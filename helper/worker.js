// Spotted photo-search helper (Cloudflare Worker, free plan).
// Takes a photo from the app, runs Google Lens via SerpApi, returns where it's sold.
// Secrets (set in Cloudflare, never in this repo): SERPAPI_KEY, APP_PASSCODE.
const ORIGIN = "https://ireneluna22.github.io";

export default {
  async fetch(req, env) {
    const cors = {
      "Access-Control-Allow-Origin": ORIGIN,
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Access-Control-Allow-Headers": "content-type, x-passcode",
      "Vary": "Origin",
    };
    const json = (body, status = 200) =>
      new Response(JSON.stringify(body), { status, headers: { ...cors, "content-type": "application/json" } });

    if (req.method === "OPTIONS") return new Response(null, { headers: cors });
    if (req.method !== "POST") return json({ error: "Send a photo with POST" }, 405);
    if (!env.APP_PASSCODE || req.headers.get("x-passcode") !== env.APP_PASSCODE) return json({ error: "Wrong passcode" }, 401);

    let form;
    try { form = await req.formData(); } catch { return json({ error: "Expected a photo upload" }, 400); }
    const image = form.get("image");
    if (!image || typeof image === "string") return json({ error: "No photo" }, 400);
    if (image.size > 500_000) return json({ error: "Photo too big (max 500 KB)" }, 413);
    const country = String(form.get("country") || "gb").slice(0, 2);

    // 1) upload the photo to SerpApi (free), 2) Google Lens search on it (1 search credit)
    const up = new FormData();
    up.append("image", image, "photo.jpg");
    up.append("api_key", env.SERPAPI_KEY);
    const upRes = await fetch("https://serpapi.com/image", { method: "POST", body: up });
    const upJson = await upRes.json().catch(() => ({}));
    if (!upJson.image_id) return json({ error: upJson.error || "Photo upload to search failed" }, 502);

    const q = new URLSearchParams({ engine: "google_lens", image_id: upJson.image_id, country, api_key: env.SERPAPI_KEY });
    const sRes = await fetch("https://serpapi.com/search.json?" + q);
    const d = await sRes.json().catch(() => ({}));
    if (d.error && !d.visual_matches) return json({ error: d.error }, 502);

    const matches = (d.visual_matches || []).slice(0, 40).map(m => ({
      title: m.title, link: m.link, source: m.source,
      price: m.price?.value || null, in_stock: m.in_stock ?? null, thumbnail: m.thumbnail,
    }));
    return json({ matches });
  },
};
