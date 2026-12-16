# Ha Ui Hub

A native SwiftUI companion to the Ha Freelance design system. The app includes a typography specimen picker, an interactive shadow demo, a palette with copyable hex values, and searchable essays. The Home screen also opens a bundled Studio webpage with interactive type, colour, and shadow demos. All content is available offline.

## Run in Xcode

Open `HaUIHub.xcodeproj` in Xcode 16 or later, select the **HaUIHub** scheme and an iPhone or iPad simulator, then press **⌘R**. The app targets iOS 17 and iPadOS 17 or later. For a physical device, select your development team in **Signing & Capabilities**.

To build for the simulator from a Mac terminal:

```sh
xcodebuild -project HaUIHub.xcodeproj -scheme HaUIHub \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## Open the studio webpage in a browser

Open `HaUIHub/StudioWeb/index.html`, or serve `HaUIHub/StudioWeb` with a static web server. The same HTML, CSS, and JavaScript are bundled into the app and displayed by its SwiftUI WebKit view.

Open the **Typography** tab in the app or `HaUIHub/StudioWeb/typography.html` in a browser to compare IBM Plex Sans and Apple’s system font. Use **Show actual size** to see the 51 rem bold title, 30 rem bold header, and 21 rem regular body specimens. SwiftUI uses a 16-point reference for one rem. The webpage uses the browser’s root font size. IBM Plex Sans Regular and Bold are bundled for offline use under the [SIL Open Font License](HaUIHub/StudioWeb/fonts/OFL.txt).

The title, main header, and body use line-height multipliers of 1.1, 1.15, and 1.55. The SwiftUI view measures its Auto Layout label at the available width so wrapped text can grow vertically. It uses the font’s natural line height when that is taller than the requested value.

Open **Components Library** from Home, or open `HaUIHub/StudioWeb/components.html` in a browser. The library includes button variants, form fields, navigation, status cards, and chat. Account actions and chat messages stay in the demo.

Open **Sign up** or **Sign in** from Home. The matching webpages are `HaUIHub/StudioWeb/signup.html` and `HaUIHub/StudioWeb/signin.html`. Both forms validate sample details locally and display field errors before showing completion feedback.

Open **Plans** from Home or `HaUIHub/StudioWeb/plans.html` in a browser. The Free Trial contains an offline HTML example. Pro includes an HTML example, Tailwind CSS source and compiled output, and JavaScript. Max includes the studio’s SwiftUI and website sources, design tokens, and both starter kits. The Buy buttons open a demo review, and no payment is collected.

Below the plan cards, the payment demo shows Apple Pay, Google Pay, PayPal, Online banking, and Bank card. The card form uses a masked CVV with a visibility toggle. The online banking form uses an account number and sort code. The forms validate sample details locally and clear the fields after the preview.

Open **Design Patterns** from Home or the Components Library, or open `HaUIHub/StudioWeb/patterns.html` in a browser. Explore 24 card variants, a focused error-card gallery, fictional image and avatar cards, spacing controls, four grid styles, 31 device viewport presets, and seven shadow or glass treatments. Device values are reference viewports, and the breakpoint ranges are studio design tokens. Native Liquid Glass requires iOS 26 and a supporting Xcode SDK. Older app builds use SwiftUI material, and the webpage uses CSS backdrop blur.

Open **Icons & Emoji** from Home or the Components Library, or open `HaUIHub/StudioWeb/icons.html` in a browser. The catalogue contains 24,000 icons, including 53 social and messaging logos, plus 3,953 Unicode Emoji 17.0 entries. The screen shows a loading indicator while the catalogue opens. Use the category picker to browse Fluent UI, Material Symbols, or the original interface categories. Selecting an emoji copies its sequence. Selecting an icon copies its name. The device’s emoji font determines how glyphs appear.

The shared artwork and data are bundled under `HaUIHub/StudioWeb/icon-assets`. The sources are [Lucide 1.8.0](https://lucide.dev/), [Simple Icons 11.15.0](https://simpleicons.org/), [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons), [Material Symbols](https://fonts.google.com/icons), and [Unicode Emoji 17.0](https://www.unicode.org/Public/17.0.0/emoji/emoji-test.txt). The Fluent UI and Material Symbols selections come from Iconify’s pinned 1.2.0 datasets, rasterized into shared sheets. The licenses are included in that folder.

## Run the design toolchain

The **Design Toolchain** section on Home lets you choose a colour pair, preview a SwiftUI button, check normal-text contrast, and export colour and typography tokens as Design Tokens Community Group JSON. Open **Living documentation** for the Studio webpage and articles.

To check the recommended colour pairs and export tokens from a terminal on macOS or Linux, run these commands from the project folder with Swift 6 installed.

```sh
swiftc HaUIHub/StudioContent.swift HaUIHub/DesignToolchain.swift \
  Tools/DesignSystemCheck.swift -o /tmp/ha-design-system-check
/tmp/ha-design-system-check HaUIHub/StudioContent.json ha-design-tokens.json
```

The command checks each swatch’s recommended text colour against the WCAG AA threshold of 4.5:1 for normal text. It writes the export when every pair passes.

## Publish a blog post

Edit the `posts` array in `HaUIHub/StudioContent.json`. Use a unique `slug` and fill in `title`, `excerpt`, `category`, `tags`, and `read`. Add `author` and `date` when known. Set `featured` to show the post on Home. Use a studio `cover` motif such as `editorial`, `tokens`, or `type`. The app renders these as decorative 16:9 covers.

To map a CMS template to the SwiftUI reader, export each entry as a post with a `blocks` array in reading order. Map paragraphs, section headings, callouts, pull quotes, and code to `p`, `h2`, `note`, `quote`, and `code` blocks with a `text` field. Map feature lists and checklists to `benefits` and `steps` blocks with `items` containing `title` and `text`. Use `link` with `text` and `url` for references. The app applies the studio type and colour tokens to these fields.

Write section headings in sentence case, keep body copy direct, and use link text that names the destination. Give informative media a caption and describe its purpose in alt text when preparing the CMS or web version.

## Source

The original [Ha Ui Hub repository](https://github.com/Ha-Freelancer/ha-ui-hub) introduced the UI and UX hub. Its companion [Ha Freelance design system](https://github.com/Ha-Freelancer/Ha-freelance-as-design-system-) supplies the palette, type roles, shadow rules, and articles. The native specimens use SF Pro, the Apple-platform typeface named in the design system.

## Stripe sandbox — £9.99 Starter Design System

This branch introduces a **sandbox-only** Starter product card using the existing Stripe test Payment Link. HTTPS web browsers show the Starter card; bundled offline StudioWeb continues to show the previous design demos. Existing Pro and Max are free-access demo samples, not actual paid products. The Starter ZIP must never be added to the public repository, app bundle, or public storage.

### Setup (no Codespaces needed)

1. Use the approved Supabase project and apply `supabase/schema/ha-ui-sandbox.sql` once. Check row-level security and verify the private bucket before upload.
2. Deploy `stripe-webhook` and `secure-download` Edge Functions with their shared dependencies. Their gateway JWT setting is disabled intentionally: the first verifies Stripe's raw-body webhook signature, the second checks a Supabase Auth token via getUser.
3. In Stripe sandbox Dashboard create a restricted **test** API key (`rk_test_` prefix), with read access to Checkout Sessions, Payment Intents and Charges. In Supabase Edge Function secrets set `HA_STRIPE_TEST_KEY` directly. Do not paste keys into chat or source.
4. In Stripe sandbox Workbench create a webhook endpoint for the deployed stripe-webhook URL. Select `checkout.session.completed`, `checkout.session.async_payment_succeeded`, `checkout.session.async_payment_failed`, `charge.refunded` and `charge.dispute.created`. Store the endpoint signing secret directly in Supabase as `HA_STRIPE_WEBHOOK_SECRET`. Confirm delivery succeeds with a new test purchase before proceeding.
5. Upload the finished file `ha-ui-starter-design-system.zip` to the **private** `ha-ui-starter-private` bucket; do not grant public object policies.
6. Host StudioWeb over HTTPS. Configure Supabase Authentication's email template to send its six-digit token (email OTP rather than the default magic link); set the correct Site URL and permitted redirects. Set `HA_ALLOWED_ORIGIN` to that exact HTTPS origin, then set `siteOrigin` and `downloadsEnabled: true` in the public `checkout-config.js` only after all dependencies work.
7. Edit the existing **sandbox** Payment Link after-payment setting to redirect to the hosted `success.html` (optionally append the Checkout Session placeholder for correlation; the page does not trust it). No live keys, live links, or real cards. Until hosting is confirmed, leave Stripe's existing hosted confirmation enabled.
8. On iPhone Safari use the Stripe sandbox test card 4242 4242 4242 4242, a future expiry and any three-digit CVC; return to Ha UI Hub, verify your checkout email, and download via the five-minute signed URL. Try another email; no download should be authorised. Also test a declined card, delayed payment, forged webhook, duplicate webhook, refund, and expired URL.

The webhook records only a completed, paid GBP 999 session, one exact Stripe Price and Product, a successful PaymentIntent and unrefunded/undisputed charge. The download function checks the logged-in verified email and gets fresh Stripe state before signing the fixed private object for five minutes. Duplicate deliveries do not create another entitlement. Refunds/disputes block new links; previously issued links may remain valid until expiry. Existing historical purchases are not automatically backfilled.

`node --test Tools/tests/stripe-sandbox.test.mjs` runs the payment and ownership guard tests. Deploy and verify the actual Edge Functions, Auth OTP and private file separately before enabling delivery.
