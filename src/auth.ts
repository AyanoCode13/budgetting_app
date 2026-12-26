import { createRemoteJWKSet, jwtVerify } from "jose";

const jwksUrl = process.env.NEON_AUTH_JWKS_URL;
const authBase = process.env.NEON_AUTH_BASE_URL;

const jwks = jwksUrl ? createRemoteJWKSet(new URL(jwksUrl)) : null;
const issuer = authBase ? new URL(authBase).origin : null;

export async function requireUserId(request: Request): Promise<string> {
  const header = request.headers.get("authorization");
  if (!header?.toLowerCase().startsWith("bearer ")) {
    throw new AuthError();
  }
  if (!jwks || !issuer) {
    throw new AuthError();
  }
  try {
    const { payload } = await jwtVerify(header.slice(7), jwks, { issuer });
    if (!payload.sub) throw new AuthError();
    return payload.sub;
  } catch {
    throw new AuthError();
  }
}

export class AuthError extends Error {
  constructor() {
    super("Unauthorized");
    this.name = "AuthError";
  }
}
