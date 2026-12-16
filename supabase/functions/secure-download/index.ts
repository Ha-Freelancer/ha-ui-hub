import { verifiedOrder, authorizedOrder, BUCKET, ZIP_PATH } from "../_shared/payment.mjs";
import { stripeClient, adminClient, authClient, ordersTable, reply, retrieveSession } from "../_shared/runtime.ts";

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("origin");
  const allowed = Deno.env.get("HA_ALLOWED_ORIGIN");
  if (!allowed || !allowed.startsWith("https://") || origin !== allowed) {
    return reply(403, { error: "Origin not enabled" });
  }
  const cors = {
    "Access-Control-Allow-Origin": allowed,
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "authorization, apikey, content-type",
    "Vary": "Origin",
  };
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
  if (req.method !== "POST") return reply(405, { error: "POST required" }, cors);
  const jwt = req.headers.get("authorization");
  if (!jwt?.startsWith("Bearer ")) return reply(401, { error: "Verification required" }, cors);
  try {
    const { data, error: authError } = await authClient().auth.getUser(jwt.slice(7));
    const user = data.user;
    if (authError || !user?.email_confirmed_at || !user.email || user.is_anonymous) {
      return reply(401, { error: "Verification required" }, cors);
    }
    const db = adminClient();
    const { data: orders, error } = await db.from(ordersTable).select("*")
      .eq("buyer_email", user.email.trim().toLowerCase()).is("revoked_at", null)
      .order("created_at", { ascending: false }).limit(10);
    if (error) throw error;
    const stripe = stripeClient();
    for (const order of orders ?? []) {
      if (!authorizedOrder(order, user)) continue;
      const current = verifiedOrder(await retrieveSession(stripe, order.checkout_session_id));
      if (!current || current.payment_intent_id !== order.payment_intent_id ||
          current.buyer_email !== order.buyer_email) continue;
      // The fixed private path is not chosen by the caller. Previously issued
      // signed links can survive refund until expiry, so keep the TTL short.
      const { data: signed, error: signingError } = await db.storage.from(BUCKET)
        .createSignedUrl(ZIP_PATH, 300, { download: true });
      if (signingError || !signed?.signedUrl) return reply(503, { error: "ZIP not ready" }, cors);
      return reply(200, { url: signed.signedUrl, expires_in: 300 }, cors);
    }
    return reply(404, { error: "No eligible payment" }, cors);
  } catch { return reply(503, { error: "Unable to verify payment" }, cors); }
});
