import { HttpError } from "./http.js";

const BASE = "https://bankaccountdata.gocardless.com/api/v2";

export type Institution = {
  id: string;
  name: string;
  bic?: string;
  logo?: string;
  countries?: string[];
  transaction_total_days?: string;
  max_access_valid_for_days?: string;
};

export type TokenPair = {
  access: string;
  refresh: string;
  accessExpiresAt: number;
};

export type Requisition = {
  id: string;
  status: string;
  link: string;
  institution_id: string;
  accounts: string[];
  agreement?: string;
};

export type AccountDetails = {
  iban?: string;
  name?: string;
  displayName?: string;
  currency?: string;
  ownerName?: string;
};

export type ProviderTransaction = {
  transactionId?: string;
  internalTransactionId?: string;
  bookingDate?: string;
  valueDate?: string;
  creditorName?: string;
  debtorName?: string;
  remittanceInformationUnstructured?: string;
  remittanceInformationUnstructuredArray?: string[];
  transactionAmount?: { amount?: string; currency?: string };
};

type TokenCache = TokenPair | undefined;

let memoryTokens: TokenCache;

export function resetGoCardlessCache() {
  memoryTokens = undefined;
}

async function gcFetch<T>(
  path: string,
  init: RequestInit & { accessToken?: string } = {},
): Promise<T> {
  const headers = new Headers(init.headers);
  headers.set("Accept", "application/json");
  if (init.body && !headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json");
  }
  if (init.accessToken) {
    headers.set("Authorization", `Bearer ${init.accessToken}`);
  }
  const response = await fetch(`${BASE}${path}`, { ...init, headers });
  const text = await response.text();
  const data = text ? (JSON.parse(text) as T & { detail?: string; summary?: string }) : ({} as T);
  if (!response.ok) {
    const detail =
      (data as { detail?: string; summary?: string }).detail ??
      (data as { summary?: string }).summary ??
      `GoCardless request failed (${response.status})`;
    throw new HttpError(response.status === 401 ? 502 : 502, detail, "gocardless_error");
  }
  return data;
}

export async function createTokenPair(
  secretId: string,
  secretKey: string,
): Promise<TokenPair> {
  const created = await gcFetch<{ refresh: string; refresh_expires: number }>("/token/new/", {
    method: "POST",
    body: JSON.stringify({ secret_id: secretId, secret_key: secretKey }),
  });
  const refreshed = await gcFetch<{ access: string; access_expires: number }>("/token/refresh/", {
    method: "POST",
    body: JSON.stringify({ refresh: created.refresh }),
  });
  const pair = {
    access: refreshed.access,
    refresh: created.refresh,
    accessExpiresAt: Date.now() + Math.max(60, refreshed.access_expires - 60) * 1000,
  };
  memoryTokens = pair;
  return pair;
}

export async function refreshAccessToken(refresh: string): Promise<TokenPair> {
  const refreshed = await gcFetch<{ access: string; access_expires: number }>("/token/refresh/", {
    method: "POST",
    body: JSON.stringify({ refresh }),
  });
  const pair = {
    access: refreshed.access,
    refresh,
    accessExpiresAt: Date.now() + Math.max(60, refreshed.access_expires - 60) * 1000,
  };
  memoryTokens = pair;
  return pair;
}

export async function getAccessToken(input: {
  secretId: string;
  secretKey: string;
  storedRefresh?: string | null;
}): Promise<TokenPair> {
  if (memoryTokens && memoryTokens.accessExpiresAt > Date.now()) {
    return memoryTokens;
  }
  if (input.storedRefresh) {
    try {
      return await refreshAccessToken(input.storedRefresh);
    } catch {
      // Fall through to a fresh token pair from app secrets.
    }
  }
  return createTokenPair(input.secretId, input.secretKey);
}

export async function listInstitutions(
  accessToken: string,
  country: string,
): Promise<Institution[]> {
  return gcFetch<Institution[]>(`/institutions/?country=${encodeURIComponent(country)}`, {
    accessToken,
  });
}

export async function createAgreement(
  accessToken: string,
  institutionId: string,
): Promise<{ id: string; access_valid_for_days: number }> {
  return gcFetch("/agreements/enduser/", {
    method: "POST",
    accessToken,
    body: JSON.stringify({
      institution_id: institutionId,
      max_historical_days: 90,
      access_valid_for_days: 90,
      access_scope: ["balances", "details", "transactions"],
    }),
  });
}

export async function createRequisition(input: {
  accessToken: string;
  institutionId: string;
  redirect: string;
  reference: string;
  agreementId: string;
  language?: string;
}): Promise<Requisition> {
  return gcFetch("/requisitions/", {
    method: "POST",
    accessToken: input.accessToken,
    body: JSON.stringify({
      redirect: input.redirect,
      institution_id: input.institutionId,
      reference: input.reference,
      agreement: input.agreementId,
      user_language: input.language ?? "EN",
    }),
  });
}

export async function getRequisition(
  accessToken: string,
  requisitionId: string,
): Promise<Requisition> {
  return gcFetch(`/requisitions/${encodeURIComponent(requisitionId)}/`, { accessToken });
}

export async function getAccountDetails(
  accessToken: string,
  accountId: string,
): Promise<AccountDetails> {
  const payload = await gcFetch<{ account?: AccountDetails } & AccountDetails>(
    `/accounts/${encodeURIComponent(accountId)}/details/`,
    { accessToken },
  );
  return payload.account ?? payload;
}

export async function listBookedTransactions(
  accessToken: string,
  accountId: string,
  dateFrom?: string,
): Promise<ProviderTransaction[]> {
  const params = new URLSearchParams();
  if (dateFrom) params.set("date_from", dateFrom);
  const suffix = params.size ? `?${params.toString()}` : "";
  const payload = await gcFetch<{
    transactions?: { booked?: ProviderTransaction[]; pending?: ProviderTransaction[] };
  }>(`/accounts/${encodeURIComponent(accountId)}/transactions/${suffix}`, { accessToken });
  return payload.transactions?.booked ?? [];
}

export function providerTransactionId(
  accountId: string,
  tx: ProviderTransaction,
): string {
  if (tx.internalTransactionId) return tx.internalTransactionId;
  if (tx.transactionId) return `${accountId}:${tx.transactionId}`;
  const amount = tx.transactionAmount?.amount ?? "";
  const date = tx.bookingDate ?? tx.valueDate ?? "";
  const info = tx.remittanceInformationUnstructured ?? "";
  return `${accountId}:${date}:${amount}:${info}`.slice(0, 240);
}

export function merchantOf(tx: ProviderTransaction): string | null {
  return tx.creditorName ?? tx.debtorName ?? null;
}

export function descriptionOf(tx: ProviderTransaction): string | null {
  if (tx.remittanceInformationUnstructured) return tx.remittanceInformationUnstructured;
  if (tx.remittanceInformationUnstructuredArray?.length) {
    return tx.remittanceInformationUnstructuredArray.join(" ");
  }
  return null;
}
