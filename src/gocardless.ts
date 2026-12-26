const BASE = "https://bankaccountdata.gocardless.com/api/v2";

type TokenResponse = { access: string; access_expires: number };

let cachedToken: { value: string; expiresAt: number } | null = null;

function credentials() {
  const secretId = process.env.GOCARDLESS_SECRET_ID;
  const secretKey = process.env.GOCARDLESS_SECRET_KEY;
  if (!secretId || !secretKey) {
    throw new ConfigError("Bank linking is not configured");
  }
  return { secretId, secretKey };
}

export class ConfigError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "ConfigError";
  }
}

async function accessToken(): Promise<string> {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 30_000) {
    return cachedToken.value;
  }
  const { secretId, secretKey } = credentials();
  const response = await fetch(`${BASE}/token/new/`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Accept: "application/json" },
    body: JSON.stringify({ secret_id: secretId, secret_key: secretKey }),
  });
  if (!response.ok) {
    throw new Error(`GoCardless token failed (${response.status})`);
  }
  const body = (await response.json()) as TokenResponse;
  cachedToken = {
    value: body.access,
    expiresAt: Date.now() + body.access_expires * 1000,
  };
  return body.access;
}

async function gc<T>(path: string, init: RequestInit = {}): Promise<T> {
  const token = await accessToken();
  const response = await fetch(`${BASE}${path}`, {
    ...init,
    headers: {
      Accept: "application/json",
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
      ...(init.headers ?? {}),
    },
  });
  if (!response.ok) {
    const detail = await response.text();
    throw new Error(`GoCardless ${path} failed (${response.status}): ${detail}`);
  }
  return (await response.json()) as T;
}

export type Institution = {
  id: string;
  name: string;
  bic?: string;
  logo?: string;
  countries?: string[];
};

export async function listInstitutions(country: string): Promise<Institution[]> {
  return gc<Institution[]>(
    `/institutions/?country=${encodeURIComponent(country.toLowerCase())}`,
  );
}

export type Requisition = {
  id: string;
  link: string;
  status: string;
  accounts: string[];
};

export async function createRequisition(opts: {
  institutionId: string;
  redirect: string;
  reference: string;
  language?: string;
}): Promise<Requisition> {
  return gc<Requisition>("/requisitions/", {
    method: "POST",
    body: JSON.stringify({
      redirect: opts.redirect,
      institution_id: opts.institutionId,
      reference: opts.reference,
      user_language: opts.language ?? "EN",
    }),
  });
}

export async function getRequisition(id: string): Promise<Requisition> {
  return gc<Requisition>(`/requisitions/${id}/`);
}

export type AccountDetails = {
  account?: { iban?: string; name?: string; currency?: string };
};

export async function getAccountDetails(accountId: string): Promise<AccountDetails> {
  return gc<AccountDetails>(`/accounts/${accountId}/details/`);
}

export type BankTx = {
  transactionId?: string;
  internalTransactionId?: string;
  bookingDate?: string;
  valueDate?: string;
  transactionAmount?: { amount?: string; currency?: string };
  creditorName?: string;
  debtorName?: string;
  remittanceInformationUnstructured?: string;
};

export async function listAccountTransactions(accountId: string): Promise<{
  booked: BankTx[];
  pending: BankTx[];
}> {
  const body = await gc<{
    transactions?: { booked?: BankTx[]; pending?: BankTx[] };
  }>(`/accounts/${accountId}/transactions/`);
  return {
    booked: body.transactions?.booked ?? [],
    pending: body.transactions?.pending ?? [],
  };
}
