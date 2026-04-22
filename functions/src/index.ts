import {initializeApp} from "firebase-admin/app";
import * as logger from "firebase-functions/logger";
import Stripe from "stripe";
import {onCall, onRequest, HttpsError} from "firebase-functions/v2/https";

import {asObject, getRequiredString, getRequiredUrl, requireAdminOrProvider, requireAuth} from "./auth";
import {REGION, STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET} from "./config";
import {getOwnedOrder, markOrderCheckoutProblemFromSession, markOrderPaidFromSession, setCheckoutSessionCreated, updateBookingStatus} from "./orders";
import {buildStripeLineItems, getStripeClient} from "./stripe";

initializeApp();

export const createStripeCheckoutSession = onCall(
  {
    region: REGION,
    secrets: [STRIPE_SECRET_KEY],
  },
  async (request) => {
    const uid = requireAuth(request);
    const data = asObject(request.data);
    const orderId = getRequiredString(data, "orderId");
    const successUrl = getRequiredUrl(data, "successUrl");
    const cancelUrl = getRequiredUrl(data, "cancelUrl");

    const order = await getOwnedOrder(orderId, uid);
    const stripe = getStripeClient();
    const session = await stripe.checkout.sessions.create({
      mode: "payment",
      line_items: buildStripeLineItems(order),
      success_url: successUrl,
      cancel_url: cancelUrl,
      client_reference_id: orderId,
      customer_email: order.shippingInfo?.email || undefined,
      metadata: {
        orderId,
        userId: uid,
      },
    });

    if (!session.url) {
      throw new HttpsError("internal", "Stripe did not return a Checkout URL.");
    }

    await setCheckoutSessionCreated({
      orderId,
      userId: uid,
      sessionId: session.id,
      checkoutUrl: session.url,
    });

    return {
      sessionId: session.id,
      url: session.url,
    };
  },
);

export const stripeWebhook = onRequest(
  {
    region: REGION,
    secrets: [STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET],
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }

    const signature = req.headers["stripe-signature"];
    if (typeof signature !== "string") {
      res.status(400).send("Missing Stripe signature");
      return;
    }

    const stripe = getStripeClient();
    let event: Stripe.Event;

    try {
      event = stripe.webhooks.constructEvent(
        req.rawBody,
        signature,
        STRIPE_WEBHOOK_SECRET.value(),
      );
    } catch (error) {
      logger.error("Stripe webhook signature verification failed", error);
      res.status(400).send("Invalid webhook signature");
      return;
    }

    try {
      switch (event.type) {
      case "checkout.session.completed":
      case "checkout.session.async_payment_succeeded":
        await markOrderPaidFromSession(event.data.object as Stripe.Checkout.Session);
        break;
      case "checkout.session.expired":
        await markOrderCheckoutProblemFromSession(event.data.object as Stripe.Checkout.Session, "expired");
        break;
      case "checkout.session.async_payment_failed":
        await markOrderCheckoutProblemFromSession(event.data.object as Stripe.Checkout.Session, "failed");
        break;
      default:
        logger.info(`Unhandled Stripe event type: ${event.type}`);
      }
      res.status(200).json({received: true});
    } catch (error) {
      logger.error("Stripe webhook processing failed", error);
      res.status(500).send("Webhook processing failed");
    }
  },
);

export const confirmBookingStatus = onCall(
  {
    region: REGION,
  },
  async (request) => {
    const actorUid = requireAdminOrProvider(request);
    const data = asObject(request.data);
    const bookingId = getRequiredString(data, "bookingId");
    const status = getRequiredString(data, "status");

    const allowed = ["pending", "confirmed", "completed", "cancelled"].includes(status);
    if (!allowed) {
      throw new HttpsError("invalid-argument", "Invalid booking status.");
    }

    await updateBookingStatus({bookingId, status, actorUid});
    return {ok: true, bookingId, status};
  },
);
