# HavenKey design audit

Date: 23 Dec 2026
Source: Stitch project "HavenKey Design System" (eight screens plus the design-system board)
Scope: review only. No design was changed and no screen was created.

## Summary

The foundation is good. The screens look calm, professional and specific to Kerala property management, and they share one set of tokens and components. Nothing on them reads as an AI product.

Fix these before building:

1. **The country list leaves out much of the Gulf.** Registration offers eight countries, without Qatar, Kuwait, Oman or Bahrain, and has no "Other".
2. **No error, loading or success states are designed** for Login or Registration, although the design system has the parts for them.
3. **Field and checkbox borders are too faint.** Contrast is 1.25:1 and 1.52:1; the accessibility minimum is 3:1.
4. **The screens break the design system's own writing rule.** It asks for sentence case; most headings, labels and buttons use title case.
5. **Google sign-up skips country and terms consent.** No screen collects them afterwards.

## What was reviewed

All eight previews loaded. None was blank.

| Screen | Preview | Markup read |
|---|---|---|
| Splash, mobile | Loaded | Full |
| Splash, desktop | Loaded | Main content and footer; not the top bar |
| Welcome, mobile | Loaded | Buttons and footer |
| Welcome, desktop | Loaded | Buttons, footer and right panel |
| Login, mobile | Loaded | Not read |
| Login, desktop | Loaded | Nearly full |
| Registration, mobile | Loaded | Most of the form |
| Registration, desktop | Loaded | Not read |

Where markup was not read, findings come from the rendered preview, and sizes marked "about" are measured from it. Hover, focus and keyboard behaviour were not tested. Artboards are about 390 x 884 (mobile) and 1280 x 1024 (desktop).

Priority: **High** = fix before building. **Medium** = fix during the build. **Low** = polish.

---

## 1. Screen-by-screen findings

### Splash, mobile

Works well: solid navy, a clear logo, name and tagline, and strong contrast (white on navy is 11.1:1).

| Priority | Finding | Recommendation |
|---|---|---|
| Medium | The spinner's moving arc is white on a pale blue ring (1.30:1), so it looks like a still circle. | Make the ring much fainter so the arc stands out. |
| Medium | No slow-connection or failed-start state. | Design one with a short message and "Try again". |
| Low | The spinner has no visible text; desktop has it. | Show a message only if loading runs long. |

### Splash, desktop

Works well: same identity, scaled up properly, with a status message.

| Priority | Finding | Recommendation |
|---|---|---|
| Medium | A full-page splash delays web visitors, who expect content straight away. | Use it only while a signed-in workspace loads, not before Welcome or Login. |
| Low | Four separate text areas compete with the logo. | Drop the top bar or the footer. |
| Low | The footer divider barely shows on navy (1.58:1). | Lighten or remove it. |

### Welcome, mobile

Works well: clear headline, an authentic Kerala home, an obvious primary action, and full-width 44 px buttons.

| Priority | Finding | Recommendation |
|---|---|---|
| Medium | The trust content from desktop is missing: local oversight, cities covered, inspections and owner reporting. | Add one or two short proof lines under the description. |
| Medium | "Get Started" does not say what happens next, and Login calls the same step "Create Account". | Use "Create account" throughout. |
| Low | Large gaps above the image and below the buttons make the content float. | Enlarge the image or anchor the buttons near the bottom. |

### Welcome, desktop

Works well: the strongest screen. The split layout is confident and the right panel gives real reasons to trust the service.

| Priority | Finding | Recommendation |
|---|---|---|
| Medium | No help, contact or legal links. Owners abroad will look for these before trusting a service with a property. | Add a small top-right group: Services, Contact, Sign in. |
| Medium | The photo is a fixed 384 px high, leaving large navy bands above and below. | Let it fill more of the panel. |
| Low | Buttons look small beside the 40 px headline. | Consider a larger button size for this page. |
| Low | "Stewardship" appears here and nowhere else. | Use "property management". |

### Login, mobile

Works well: short, familiar form with visible labels, show/hide password, and "Forgot Password?" where people look for it.

| Priority | Finding | Recommendation |
|---|---|---|
| High | No design for a wrong password, invalid email, locked account, lost connection or signing-in state. | Design them with the existing Alert, Input and Button states. |
| High | Field borders are very faint (1.25:1). | Darken to at least 3:1. |
| Medium | No back route to Welcome. | Add a back control, or make the logo a link. |
| Medium | Google is the only third-party sign-in. Apple's App Store rules generally require an equivalent privacy-focused option alongside it. | Plan for "Sign in with Apple" on iOS. |
| Low | The form sits mid-screen, so the keyboard may push or cover it. | Align to the top and test with the keyboard open. |

### Login, desktop

Works well: a focused 448 px card on a light canvas, with correct password-manager hints in the markup.

| Priority | Finding | Recommendation |
|---|---|---|
| High | Same missing states and faint borders as mobile. | As above. |
| Medium | The show/hide password button is 32 x 32 px. | Enlarge the clickable area to 44 px, 48 px on Android. |
| Low | The brand panel and photography from Welcome disappear, so the page feels generic. | Consider reusing the navy panel beside the form. |

### Registration, mobile

Works well: logical order, clear labels, full-width fields, and everything fits on one screen.

| Priority | Finding | Recommendation |
|---|---|---|
| High | Only eight countries: UAE, US, UK, Saudi Arabia, Singapore, Canada, Australia, India. | Use a full searchable list with common NRI countries first. |
| High | No password rules shown, and no mismatch or email-already-used errors. | Show the rules under the field and design the errors. |
| High | Google sign-up collects neither country nor terms consent. | Add a "Complete your profile" step. |
| Medium | No phone number, though inspections and maintenance are likely to need one. | Collect it with a country code here or in the next step. |
| Medium | "Terms of Service" and "Privacy Policy" are marked only by a darker colour (2.33:1 against nearby text). | Underline them. |
| Medium | The terms row is about 20 px tall, and its links sit inside the checkbox label. | Give it a 44 px target and separate the links. |
| Medium | "Select your country" uses the dark filled-in colour, so it looks already answered. | Use the placeholder colour. |
| Low | No explanation of why country is needed. | Add short helper text. |
| Low | Confirm Password adds effort when the password can be shown. | Consider removing it. |

### Registration, desktop

Works well: the paired password fields save height, and the card matches Login.

| Priority | Finding | Recommendation |
|---|---|---|
| High | Same country, validation, border and Google gaps as mobile. | As above. |
| Medium | Side-by-side password fields leave little room for rules or errors. | Stack them, or put messages across the full width. |
| Low | This card is about 512 px wide; Login is 448 px, so the layout jumps between them. | Use one width. |

---

## 2. Mobile vs desktop differences

| Area | Mobile | Desktop | Verdict |
|---|---|---|---|
| Splash logo and name | 64 px tile, 32 px name | 80 px tile, 40 px name | Good scaling |
| Splash loading | Spinner at the bottom, no text | Spinner under the tagline, with text | Align |
| Welcome layout | Single column | Two-column split | Good |
| Welcome trust content | Missing | Cities, oversight, reporting | Add to mobile |
| Welcome buttons | Full width, stacked | Fit to text, side by side | Good |
| Login and Registration surface | White, no card | White card on grey canvas | Good |
| Form heading | 24 px | 24 px | Fine |
| Password fields | Stacked | Side by side | Stack both |
| Password placeholder | "Create a password" | "Create password" | Align |
| Header text | "Kerala, India" | "NRI Property Portal • Kerala" | Align |
| Footer on form pages | Account link only | Tagline and company name | Add legal links to both |

There is no tablet design. The desktop split needs a defined breakpoint; about 1024 px is a sensible start.

---

## 3. Design consistency

### Issues

| Priority | Issue | Detail |
|---|---|---|
| High | Capitalisation | The design system requires sentence case. "Create Your Account", "Full Name", "Sign In" and "Forgot Password?" break it. Login says "Email address"; Registration says "Email Address". |
| High | Border contrast | Fields use #E2E6EC (1.25:1 on white) and checkboxes #CBD2DC (1.52:1). Keep these for dividers and add a darker input-border token. |
| Medium | Company description | Several versions: "Kerala Property Management", "NRI Property Portal", "NRI Property Management", "Residential & Commercial Stewardship", "HavenKey Property Management". Choose one. |
| Medium | Logo | Screens use a house-and-keyhole mark; the design-system board shows a four-colour circle, possibly a Stitch placeholder. Confirm the house mark as official. |
| Medium | Logo position | About 64 px from the left on Welcome desktop, about 128 px on Login and Registration, so it jumps. |
| Medium | Duplicate tokens | `navy-blue` equals `primary`, `secondary-blue` equals `secondary`, `border` equals `outline-variant`, `background` equals `surface-canvas`. Keep one of each. |
| Low | Two secondary greys | #687386 and #5C5E66. The first falls just short on the grey canvas (4.43:1, needs 4.5:1); use it on white only. |
| Low | Input text is 14 px | iPhone browsers zoom in on fields under 16 px. Use 16 px for mobile web inputs. |

### Patterns to keep

- **Colour:** navy #243B64, blue #365A89, pale blue #D9E3F0, canvas #F5F6F8, white surfaces, text #202938.
- **Type:** Inter throughout, 12 px to 40 px, weights 400 to 700.
- **Spacing:** 4, 8, 12, 16, 24, 32 and 48 px.
- **Corners:** 8 px on controls, 12 px on cards and images.
- **Motion:** 150 ms state changes, 220 ms entrances. Restrained and appropriate.
- **Style rules:** no gradients, glass effects, neon or AI-style illustration. All eight screens comply.

### Reusable components

| Component | In design system | Used on screens |
|---|---|---|
| Button: primary, secondary, loading, disabled | Yes | Primary and secondary only |
| Input: text, icon, password, validation | Yes | Default state only |
| Select: native, custom, error | Yes | Native default only |
| Checkbox | Yes | Default state only |
| Loading: linear, circular, meter | Yes | Circular |
| Alert, Card, Radio, Tabs (including mobile and sidebar navigation) | Yes | Not yet |
| Brand header, auth card, "OR" divider, Google button, page footer | **No** | Repeated by hand; add them |

Also missing from the board, and needed for the next screens: dialog, toast, one-time-code input, phone input, date picker, data table, file upload, empty state, loading skeleton and avatar.

---

## 4. Missing screens and recommended next screens

The product screens below are inferred from the design system's examples (rent, inspections, documents, property tax). Confirm them against your actual feature list.

**First: finish account access**

1. Login and Registration states: error, loading, offline
2. Forgot password, then "Check your email"
3. Set a new password, with an expired-link state
4. Verify your email
5. Complete your profile (country, phone, consent), also used after Google sign-up
6. Terms of Service and Privacy Policy

**Second: core product**

7. App navigation: bottom bar on mobile, sidebar on desktop
8. Owner dashboard, including the empty first-time version
9. Add property
10. Property list and property detail

**Third: ongoing management**

11. Inspections: schedule and report with photos
12. Maintenance requests
13. Rent and payments
14. Documents
15. Notifications
16. Profile, security and settings

**Recommended next screen:** Forgot password, because Login already links to it. Then the owner dashboard, which will test whether the design system holds up with real data.

---

## 5. Recommended implementation sequence

**Decide first:** is "Web" a Flutter Web build or a separate web app? I recommend a separate web app sharing the same tokens and API. Welcome benefits from fast loading and search visibility, where Flutter Web is weaker. If one codebase matters more, Flutter Web can still serve the signed-in area.

| Step | Shared | Flutter | Web |
|---|---|---|---|
| 1. Settle the design | Fix the High items; confirm logo, company description and sentence case | | |
| 2. Tokens | One token file as the single source | `ThemeData` plus a `ThemeExtension` | CSS variables or Tailwind theme |
| 3. Assets | Logo SVG, licensed villa photo, Inter font files | Bundle them; set the native launch screen | Self-host and optimise |
| 4. Components | Same names and states on both | Button, input, select, checkbox, alert, spinner, header | Same set, plus auth card and footer |
| 5. Welcome and Login | Agree the sign-in API and error codes | Build with all states | Build with all states |
| 6. Registration | Password rules, country list, consent record | Build with phone and country pickers | Build with inline validation |
| 7. Recovery and verification | Email templates and links | App links that open the right screen | Matching web pages |
| 8. Splash and session | Session rules | Native launch screen, then session check | Workspace loading only |
| 9. App navigation and dashboard | Property data model | Bottom navigation | Sidebar |

At each step, check contrast, keyboard and screen-reader use, larger text sizes, and small phones (360 px wide).

**Do not ship the Stitch code as it is.** It loads Tailwind from a development CDN, links the villa photo from a Google-hosted address, and handles password visibility with inline scripts. Treat it as a visual reference.

---

## Decisions needed

1. Is the house-and-keyhole mark the official logo?
2. Which one-line company description should be used everywhere?
3. Is Web a separate app or Flutter Web?
4. Who else signs in besides owners, such as tenants, caretakers or field officers? This affects registration and navigation.
