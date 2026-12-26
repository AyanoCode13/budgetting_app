export type FunctionEnv = {
  databaseUrl: string;
  authJwksUrl: string;
  authBaseUrl: string;
  stripeSecretKey: string;
  stripeWebhookSecret: string;
  stripePriceId: string;
  stripeSuccessUrl: string;
  stripeCancelUrl: string;
  stripePortalReturnUrl: string;
  gocardlessSecretId: string;
  gocardlessSecretKey: string;
  gocardlessRedirectUrl: string;
  tokenEncryptionKey: string;
  aiGatewayToken: string | undefined;
  aiGatewayBaseUrl: string | undefined;
  categorizerModel: string;
};

function required(name: string, source: NodeJS.ProcessEnv = process.env): string {
  const value = source[name]?.trim();
  if (!value) {
    throw new Error(`${name} is required`);
  }
  return value;
}

export function loadEnv(source: NodeJS.ProcessEnv = process.env): FunctionEnv {
  return {
    databaseUrl: required("DATABASE_URL", source),
    authJwksUrl: required("NEON_AUTH_JWKS_URL", source),
    authBaseUrl: required("NEON_AUTH_BASE_URL", source),
    stripeSecretKey: required("STRIPE_SECRET_KEY", source),
    stripeWebhookSecret: required("STRIPE_WEBHOOK_SECRET", source),
    stripePriceId: required("STRIPE_PRICE_ID", source),
    stripeSuccessUrl: required("STRIPE_SUCCESS_URL", source),
    stripeCancelUrl: required("STRIPE_CANCEL_URL", source),
    stripePortalReturnUrl: required("STRIPE_PORTAL_RETURN_URL", source),
    gocardlessSecretId: required("GOCARDLESS_SECRET_ID", source),
    gocardlessSecretKey: required("GOCARDLESS_SECRET_KEY", source),
    gocardlessRedirectUrl: required("GOCARDLESS_REDIRECT_URL", source),
    tokenEncryptionKey: required("TOKEN_ENCRYPTION_KEY", source),
    aiGatewayToken: source.NEON_AI_GATEWAY_TOKEN?.trim() || undefined,
    aiGatewayBaseUrl: source.NEON_AI_GATEWAY_BASE_URL?.trim() || undefined,
    categorizerModel: source.AI_CATEGORIZER_MODEL?.trim() || "gpt-oss-20b",
  };
}

export function missingRuntimeEnv(source: NodeJS.ProcessEnv = process.env): string[] {
  const names = [
    "DATABASE_URL",
    "NEON_AUTH_JWKS_URL",
    "NEON_AUTH_BASE_URL",
    "STRIPE_SECRET_KEY",
    "STRIPE_WEBHOOK_SECRET",
    "STRIPE_PRICE_ID",
    "STRIPE_SUCCESS_URL",
    "STRIPE_CANCEL_URL",
    "STRIPE_PORTAL_RETURN_URL",
    "GOCARDLESS_SECRET_ID",
    "GOCARDLESS_SECRET_KEY",
    "GOCARDLESS_REDIRECT_URL",
    "TOKEN_ENCRYPTION_KEY",
  ];
  return names.filter((name) => !source[name]?.trim());
}
