# Qurios — Open-Source AI Digital Minds Platform

Qurios is an open-source platform for creating **AI digital minds** — persistent, queryable AI personalities built from real-world content sources like Twitter, Substack, Telegram, YouTube, and documents. Powered by [Mem0](https://mem0.ai) vector memory and Google Gemini.

> **Note:** Qurios was originally a commercial product. This open-source release provides the full codebase for self-hosting, learning, and building upon.

---

## Architecture

```
┌─────────────────────────────────────────────────┐
│                  Web App (React)                │
│             qurios-collab-interface              │
│                  Port 8080                       │
└──────────────┬───────────────┬──────────────────┘
               │               │
               ▼               ▼
┌──────────────────┐  ┌──────────────────────────┐
│   Query Engine   │  │    Memory Pipeline       │
│ qurios-all-tooluse│  │ qurios-memory-generation  │
│   (Python/FastAPI)│  │   -pipeline (NestJS)     │
│    Port 8000     │  │      Port 3001           │
└────────┬─────────┘  └────────┬─────────────────┘
         │                     │
         ▼                     ▼
┌──────────────────────────────────────────────────┐
│          Shared Infrastructure                   │
│  Supabase (DB + Auth + Storage)  |  Mem0  |  Gemini│
└──────────────────────────────────────────────────┘
```

**Three services, one platform:**

| Service | Repo | Tech | Purpose |
|---------|------|------|---------|
| **Query Engine** | [qurios-all-tooluse](https://github.com/Qurios-AI/qurios-all-tooluse) | Python, FastAPI | Retrieves memories from Mem0, generates AI responses via Gemini, streams via SSE |
| **Memory Pipeline** | [qurios-memory-generation-pipeline](https://github.com/Qurios-AI/qurios-memory-generation-pipeline) | TypeScript, NestJS | Ingests content from sources (Twitter, Substack, Telegram, YouTube, docs), analyzes with Gemini, stores memories in Mem0 |
| **Web App** | [qurios-collab-interface](https://github.com/Qurios-AI/qurios-collab-interface) | TypeScript, React/Vite | Frontend for creating minds, querying them, and collaborative research rooms |

**Documentation:** [qurios-documentation](https://github.com/Qurios-AI/qurios-documentation) — Full technical docs, architecture diagrams, and API reference.

---

## Quick Start

### Prerequisites

- **Node.js** >= 18 and npm
- **Python** >= 3.10 and pip
- **Git**

### External Accounts (free tiers available)

| Service | What For | Sign Up |
|---------|----------|---------|
| **Supabase** | PostgreSQL database, auth, file storage | [supabase.com](https://supabase.com) |
| **Mem0** | Vector memory storage for minds | [mem0.ai](https://mem0.ai) |
| **Google AI Studio** | Gemini API key for AI generation | [aistudio.google.com](https://aistudio.google.com) |
| **Apify** (optional) | Web scraping for Twitter/Substack/YouTube | [apify.com](https://apify.com) |

### Setup

```bash
# 1. Clone this template (includes setup scripts)
git clone https://github.com/Qurios-AI/qurios-template.git
cd qurios-template

# 2. Run the setup script (clones all repos, installs dependencies)
./scripts/setup.sh

# 3. Copy and configure environment variables
cp .env.example .env
# Edit .env with your Supabase, Mem0, and Gemini credentials

# 4. Start all services
./scripts/start.sh
```

The web app will be available at `http://localhost:8080`.

### Docker (Alternative)

```bash
cp .env.example .env
# Edit .env with your credentials
docker-compose up --build
```

---

## How It Works

### Creating a Digital Mind

1. User adds a **source** (Twitter handle, Substack URL, Telegram channel, YouTube channel, or documents)
2. The **Memory Pipeline** ingests the content via Apify scrapers or direct upload
3. Content is analyzed by **Gemini** to extract memories with metadata (category, importance, topics)
4. Memories are stored in **Mem0** under a unique namespace per source
5. A **personality profile** is generated from the aggregated memories

### Querying a Mind

1. User asks a question through the **Web App**
2. The **Query Engine** retrieves relevant memories from Mem0
3. Memories are enriched with the mind's personality profile
4. **Gemini** generates a contextual response using the memories as context
5. Response is streamed back to the user via SSE, with citation links

---

## Project Structure

```
qurios-template/               # This repo — setup, config, examples
├── .env.example               # Unified environment config
├── docker-compose.yml         # Run all services with Docker
├── scripts/
│   ├── setup.sh               # Clone repos + install dependencies
│   └── start.sh               # Start/stop all services
├── examples/
│   ├── document-mind/         # Example: create a mind from documents
│   └── twitter-mind/          # Example: create a mind from Twitter
├── CONTRIBUTING.md
└── LICENSE (MIT)

qurios-all-tooluse/            # Query Engine (Python/FastAPI)
qurios-memory-generation-pipeline/  # Memory Pipeline (NestJS)
qurios-collab-interface/       # Web App (React/Vite)
qurios-documentation/          # Technical documentation
```

---

## Key Concepts

- **Mind** — An AI personality built from one or more content sources. Each mind has memories, a personality profile, and can answer questions.
- **Source** — A content origin (Twitter account, Substack newsletter, Telegram channel, YouTube channel, or uploaded documents).
- **Hypermind** — A composite mind that combines multiple minds with configurable weights for blended responses.
- **Memory** — A structured piece of knowledge extracted from source content, stored in Mem0 with metadata (category, importance, timestamps, links).
- **Collab Room** — A shared workspace where multiple users can query minds together in real-time.

---

## Configuration

All services read from a single `.env` file. See [`.env.example`](.env.example) for the full list of variables, organized by service.

**Minimum required:**
```env
# Supabase
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key

# Mem0
MEM0_API_KEY=your-mem0-key

# Google Gemini
GEMINI_API_KEY=your-gemini-key
```

---

## Database Setup

Qurios uses Supabase PostgreSQL with 11 core tables. After creating a Supabase project:

1. Run the schema migrations from `qurios-memory-generation-pipeline/prisma/schema.prisma`
2. Enable Row Level Security (RLS) policies as documented in `qurios-documentation`
3. Create storage buckets: `personalities-profile`, `telegram-entities-logo`, `qurios-design-assets`

See the [Builder Installation Guide](BUILDER_INSTALLATION_GUIDE.md) for detailed database setup.

---

## Optional Features

- **X402 Payments** — Blockchain micropayments on Base network (USDC) via Privy embedded wallets. Enable by setting `X402_ENABLED=true` and configuring Privy credentials.
- **Structured API** — Partner API with custom response schemas for programmatic access.
- **Collab Rooms** — Real-time collaborative research rooms with shared mind access.

---

## Related Documents

| Document | Description |
|----------|-------------|
| [REPOSITORY_OVERVIEW.md](REPOSITORY_OVERVIEW.md) | Detailed architecture and data flow |
| [BUILDER_INSTALLATION_GUIDE.md](BUILDER_INSTALLATION_GUIDE.md) | Step-by-step setup instructions |
| [OPEN_SOURCE_STRUCTURE.md](OPEN_SOURCE_STRUCTURE.md) | Repository organization and relationships |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |

---

## License

MIT License — see [LICENSE](LICENSE) for details.

---

Built by [Qurios AI](https://github.com/Qurios-AI)
