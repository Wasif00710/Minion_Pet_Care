import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError} from "firebase-functions/v2/https";
import Stripe from "stripe";

const db = getFirestore();

export interface StoredOrderItem {
  productId: string;
  name: string;
  imageUrl?: string;
  category?: string;
  unitPrice: number;
  quantity: number;
  totalPrice: number;
}

export interface StoredShippingInfo {
  fullName?: string;
  email?: string;
  phone?: string;
  addressLine?: string;
  city?: string;
  area?: string;
  postalCode?: string;
  instructions?: string;
}

export interface StoredOrder {
  id: string;
  userId: string;
  items: StoredOrderItem[];
  subtotal: number;
  total: number;
  paymentStatus: string;
  orderStatus: string;
  shippingInfo?: StoredShippingInfo | null;
}

export async function getOwnedOrder(orderId: string, userId: string): Promise<StoredOrder> {
  const snapshot = await db.collection("orders").doc(orderId).get();
  if (!snapshot.exists) {
    throw new HttpsError("not-found", "Order not found.");
  }
  const order = parseOrder(orderId, snapshot.data() ?? {});
  if (order.userId !== userId) {
    throw new HttpsError("permission-denied", "You can only access your own orders.");
  }
  return order;
}

export async function setCheckoutSessionCreated(params: {
  orderId: string;
  userId: string;
  sessionId: string;
  checkoutUrl: string;
}): Promise<void> {
  const {orderId, userId, sessionId, checkoutUrl} = params;
  const batch = db.batch();
  batch.set(db.collection("orders").doc(orderId), {
    paymentStatus: "checkout_session_created",
    orderStatus: "awaiting_payment",
  }, {merge: true});
  batch.set(db.collection("payments").doc(orderId), {
    id: orderId,
    orderId,
    userId,
    provider: "stripe",
    status: "checkout_session_created",
    checkoutUrl,
    checkoutSessionId: sessionId,
    updatedAt: FieldValue.serverTimestamp(),
    createdAt: FieldValue.serverTimestamp(),
  }, {merge: true});
  await batch.commit();
}

export async function markOrderPaidFromSession(session: Stripe.Checkout.Session): Promise<void> {
  const orderId = session.metadata?.orderId ?? session.client_reference_id ?? "";
  const userId = session.metadata?.userId ?? "";
  const paymentIntentId = typeof session.payment_intent === "string" ? session.payment_intent : "";
  const amountTotal = typeof session.amount_total === "number" ? session.amount_total / 100 : 0;
  const currency = typeof session.currency === "string" ? session.currency : "";
  if (!orderId) return;
  const batch = db.batch();
  batch.set(db.collection("orders").doc(orderId), {
    paymentStatus: "paid",
    orderStatus: "confirmed",
    paidAt: FieldValue.serverTimestamp(),
  }, {merge: true});
  batch.set(db.collection("payments").doc(orderId), {
    id: orderId,
    orderId,
    userId,
    provider: "stripe",
    status: "paid",
    checkoutSessionId: session.id,
    stripePaymentIntentId: paymentIntentId,
    amountTotal,
    currency,
    updatedAt: FieldValue.serverTimestamp(),
    createdAt: FieldValue.serverTimestamp(),
  }, {merge: true});
  await batch.commit();
}

export async function markOrderCheckoutProblemFromSession(
  session: Stripe.Checkout.Session,
  problem: "expired" | "failed",
): Promise<void> {
  const orderId = session.metadata?.orderId ?? session.client_reference_id ?? "";
  const userId = session.metadata?.userId ?? "";
  if (!orderId) return;
  const paymentStatus = problem === "expired" ? "checkout_expired" : "payment_failed";
  const batch = db.batch();
  batch.set(db.collection("orders").doc(orderId), {
    paymentStatus,
    orderStatus: "pending_payment",
  }, {merge: true});
  batch.set(db.collection("payments").doc(orderId), {
    id: orderId,
    orderId,
    userId,
    provider: "stripe",
    status: paymentStatus,
    checkoutSessionId: session.id,
    updatedAt: FieldValue.serverTimestamp(),
    createdAt: FieldValue.serverTimestamp(),
  }, {merge: true});
  await batch.commit();
}

export async function updateBookingStatus(params: {
  bookingId: string;
  status: string;
  actorUid: string;
}): Promise<void> {
  await db.collection("bookings").doc(params.bookingId).set({
    status: params.status,
    updatedAt: FieldValue.serverTimestamp(),
    updatedBy: params.actorUid,
  }, {merge: true});
}

function parseOrder(orderId: string, data: FirebaseFirestore.DocumentData): StoredOrder {
  const rawItems = Array.isArray(data.items) ? data.items : [];
  const items: StoredOrderItem[] = rawItems
    .filter((item) => item && typeof item === "object")
    .map((item) => {
      const map = item as Record<string, unknown>;
      return {
        productId: asString(map.productId),
        name: asString(map.name),
        imageUrl: asString(map.imageUrl),
        category: asString(map.category),
        unitPrice: asNumber(map.unitPrice),
        quantity: asInt(map.quantity),
        totalPrice: asNumber(map.totalPrice),
      };
    });

  const rawShipping = data.shippingInfo && typeof data.shippingInfo === "object"
    ? (data.shippingInfo as Record<string, unknown>)
    : null;

  const shippingInfo: StoredShippingInfo | null = rawShipping
    ? {
        fullName: asString(rawShipping.fullName),
        email: asString(rawShipping.email),
        phone: asString(rawShipping.phone),
        addressLine: asString(rawShipping.addressLine),
        city: asString(rawShipping.city),
        area: asString(rawShipping.area),
        postalCode: asString(rawShipping.postalCode),
        instructions: asString(rawShipping.instructions),
      }
    : null;

  return {
    id: asString(data.id) || orderId,
    userId: asString(data.userId),
    items,
    subtotal: asNumber(data.subtotal),
    total: asNumber(data.total),
    paymentStatus: asString(data.paymentStatus),
    orderStatus: asString(data.orderStatus),
    shippingInfo,
  };
}

function asString(value: unknown): string {
  return typeof value === "string" ? value : "";
}
function asNumber(value: unknown): number {
  return typeof value === "number" ? value : 0;
}
function asInt(value: unknown): number {
  return typeof value === "number" ? Math.trunc(value) : 0;
}
