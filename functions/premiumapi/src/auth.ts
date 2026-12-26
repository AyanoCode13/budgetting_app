import { createRemoteJWKSet, jwtVerify, type JWTVerifyGetKey } from "jose";
import { HttpError } from "./http.js";

export type AuthConfig = {
  jwksUrl: string;
  authBaseUrl: string;
};

let cachedJwks: JWTVerifyGetKey | undefined;
let cachedJwksUrl: string | undefined;

export function resetAuthCache() {
  cachedJwks = undefined;
  cachedJwksUrl = undefined;
}

function jwksFor(url: string): JWTVerifyGetKey {
  if (!cachedJwks || cachedJwksUrl !== url) {
    cachedJwks = createRemoteJWKSet(new URL(url));
    cachedJwksUrl = url;
  }
  return cachedJwks;
}

export async function verifyUserJwt(
  request: Request,
  config: AuthConfig,
  jwks: JWTVerifyGetKey = jwksFor(config.jwksUrl),
): Promise<string> {
  const header = request.headers.get("authorization");
  if (!header?.toLowerCase().startsWith("bearer ")) {
    throw new HttpError(401, "Unauthorized", "unauthorized");
  }
  const token = header.slice(7).trim();
  if (!token) {
    throw new HttpError(401, "Unauthorized", "unauthorized");
  }

  const origin = new URL(config.authBaseUrl).origin;
  try {
    const { payload } = await jwtVerify(token, jwks, {
      algorithms: ["EdDSA"],
      issuer: origin,
      audience: origin,
    });
    if (!payload.sub) {
      throw new HttpError(401, "Unauthorized", "unauthorized");
    }
    if (payload.role && payload.role !== "authenticated") {
      throw new HttpError(401, "Unauthorized", "unauthorized");
    }
    return payload.sub;
  } catch (error) {
    if (error instanceof HttpError) throw error;
    throw new HttpError(401, "Unauthorized", "unauthorized");
  }
}
