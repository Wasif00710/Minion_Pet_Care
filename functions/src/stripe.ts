import {HttpsError} from "firebase-functions/v2/https";
import Stripe from "stripe";

import {STRIPE_CURRENCY, STRIPE_SECRET_KEY} from "./config";
import {StoredOrder} from "./orders";

export function getStripeClient(): Stripe {
  return new Stripe(STRIPE_SECRET_KEY.value(), {
    appInfo: {
      name: "Minion Pet Care",
      version: "1.0.0",
    },
  });
}

export function buildStripeLineItems(
  order: StoredOrder,
): Stripe.Checkout.SessionCreateParams.LineItem[] {
  const currency = STRIPE_CURRENCY.value().toLowerCase();
  const lineItems = order.items
    .filter((item) => item.quantity > 0 && item.unitPrice > 0)
    .map<Stripe.Checkout.SessionCreateParams.LineItem>((item) => ({
      quantity: item.quantity,
      price_data: {
        currency,
        unit_amount: toMinorUnits(item.unitPrice),
        product_data: {
          name: item.name,
          description: item.category?.trim() || undefined,
          images: item.imageUrl?.trim() ? [item.imageUrl.trim()] : undefined,
        },
      },
    }));

  if (lineItems.length === 0) {
    throw new HttpsError(
      "failed-precondition",
      "Order has no valid items for Stripe Checkout.",
    );
  }

  return lineItems;
}

function toMinorUnits(amount: number): number {
  return Math.round(amount * 100);
}
