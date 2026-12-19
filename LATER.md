# Spotted: what's left for later, and what it costs

Checked 19 Dec 2026. Prices are list prices and can change.

## What works today, for free

| Part | How | Cost |
|---|---|---|
| Phone app you add to your home screen | Static web page (like Pharma in 5) | Free |
| Hosting | GitHub Pages on a **public** repo (private repos need GitHub Pro for Pages) | Free |
| Albums, photos, notes | Stored on your phone only (back up from Settings) | Free |
| "Where is it from?" | Google Lens and search buttons (Google Shopping, Vinted, eBay, Depop, Pinterest) | Free |
| Daily alerts on eBay, Vinted, Depop and shops | Claude scheduled task searches each morning and updates the alert list | Part of your Claude plan |

Note: on a public repo, your alert searches and the listings found are visible to anyone who looks at the repo. Your photos are not, they stay on your phone.

## Later, and what each would cost

| Feature | What it needs | Cost |
|---|---|---|
| **Accounts and profiles** | A database with sign-in: Supabase | Free plan: 50,000 users/month, 500 MB database, 1 GB photo storage (pauses after a week without use). Pro: $25/month |
| **Comments from other people** ("this is Zara AW24") | Same Supabase database | Included in the above |
| **Albums synced across phones and shareable** | Same Supabase storage | Included (1 GB free is roughly 5,000 photos at the app's size) |
| **Automatic "where is it from" results inside the app** (Google Lens results without leaving the app) | SerpApi Google Lens | Free: 250 searches/month. Starter $25/month for 1,000. Developer $75/month for 5,000 |
| **Faster or more precise Vinted alerts** (Vinted has no official API) | SearchApi.io Vinted search | 100 free searches to try, then $40/month for 10,000 |
| **eBay alerts through eBay's own API** (exact prices, sizes, photo search) | eBay developer account, Browse API | Free |
| **Running the app's server and alert job** | Vercel (hosting + daily job) | Hobby: free for personal use. Pro: $20/month |
| **Email alerts** | Resend | Free tier covers personal use |

**Cheapest full version for you alone:** about $0/month (Supabase free + SerpApi free + eBay free + Vercel Hobby), as long as you stay under 250 photo searches a month.
**If you open it to other people:** budget around $25 to $100/month, mostly the photo search (SerpApi) and Supabase Pro.

Sources: [SerpApi pricing](https://serpapi.com/pricing), [SearchApi pricing](https://searchapi.io/pricing), [Supabase pricing](https://supabase.com/pricing), [eBay Browse API](https://developer.ebay.com/api-docs/buy/browse/static/overview.html).

A draft of the full version's database (profiles, albums, comments, alerts) is already written and can be picked up when you want accounts and comments.
