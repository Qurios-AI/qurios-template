# Example: Create a Mind from Twitter

This example shows how to create a digital mind from a Twitter/X account.

## Prerequisites

- All three Qurios services running (see main [README](../../README.md))
- Valid Supabase, Mem0, and Gemini API keys configured
- **Apify account** with API token (for Twitter scraping)

## Setup Apify

1. Sign up at [apify.com](https://apify.com)
2. Get your API token from Settings > Integrations
3. Add to your `.env`:
   ```env
   APIFY_API_TOKEN=your-apify-token
   APIFY_TWITTER_SCRAPER_ACTOR_ID=apify/twitter-scraper
   ```

## Steps

### 1. Create a Mind via the Web App

1. Open `http://localhost:8080`
2. Sign up / log in
3. Click **"Create Mind"**
4. Choose **"Twitter"** as the source type
5. Enter a Twitter handle (e.g., `elonmusk`, `VitalikButerin`)
6. The pipeline will scrape recent tweets and build a mind

### 2. What Happens Behind the Scenes

```
Web App                    Memory Pipeline              Apify          Mem0
  │                             │                        │              │
  │  POST /api/v1/minds         │                        │              │
  │  (twitter source)           │                        │              │
  │ ──────────────────────────> │                        │              │
  │                             │                        │              │
  │                             │  Scrape tweets         │              │
  │                             │ ─────────────────────> │              │
  │                             │  <── Tweet data ────── │              │
  │                             │                        │              │
  │                    Chunk tweets by topic/time         │              │
  │                    Analyze with Gemini               │              │
  │                             │                        │              │
  │                             │         mem0.add(memories)            │
  │                             │ ────────────────────────────────────> │
  │                             │                        │              │
  │                    Generate personality profile       │              │
  │                             │                        │              │
  │  <── Mind created ──────── │                        │              │
```

### 3. Create via API

```bash
# Create a mind with a Twitter source
curl -X POST http://localhost:3001/api/v1/minds \
  -H "Authorization: Bearer YOUR_SUPABASE_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Vitalik Mind",
    "description": "Digital mind of Vitalik Buterin based on tweets",
    "sources": [{
      "kind": "twitter",
      "provider_key": "VitalikButerin"
    }]
  }'
```

### 4. Query the Mind

```bash
curl -X POST http://localhost:8000/api/v1/query \
  -H "Content-Type: application/json" \
  -d '{
    "query": "What are your thoughts on Ethereum scaling?",
    "memory_id": "SOURCE_MEM0_USER_ID",
    "session_id": "any-uuid-for-session-tracking"
  }'
```

## Configuration Options

| Variable | Description | Default |
|----------|-------------|---------|
| `APIFY_API_TOKEN` | Apify API token for scraping | Required |
| `APIFY_TWITTER_SCRAPER_ACTOR_ID` | Apify actor for Twitter | `apify/twitter-scraper` |
| `TWITTER_MAX_TWEETS` | Max tweets to scrape per source | `200` |

## Tips

- Accounts with more tweets produce richer minds
- The scraper respects Twitter's rate limits via Apify
- Tweets are chunked by topic and time proximity for better memory quality
- Retweets and replies are included for fuller context
- You can add multiple Twitter sources to a single mind for a blended personality
