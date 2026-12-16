import Stripe from "npm:stripe@23.2.0";
import { verifiedOrder } from "../_shared/payment.mjs";
import { stripeClient, adminClient, ordersTable, reply, retrieveSession } from "../_shared/runtime.ts";

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return reply(405, { error: "POST required" });
  const signature = req.headers.get("stripe-signature");
  if (!signature) return reply(400, { error: "Missing signature" });
  const secret = Deno.env.get("HA_STRIPE_WEBHOOK_SECRET");
  if (!secret?.startsWith("whsec_")) return reply(503, { error: "Webhook not configured" });
  let stripe;
  try { stripe = stripeClient(); }
  catch { return reply(503, { error: "Sandbox not configured" }); }
  let event;
  try {
    event = await stripe.webhooks.constructEventAsync(
      await req.text(), signature, secret, 300, Stripe.createSubtleCryptoProvider(),
    );
  } catch { return reply(400, { error: "Invalid signature" }); }
  if (event.livemode !== false) return reply(400, { error: "Sandbox events only" });

  try {
    const db = adminClient();
    if (event.type === "checkout.session.completed" || event.type === "checkout.session.async_payment_succeeded") {
      // Fetch current Stripe state rather than trusting an older delivery or URL.
      const session = await retrieveSession(stripe, event.data.object.id);
      const order = verifiedOrder(session);
      if (order) {
        const { error } = await db.from(ordersTable).upsert(order, {
          onConflict: "checkout_session_id", ignoreDuplicates: true,
        });
        if (error) throw error; // Retried by Stripe; duplicate sessions cannot grant twice.
      }
    } else if (event.type === "charge.refunded" || event.type === "charge.dispute.created") {
      const object = event.data.object as { payment_intent?: string | {id: string} };
      const paymentIntent = typeof object.payment_intent === "string" ? object.payment_intent : object.payment_intent?.id;
      if (paymentIntent) {
        const { error } = await db.from(ordersTable).update({ revoked_at: new Date().toISOString() })
          .eq("payment_intent_id", paymentIntent).is("revoked_at", null);
        if (error) throw error;
      }
    }
    // Delayed failures and unpaid events never create an order.
    return reply(200, { received: true });
  } catch { return reply(500, { error: "Retry delivery" }); }
});
