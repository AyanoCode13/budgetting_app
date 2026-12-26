import type { CategoryRow } from "./db.js";

export const CONFIDENCE_THRESHOLD = 0.7;

export type CategorizerInput = {
  merchant: string | null;
  description: string | null;
  amount: number;
  currency: string;
  bookedOn: string;
  categories: CategoryRow[];
};

export type CategorizerSuggestion = {
  categoryId: string | null;
  confidence: number;
};

export function categoryTree(categories: CategoryRow[]): Array<{
  id: string;
  name: string;
  parent: string | null;
}> {
  const names = new Map(categories.map((category) => [category.id, category.name]));
  return categories.map((category) => ({
    id: category.id,
    name: category.name,
    parent: category.parent_id ? names.get(category.parent_id) ?? null : null,
  }));
}

export function acceptSuggestion(
  raw: { category_id?: unknown; confidence?: unknown },
  categories: CategoryRow[],
  threshold = CONFIDENCE_THRESHOLD,
): CategorizerSuggestion {
  const allowed = new Set(categories.map((category) => category.id));
  const categoryId = typeof raw.category_id === "string" ? raw.category_id : null;
  const confidence =
    typeof raw.confidence === "number"
      ? raw.confidence
      : typeof raw.confidence === "string"
        ? Number(raw.confidence)
        : 0;
  const safeConfidence = Number.isFinite(confidence)
    ? Math.min(1, Math.max(0, confidence))
    : 0;

  if (!categoryId || !allowed.has(categoryId) || safeConfidence < threshold) {
    return { categoryId: null, confidence: safeConfidence };
  }
  return { categoryId, confidence: safeConfidence };
}

function extractJson(text: string): { category_id?: unknown; confidence?: unknown } {
  const trimmed = text.trim();
  const fenced = trimmed.match(/\{[\s\S]*\}/);
  if (!fenced) return {};
  try {
    return JSON.parse(fenced[0]) as { category_id?: unknown; confidence?: unknown };
  } catch {
    return {};
  }
}

export async function suggestCategory(
  input: CategorizerInput,
  options: {
    baseUrl?: string;
    token?: string;
    model: string;
    fetchImpl?: typeof fetch;
  },
): Promise<CategorizerSuggestion> {
  if (!options.baseUrl || !options.token || input.categories.length === 0) {
    return { categoryId: null, confidence: 0 };
  }

  const fetchImpl = options.fetchImpl ?? fetch;
  const response = await fetchImpl(`${options.baseUrl.replace(/\/$/, "")}/v1/chat/completions`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${options.token}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: options.model,
      temperature: 0,
      response_format: { type: "json_object" },
      messages: [
        {
          role: "system",
          content:
            "You categorize a bank debit for a personal budget. Reply with JSON only: {\"category_id\": string|null, \"confidence\": number}. Choose category_id only from the provided list. If unsure, return category_id null and a confidence below 0.7. Never invent a category.",
        },
        {
          role: "user",
          content: JSON.stringify({
            merchant: input.merchant,
            description: input.description,
            amount: input.amount,
            currency: input.currency,
            date: input.bookedOn,
            categories: categoryTree(input.categories),
          }),
        },
      ],
    }),
  });

  if (!response.ok) {
    return { categoryId: null, confidence: 0 };
  }

  const payload = (await response.json()) as {
    choices?: Array<{ message?: { content?: string } }>;
  };
  const content = payload.choices?.[0]?.message?.content ?? "";
  return acceptSuggestion(extractJson(content), input.categories);
}
