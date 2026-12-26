export type LernovaMessage = { role: "system" | "user" | "assistant"; content: string };
export type LernovaReply = { content: string; provider: "groq" | "gemini"; model: string };

const AI_URL = import.meta.env.VITE_LERNOVA_AI_URL as string | undefined;

export async function askLernovaAI(messages: LernovaMessage[], signal?: AbortSignal): Promise<LernovaReply> {
  if (!AI_URL) throw new Error("Не задан VITE_LERNOVA_AI_URL.");
  const response = await fetch(`${AI_URL.replace(/\/$/, "")}/v1/chat/completions`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ messages }),
    signal,
  });
  const data = await response.json() as {
    choices?: Array<{ message?: { content?: string } }>;
    provider?: "groq" | "gemini";
    model?: string;
    error?: { message?: string };
  };
  if (!response.ok) throw new Error(data.error?.message || `AI request failed (${response.status})`);
  const content = data.choices?.[0]?.message?.content;
  if (!content) throw new Error("AI вернул пустой ответ.");
  return { content, provider: data.provider || (response.headers.get("X-Lernova-Provider") as "groq" | "gemini") || "groq", model: data.model || "unknown" };
}
