import { query } from "./db";

export type ProfilePremium = {
  id: string;
  premium_status: string;
  stripe_customer_id: string | null;
  premium_until: Date | null;
};

export async function loadPremium(userId: string): Promise<ProfilePremium> {
  const rows = await query<ProfilePremium>(
    `INSERT INTO profiles (id)
     VALUES ($1)
     ON CONFLICT (id) DO UPDATE SET id = profiles.id
     RETURNING id, premium_status, stripe_customer_id, premium_until`,
    [userId],
  );
  return rows[0];
}

export function isPremiumActive(profile: ProfilePremium): boolean {
  if (profile.premium_status !== "active") return false;
  if (!profile.premium_until) return true;
  return new Date(profile.premium_until).getTime() > Date.now();
}

export async function requirePremium(userId: string): Promise<ProfilePremium> {
  const profile = await loadPremium(userId);
  if (!isPremiumActive(profile)) {
    throw new PremiumError();
  }
  return profile;
}

export class PremiumError extends Error {
  constructor() {
    super("Premium required");
    this.name = "PremiumError";
  }
}

export async function setPremium(opts: {
  userId: string;
  status: string;
  customerId?: string | null;
  until?: Date | null;
}): Promise<void> {
  await query(
    `INSERT INTO profiles (id, premium_status, stripe_customer_id, premium_until)
     VALUES ($1, $2, $3, $4)
     ON CONFLICT (id) DO UPDATE SET
       premium_status = EXCLUDED.premium_status,
       stripe_customer_id = COALESCE(EXCLUDED.stripe_customer_id, profiles.stripe_customer_id),
       premium_until = EXCLUDED.premium_until`,
    [opts.userId, opts.status, opts.customerId ?? null, opts.until ?? null],
  );
}
