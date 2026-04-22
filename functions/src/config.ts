import {defineSecret, defineString} from "firebase-functions/params";

export const REGION = "us-central1";
export const STRIPE_SECRET_KEY = defineSecret("STRIPE_SECRET_KEY");
export const STRIPE_WEBHOOK_SECRET = defineSecret("STRIPE_WEBHOOK_SECRET");
export const STRIPE_CURRENCY = defineString("STRIPE_CURRENCY", {
  default: "bdt",
});
