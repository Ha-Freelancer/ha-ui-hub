// Public client configuration only; never put Stripe or Supabase server keys here.
// The deployment owner must set the verified HTTPS origin and enable downloads
// only after the webhook, Auth OTP email template and private ZIP are ready.
window.HA_CHECKOUT = Object.freeze({
  supabaseUrl: "https://acqhgdnzzjnhqupvdbad.supabase.co",
  publishableKey: "sb_publishable_f08TU7nAgJQtqvgK7N_rLA_7kv3jPb-",
  siteOrigin: "",
  downloadsEnabled: false,
});
