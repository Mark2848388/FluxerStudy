export interface Env {
  GROQ_API_KEY: string;
  GEMINI_API_KEY: string;
  ALLOWED_ORIGINS?: string;
}

type ChatMessage = { role: "system" | "user" | "assistant"; content: string };
const GROQ_URL = "https://api.groq.com/openai/v1/chat/completions";
const GROQ_MODEL = "openai/gpt-oss-120b";
const GEMINI_MODEL = "gemini-3.8-flash";
const MAX_BODY_BYTES = 48_000;
const MAX_MESSAGES = 30;
const MAX_OUTPUT_TOKENS = 1800;

function corsHeaders(request: Request, env: Env): Record<string, string> {
  const origin = request.headers.get("Origin");
  const allowed = (env.ALLOWED_ORIGINS || "http://localhost:5173,http://127.0.0.1:5173")
    .split(",").map((v) => v.trim()).filter(Boolean);
  const allowOrigin = origin && (allowed.includes("*") || allowed.includes(origin)) ? (allowed.includes("*") ? "*" : origin) : "";
  return {
    "Access-Control-Allow-Origin": allowOrigin,
    "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Authorization",
    "Access-Control-Max-Age": "86400",
    "Vary": "Origin",
  };
}

function json(data: unknown, status: number, cors: Record<string, string>, extra: Record<string, string> = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8", ...cors, ...extra },
  });
}

function normalizeMessages(value: unknown): ChatMessage[] | null {
  if (!Array.isArray(value) || value.length < 1 || value.length > MAX_MESSAGES) return null;
  const messages: ChatMessage[] = [];
  for (const item of value) {
    if (!item || typeof item !== "object") return null;
    const role = (item as Record<string, unknown>).role;
    const content = (item as Record<string, unknown>).content;
    if (!["system", "user", "assistant"].includes(String(role)) || typeof content !== "string") return null;
    if (content.length > 12_000) return null;
    messages.push({ role: role as ChatMessage["role"], content });
  }
  return messages;
}

function openAiResponse(text: string, model: string, provider: string) {
  return {
    id: crypto.randomUUID(),
    object: "chat.completion",
    created: Math.floor(Date.now() / 1000),
    model,
    choices: [{ index: 0, message: { role: "assistant", content: text }, finish_reason: "stop" }],
    provider,
  };
}

async function askGroq(messages: ChatMessage[], env: Env): Promise<Response> {
  return fetch(GROQ_URL, {
    method: "POST",
    headers: { Authorization: `Bearer ${env.GROQ_API_KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      model: GROQ_MODEL,
      messages,
      temperature: 0.55,
      max_tokens: MAX_OUTPUT_TOKENS,
      stream: false,
    }),
    signal: AbortSignal.timeout(35_000),
  });
}

async function askGemini(messages: ChatMessage[], env: Env): Promise<string> {
  const system = messages.filter((m) => m.role === "system").map((m) => m.content).join("\n\n");
  const contents = messages.filter((m) => m.role !== "system").map((m) => ({
    role: m.role === "assistant" ? "model" : "user",
    parts: [{ text: m.content }],
  }));
  const response = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent`,
    {
      method: "POST",
      headers: { "x-goog-api-key": env.GEMINI_API_KEY, "Content-Type": "application/json" },
      body: JSON.stringify({
        contents,
        ...(system ? { systemInstruction: { parts: [{ text: system }] } } : {}),
        generationConfig: { temperature: 0.55, maxOutputTokens: MAX_OUTPUT_TOKENS },
      }),
      signal: AbortSignal.timeout(35_000),
    },
  );
  if (!response.ok) {
    const details = await response.text();
    throw new Error(`Gemini HTTP ${response.status}: ${details.slice(0, 500)}`);
  }
  const data = await response.json() as {
    candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
  };
  const answer = data.candidates?.[0]?.content?.parts?.map((p) => p.text || "").join("").trim();
  if (!answer) throw new Error("Gemini вернул пустой ответ.");
  return answer;
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const cors = corsHeaders(request, env);
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/health") {
      return json({ ok: true, service: "lernova-ai", providers: {
        groq: Boolean(env.GROQ_API_KEY), gemini: Boolean(env.GEMINI_API_KEY),
      } }, 200, cors);
    }
    if (request.method !== "POST" || !["/v1/chat/completions", "/chat/completions"].includes(url.pathname)) {
      return json({ error: { message: "Маршрут не найден." } }, 404, cors);
    }
    const origin = request.headers.get("Origin");
    const allowed = (env.ALLOWED_ORIGINS || "http://localhost:5173,http://127.0.0.1:5173").split(",").map((v) => v.trim());
    if (origin && !allowed.includes("*") && !allowed.includes(origin)) {
      return json({ error: { message: "Этот источник не разрешён." } }, 403, cors);
    }
    const length = Number(request.headers.get("Content-Length") || 0);
    if (length > MAX_BODY_BYTES) return json({ error: { message: "Запрос слишком большой." } }, 413, cors);
    let payload: Record<string, unknown>;
    try {
      const raw = await request.text();
      if (new TextEncoder().encode(raw).length > MAX_BODY_BYTES) return json({ error: { message: "Запрос слишком большой." } }, 413, cors);
      payload = JSON.parse(raw);
    } catch {
      return json({ error: { message: "Некорректный JSON." } }, 400, cors);
    }
    const messages = normalizeMessages(payload.messages);
    if (!messages) return json({ error: { message: "Передай от 1 до 30 текстовых сообщений корректного формата." } }, 400, cors);
    if (!env.GROQ_API_KEY && !env.GEMINI_API_KEY) {
      return json({ error: { message: "AI-провайдеры ещё не настроены." } }, 503, cors);
    }

    // Primary: Groq Free. Only retry on temporary/rate-limit failures.
    if (env.GROQ_API_KEY) {
      try {
        const response = await askGroq(messages, env);
        if (response.ok) {
          const data = await response.json() as { choices?: Array<{ message?: { content?: string } }> };
          const answer = data.choices?.[0]?.message?.content;
          if (typeof answer === "string" && answer.trim()) {
            return json(openAiResponse(answer, GROQ_MODEL, "groq"), 200, cors, { "X-Lernova-Provider": "groq" });
          }
          // A malformed successful response is treated as temporary and may fail over.
        } else if ([400, 413, 422].includes(response.status)) {
          const detail = (await response.text()).slice(0, 400);
          return json({ error: { message: `Groq отклонил формат запроса (HTTP ${response.status}). ${detail}` } }, 400, cors);
        }
        // All other provider-side failures (including quota/auth/model errors) try Gemini. No paid provider is ever added.
      } catch {
        // Network timeout or temporary provider failure: try the free Gemini route.
      }
    }

    if (env.GEMINI_API_KEY) {
      try {
        const answer = await askGemini(messages, env);
        return json(openAiResponse(answer, GEMINI_MODEL, "gemini"), 200, cors, { "X-Lernova-Provider": "gemini" });
      } catch (error) {
        return json({ error: { message: "Groq и Gemini сейчас недоступны либо достигнуты бесплатные лимиты. Платный маршрут не используется.", detail: String(error).slice(0, 500) } }, 503, cors);
      }
    }
    return json({ error: { message: "Бесплатный лимит Groq исчерпан, а резервный Gemini не настроен. Платный маршрут отключён." } }, 503, cors);
  },
};
