# LERNOVA AI Gateway

A Cloudflare Worker that exposes an OpenAI-compatible chat endpoint and uses exactly two providers:

1. Groq Free as primary: `openai/gpt-oss-120b`.
2. Gemini API Free as fallback: `gemini-3.8-flash`.

There is no OpenAI, paid Groq, paid Gemini, or arbitrary model/provider route in this code. The client cannot choose a model. Failover is attempted for timeouts and provider-side failures (including quota, auth, model, 429 and 5xx errors). Invalid client payloads are returned directly. If both free routes fail, the Worker returns HTTP 503; it never upgrades, purchases credits, or switches to a paid endpoint.

## Configure free-only provider projects

- Groq: create an API key while staying on the Free plan. Do not upgrade to Developer or add a payment method.
- Gemini: create the key in Google AI Studio for a project with no Cloud Billing account attached. Free-tier eligibility and quotas are determined by Google; if your project is not eligible, leave Gemini unconfigured and Groq remains the only provider.
- Never put either key in frontend code, GitHub commits, or chat messages.

## Local development

Requires Node.js 20+ and Wrangler.

```bash
cp .dev.vars.example .dev.vars
# Edit .dev.vars locally with your keys
npx wrangler dev
```

Health check: `GET http://localhost:8787/health`

Chat endpoint: `POST http://localhost:8787/v1/chat/completions`

Example request:

```json
{
  "messages": [
    {"role": "system", "content": "Ты — терпеливый школьный репетитор."},
    {"role": "user", "content": "Объясни квадратные уравнения простыми словами."}
  ]
}
```

## Deploy

From this directory:

```bash
npx wrangler secret put GROQ_API_KEY
npx wrangler secret put GEMINI_API_KEY
npx wrangler deploy
```

Set `ALLOWED_ORIGINS` to the exact production Lernova URL in the Cloudflare Worker settings or in this config. Do not use `*` in production.

## Important limits and safety

- Provider free quotas can change and are shared at the provider project/organization level.
- This Worker caps each request to 30 text messages, 48 KB body size, and 1,800 output tokens.
- Configure Cloudflare rate limiting on the deployed Worker route before opening the site publicly; CORS is not authentication and does not stop scripts/curl.
- Use only API keys belonging to provider projects that have no paid billing enabled. Code-level model allowlists prevent paid-model routing, but cannot change the billing status of a provider account.
- If a provider reports a permanent auth/permission error, the Worker surfaces it rather than repeatedly retrying.
