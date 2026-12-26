export type CategoryRow = {
  id: string;
  name: string;
  parent_id: string | null;
};

export type Suggestion = {
  categoryId: string | null;
  confidence: number;
};

export async function suggestCategory(opts: {
  merchant: string | null;
  description: string | null;
  amount: number;
  currency: string | null;
  bookedOn: string;
  categories: CategoryRow[];
}): Promise<Suggestion> {
  const baseUrl = process.env.NEON_AI_GATEWAY_BASE_URL;
  const token = process.env.NEON_AI_GATEWAY_TOKEN;
  if (!baseUrl || !token || opts.categories.length === 0) {
    return { categoryId: null, confidence: 0 };
  }

  const catalog = opts.categories.map((c) => ({
    id: c.id,
    name: c.name,
    parentId: c.parent_id,
  }));

  try {
    const response = await fetch(`${baseUrl}/v1/chat/completions`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: process.env.CATEGORIZER_MODEL ?? "gpt-4o-mini",
        temperature: 0,
        response_format: { type: "json_object" },
        messages: [
          {
            role: "system",
            content:
              "Assign the bank transaction to one existing category id. Reply JSON only: {\"category_id\":\"...\",\"confidence\":0.0}. Use only ids from the provided list. If unsure, set category_id to null and confidence below 0.5.",
          },
          {
            role: "user",
            content: JSON.stringify({
              merchant: opts.merchant,
              description: opts.description,
              amount: opts.amount,
              currency: opts.currency,
              date: opts.bookedOn,
              categories: catalog,
            }),
          },
        ],
      }),
    });
    if (!response.ok) {
      return { categoryId: null, confidence: 0 };
    }
    const body = (await response.json()) as {
      choices?: { message?: { content?: string } }[];
    };
    const raw = body.choices?.[0]?.message?.content ?? "{}";
    const parsed = JSON.parse(raw) as {
      category_id?: string | null;
      confidence?: number;
    };
    const allowed = new Set(opts.categories.map((c) => c.id));
    const categoryId =
      parsed.category_id && allowed.has(parsed.category_id)
        ? parsed.category_id
        : null;
    const confidence = Math.max(
      0,
      Math.min(1, Number(parsed.confidence ?? 0) || 0),
    );
    if (!categoryId || confidence < 0.5) {
      return { categoryId, confidence };
    }
    return { categoryId, confidence };
  } catch {
    return { categoryId: null, confidence: 0 };
  }
}
