# Ha UI Hub — live authentication QA (2026-12-30)

## Scope
Live website: https://www.hafreelancer.co.uk/  
Source: [website-v35/dist](../../website-v35/dist/) on `feature/ha-ui-website-v35`.

This report records observed registration, email delivery, OTP verification and password sign-in results. It does not include any live account identifiers, email contents, passwords, OTP values, session tokens, recovery links or private credentials.

## Website source retained
The complete existing website distribution is versioned on this branch, including:
- `index.html`, `style.css`, and local assets
- `account.js` — registration, code verification and password sign-in
- `ha-auth-config.js` — existing client configuration for the current and legacy account flows
- `app.js`, `theme.js`, `icons.js`, `auto-layout.js`, `breakpoints.js`, `grid-system.js`, `sticky-header.js`, and `live-chat.js`
- [Existing browser and account tests](../../website-v35/tests/)

No website source was edited during the live authentication test. This documentation-only commit preserves the existing implementation; it is not a deployment or release.

## Live results

| Check | Result | Evidence |
|---|---|---|
| Public website loads | PASS | Live browser displayed the Ha UI component playground and authentication forms |
| New-project registration | PASS | Auth signup HTTP 200; account record exists |
| Actual email delivery | PASS | Matching confirmation email received in the authorized mailbox |
| Six-digit verification email | PASS | Email has a six-digit code; code and message body excluded |
| Verification redemption | PASS | POST /verify HTTP 200; email confirmed in the authentication record |
| Verification-based session | PASS | OTP login recorded; authenticated GET /user HTTP 200 |
| Test logout | PASS | POST /logout HTTP 204 |
| Separate QA account password sign-in | PASS | POST /token HTTP 200 with password grant |
| Designated new-account password sign-in | PASS (retested) | Live browser showed “Signed in successfully”; POST /token (password grant) returned HTTP 200 after recovery |
| Recovery email request and delivery | PASS | POST /recover HTTP 200; matching recovery message arrived in the authorized inbox |
| Recovery link redemption | PASS | GET /verify HTTP 303 and authenticated GET /user HTTP 200 |
| Password update | PASS | Account owner completed the reset; authenticated PUT /user HTTP 200 and recovery session logout HTTP 204 |
| Authenticated session after password reset | PASS | Fresh password sign-in returned HTTP 200 and authenticated GET /user returned HTTP 200 |
| Legacy account preservation | PASS | Existing account was already verified; no legacy account migration, deletion, password reset, or replacement was performed |

## Resolution and final retest
**Resolved — 8/8 core authentication checks passed.**

The initial password sign-in returned invalid credentials even though registration and email verification had succeeded. The owner requested recovery, received the recovery email, redeemed its link, and securely submitted a new website password. Supabase recorded the account update and recovery-session logout. The fresh browser sign-in using the new password then displayed “Signed in successfully” and the sign-out control; the backend confirmed a successful password grant and authenticated user request.

The core checks were registration, real email delivery, six-digit code verification, email confirmation, password recovery, password update, live password-based sign-in, and authenticated session. The separate QA account test and legacy-account preservation remain documented above. No ongoing password-sign-in blocker was observed in the final retest.

Do not reset a mailbox password, bypass email confirmation, or merge this documentation into main without separate approval.

## Limits
- Registration and verification are confirmed by actual live backend and mailbox evidence; the report does not assert that every operation was completed through the browser UI.
- The successful OTP verification creates an authenticated session; that is distinct from the subsequent password-based sign-in.
- This was a targeted authentication check, not a complete visual, responsive, accessibility, Safari, or security regression run.
- No payment, billing, deployment, workflow or main-branch changes were requested or made by the QA operation.
