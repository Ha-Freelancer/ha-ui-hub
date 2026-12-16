import { test } from "node:test";
import assert from "node:assert/strict";
import { verifiedOrder, authorizedOrder, LINK_ID, PRICE_ID, PRODUCT_ID } from "../../supabase/functions/_shared/payment.mjs";

const paid = () => ({
  id: "cs_test_example", livemode: false, mode: "payment", status: "complete",
  payment_status: "paid", payment_link: LINK_ID, amount_total: 999, currency: "gbp",
  customer_details: {email: " Test@Example.com "},
  line_items: {has_more: false, data: [{
    quantity: 1, price: {id: PRICE_ID, product: PRODUCT_ID}, amount_total: 999, currency: "gbp",
  }]},
  payment_intent: {id:"pi_example", livemode:false, status:"succeeded",
    amount_received:999, currency:"gbp", latest_charge:{livemode:false,paid:true,refunded:false,amount_refunded:0,disputed:false}},
});
test("accepts only valid paid sandbox order, normalizes email", () => {
  assert.deepEqual(verifiedOrder(paid()), {
    checkout_session_id:"cs_test_example",payment_intent_id:"pi_example",buyer_email:"test@example.com",amount_total:999,currency:"gbp",
  });
});
const invalid = {
  "live session": s => s.livemode = true,
  "missing sandbox flag": s => delete s.livemode,
  "live session ID": s => s.id = "cs_live_example",
  "open checkout": s => s.status = "open",
  "unpaid": s => s.payment_status = "unpaid",
  "wrong amount": s => s.amount_total = 100,
  "wrong currency": s => s.currency = "usd",
  "wrong link": s => s.payment_link = "plink_other",
  "wrong price": s => s.line_items.data[0].price.id = "price_other",
  "wrong product": s => s.line_items.data[0].price.product = "prod_other",
  "more items": s => s.line_items.has_more = true,
  "wrong quantity": s => s.line_items.data[0].quantity = 2,
  "missing verified email data": s => s.customer_details = {},
  "payment processing": s => s.payment_intent.status = "processing",
  "partial refund": s => s.payment_intent.latest_charge.amount_refunded = 1,
  "refunded": s => s.payment_intent.latest_charge.refunded = true,
  "disputed": s => s.payment_intent.latest_charge.disputed = true,
  "missing charge": s => s.payment_intent.latest_charge = null,
};
for (const [name, alter] of Object.entries(invalid)) test("rejects " + name, () => {
  const session = paid();
  alter(session);
  assert.equal(verifiedOrder(session), null);
});
test("only confirmed matching email may access the non-revoked order", () => {
  const order = verifiedOrder(paid());
  const user = { email:"TEST@example.com", email_confirmed_at:"2026-12-16" };
  assert.equal(authorizedOrder(order, user), true);
  assert.equal(authorizedOrder(order, { ...user, email:"other@example.com" }), false);
  assert.equal(authorizedOrder(order, { ...user, email_confirmed_at:null }), false);
  assert.equal(authorizedOrder(order, { ...user, is_anonymous:true }), false);
  assert.equal(authorizedOrder({ ...order, revoked_at:"2026-12-16" }, user), false);
  assert.equal(authorizedOrder(null, user), false);
});
