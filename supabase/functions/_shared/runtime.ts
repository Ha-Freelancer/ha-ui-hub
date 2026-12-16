import Stripe from "npm:stripe@23.2.0";
import { createClient } from "npm:@supabase/supabase-js@2.95.0";

export const ordersTable = "ha_ui_sandbox_orders";
const get = (name: string) => {
  const value = Deno.env.get(name);
  if (!value) throw new Error("Service configuration missing");
  return value;
};
export function stripeClient() {
  const key = get("HA_STRIPE_TEST_KEY");
  if (!key.startsWith("rk_test_")) throw new Error("Sandbox restricted key required");
  return new Stripe(key, { apiVersion: "2026-11-18.endive" });
}
export function adminClient() {
  // Built-in server credential; never returned or sent to the browser.
  const keys = Deno.env.get("SUPABASE_SECRET_KEYS");
  const key = keys ? JSON.parse(keys).default : get("SUPABASE_SERVICE_ROLE_KEY");
  if (!key) throw new Error("Service configuration missing");
  return createClient(get("SUPABASE_URL"), key, { auth: { persistSession: false, autoRefreshToken: false } });
}
export function authClient() {
  const keys = Deno.env.get("SUPABASE_PUBLISHABLE_KEYS");
  const key = keys ? JSON.parse(keys).default : get("SUPABASE_ANON_KEY");
  if (!key) throw new Error("Service configuration missing");
  return createClient(get("SUPABASE_URL"), key, { auth: { persistSession: false, autoRefreshToken: false } });
}
export function reply(status: number, payload: unknown, extra: Record<string,string> = {}) {
  return new Response(JSON.stringify(payload), {
    status, headers: { "Content-Type": "application/json", "Cache-Control": "no-store", ...extra },
  });
}
export async function retrieveSession(stripe: Stripe, id: string) {
  return stripe.checkout.sessions.retrieve(id, {
    expand: ["line_items", "payment_intent.latest_charge"],
  });
}
