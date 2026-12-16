# Real email verification

The new `HaUIHub/StudioWeb/verify-email.html` page requests a passwordless email link from the connected Supabase Auth project. It validates the returned access token against the Auth server, checks `email_confirmed_at`, and only then displays the requested success message. It doesn't retain a session or grant access to protected pages. Existing sign-up/sign-in forms are still labelled offline demos.

## Required deployment configuration (not yet completed)

1. Publish the `HaUIHub/StudioWeb` directory over HTTPS, preserving relative asset URLs. The expected project Pages address is `https://ha-freelancer.github.io/ha-ui-hub/`.
2. In Supabase Authentication URL Configuration, add the exact callback URL `https://ha-freelancer.github.io/ha-ui-hub/verify-email.html`. Confirm the email sign-in provider is enabled and its templates send a magic link, not just a code. Use the implicit email-link flow for this client-only callback.
3. Configure a production SMTP provider with authenticated sender domain. Supabase's default service is limited to pre-authorized team-member emails and is not suitable for production. Set appropriate rate limits and abuse protection before public rollout.
4. Verify the callback is live before sending a real email. Request a link on the published page, check the recipient's inbox, click it, and confirm the success UI. Check expired, invalid and missing token states, duplicate requests, and unauthorized origins. Do not click the recipient's verification link on their behalf.

The client key is publishable; no SMTP credentials or service-role keys belong in HTML or JavaScript. Public GitHub Pages does not provide a protected download system. The current website contains downloadable paid demo assets and should be reviewed before public commercial launch.

This feature does not implement persistent sign-in, authorization to paid content, or native SwiftUI authentication. The existing app remains unchanged.

Run the mocked regression checks with `node Tools/verify-email.test.cjs`. These validate UI logic, not live email delivery.
