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
| Designated new-account password sign-in | FAIL | Browser retest using the correct Ha UI account type returned invalid credentials |
| Legacy account preservation | PASS | Existing account was already verified; no legacy account migration, deletion, password reset, or replacement was performed |

## Outstanding
Password-based sign-in remains unresolved for the designated newly verified account. The separate authorized QA account passed password authentication, so the unsuccessful sign-in does not establish a service-wide outage. The designated account owner should use the correct website password or the website's approved recovery flow if needed. Do not reset a mailbox password, bypass email confirmation, or merge this documentation into main until separately approved.

## Limits
- Registration and verification are confirmed by actual live backend and mailbox evidence; the report does not assert that every operation was completed through the browser UI.
- The successful OTP verification creates an authenticated session; that is distinct from the subsequent password-based sign-in.
- This was a targeted authentication check, not a complete visual, responsive, accessibility, Safari, or security regression run.
- No payment, billing, deployment, workflow or main-branch changes were requested or made by the QA operation.
