export const PRICE_ID = "price_1UmRufGpOylgPpxLGoCOExHH";
export const LINK_ID = "plink_1UmRvIGpOylgPpxLDMcX3Uur";
export const PRODUCT_ID = "prod_Vo42JBod3DmLwE";
export const BUCKET = "ha-ui-starter-private";
export const ZIP_PATH = "ha-ui-starter-design-system.zip";

export function verifiedOrder(session) {
  const line = session?.line_items?.data?.[0];
  const email = session?.customer_details?.email?.trim().toLowerCase();
  const intent = session?.payment_intent;
  const charge = intent?.latest_charge;
  if (session?.livemode !== false || session?.mode !== "payment" ||
      session?.status !== "complete" || session?.payment_status !== "paid" ||
      !session?.id?.startsWith("cs_test_") || session.payment_link !== LINK_ID ||
      session.amount_total !== 999 || session.currency !== "gbp" ||
      session.line_items?.data?.length !== 1 || session.line_items?.has_more !== false ||
      line?.quantity !== 1 || line.price?.id !== PRICE_ID || line.price?.product !== PRODUCT_ID ||
      line.amount_total !== 999 || line.currency !== "gbp" ||
      !email || !email.includes("@") ||
      intent?.livemode !== false || intent?.status !== "succeeded" ||
      intent?.amount_received !== 999 || intent?.currency !== "gbp" ||
      !intent?.id?.startsWith("pi_") || charge?.livemode !== false || charge?.paid !== true ||
      charge?.refunded !== false || charge?.amount_refunded !== 0 || charge?.disputed !== false) return null;
  return {
    checkout_session_id: session.id, payment_intent_id: intent.id,
    buyer_email: email, amount_total: 999, currency: "gbp",
  };
}

export function authorizedOrder(order, user) {
  return Boolean(order && !order.revoked_at && user?.email_confirmed_at &&
    user?.is_anonymous !== true && typeof user?.email === "string" &&
    order.buyer_email === user.email.trim().toLowerCase());
}
