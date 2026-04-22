import {CallableRequest, HttpsError} from "firebase-functions/v2/https";

export function requireAuth(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "You must be signed in.");
  }
  return uid;
}

export function requireAdminOrProvider(
  request: CallableRequest<unknown>,
): string {
  const uid = requireAuth(request);
  const token = request.auth?.token ?? {};
  const isAdmin = token.admin === true;
  const isProvider = token.provider === true;

  if (!isAdmin && !isProvider) {
    throw new HttpsError(
      "permission-denied",
      "Only admins or providers can perform this action.",
    );
  }

  return uid;
}

export function asObject(value: unknown): Record<string, unknown> {
  if (value == null || typeof value !== "object" || Array.isArray(value)) {
    throw new HttpsError("invalid-argument", "Invalid request payload.");
  }
  return value as Record<string, unknown>;
}

export function getRequiredString(
  data: Record<string, unknown>,
  key: string,
  label = key,
): string {
  const value = data[key];
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new HttpsError("invalid-argument", `${label} is required.`);
  }
  return value.trim();
}

export function getRequiredUrl(
  data: Record<string, unknown>,
  key: string,
  label = key,
): string {
  const value = getRequiredString(data, key, label);
  try {
    const url = new URL(value);
    if (url.protocol !== "http:" && url.protocol !== "https:") {
      throw new Error("Invalid protocol");
    }
    return url.toString();
  } catch {
    throw new HttpsError("invalid-argument", `${label} must be a valid URL.`);
  }
}
