export function parseAmount(value: string | number): number {
  const amount = typeof value === "number" ? value : Number(value);
  if (!Number.isFinite(amount)) {
    throw new Error(`Invalid amount: ${value}`);
  }
  return amount;
}

export function isDebit(amount: string | number): boolean {
  return parseAmount(amount) < 0;
}

export function isCredit(amount: string | number): boolean {
  return parseAmount(amount) > 0;
}

export function spendAmount(amount: string | number): number {
  return Math.abs(parseAmount(amount));
}

export function toDateOnly(value: string | Date): string {
  if (value instanceof Date) {
    return value.toISOString().slice(0, 10);
  }
  return value.slice(0, 10);
}
