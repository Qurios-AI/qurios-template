# Example: Create a Mind from Documents

This example shows how to create a digital mind from uploaded documents (PDFs, text files, etc.).

## Prerequisites

- All three Qurios services running (see main [README](../../README.md))
- Valid Supabase, Mem0, and Gemini API keys configured

## Steps

### 1. Create a Mind via the Web App

1. Open `http://localhost:8080` in your browser
2. Sign up / log in via the Privy auth flow
3. Click **"Create Mind"**
4. Choose **"Documents"** as the source type
5. Upload one or more files (PDF, TXT, DOCX supported)

### 2. What Happens Behind the Scenes

```
Web App                    Memory Pipeline              Mem0
  │                             │                        │
  │  POST /api/v1/minds         │                        │
  │  (with files)               │                        │
  │ ──────────────────────────> │                        │
  │                             │                        │
  │                    Extract text from docs             │
  │                    Chunk into segments                │
  │                    Analyze with Gemini               │
  │                             │                        │
  │                             │   mem0.add(memories)   │
  │                             │ ─────────────────────> │
  │                             │                        │
  │                    Generate personality profile       │
  │                             │                        │
  │  <── Mind created ──────── │                        │
```

### 3. Create a Mind via API (Alternative)

```bash
# Create a new mind
curl -X POST http://localhost:3001/api/v1/minds \
  -H "Authorization: Bearer YOUR_SUPABASE_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "My Research Mind",
    "description": "A mind built from my research papers"
  }'

# Upload a document to the mind
curl -X POST http://localhost:3001/api/v1/minds/{mind_id}/sources/document \
  -H "Authorization: Bearer YOUR_SUPABASE_JWT" \
  -F "file=@/path/to/document.pdf"
```

### 4. Query the Mind

```bash
# Query via the Query Engine
curl -X POST http://localhost:8000/api/v1/query \
  -H "Content-Type: application/json" \
  -d '{
    "query": "What are the key findings in the research?",
    "memory_id": "SOURCE_MEM0_USER_ID",
    "session_id": "any-uuid-for-session-tracking"
  }'
```

## Sample Documents

Place sample documents in this directory to test with:

- `sample-research-paper.txt` — A short text document for testing
- Any PDF, DOCX, or TXT file will work

## Tips

- Larger documents produce richer memories and better responses
- The pipeline automatically chunks documents into optimal segments
- Each document creates a separate source within the mind
- Memories include metadata like category, importance score, and key topics
