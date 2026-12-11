# CODEX CONTEXT — ERPLY Client Signature

## 1. Project summary

This project implements graphical customer signatures for ERPLY WAYBILL documents (`Saateleht`).

The company currently uses the existing / old ERPLY Brazil POS application in production. We are **not migrating to the new Flax POS for now**, because the new POS is not yet mature enough for production use in this business.

Instead, the solution should keep the current POS unchanged and launch a separate **GoERP Full Application** from a custom POS button.

The whole signing workflow should stay inside the ERPLY ecosystem as much as possible.

Target high-level flow:

```text
Existing ERPLY POS
    ↓
Custom POS button
    ↓
GoERP Full Application: "Client Signature"
    ↓
Find/select WAYBILL
    ↓
Preview document
    ↓
Send to customer display / signature screen
    ↓
Customer draws graphical signature
    ↓
Store signature in ERPLY KVS
    ↓
Link signature to WAYBILL via custom attributes
    ↓
ERPLY document template renders graphical signature on the WAYBILL
```

This is a **graphical handwritten signature**, not Smart-ID, Mobile-ID, ID-card, digital signature, qualified electronic signature, or eIDAS signing.

The final printed/generated WAYBILL must visibly contain the graphical signature.

---

## 2. Current architectural decisions

### Keep the old ERPLY POS

Do not build the solution around Flax POS.

The existing ERPLY POS remains the cashier application.

A custom button in the existing POS will open the GoERP Client Signature application.

The custom POS button is currently the integration entry point.

Do not depend on undocumented internal Brazil POS state such as:

- `localStorage` REDUX keys
- internal Redux state
- encrypted `REDUX-userData`
- DOM scraping
- CSS selectors
- reverse-engineered POS internals

These may be useful for investigation only, but they must not become a production dependency.

---

## 3. GoERP application

A separate GoERP **Full Application** already exists:

```text
Application name:
Client Signature
```

Application UUID seen in export:

```text
4b573e80-1123-4b1f-b6d3-29f380b61e3b
```

Current exported structure:

```text
application.json

client-signature-main-page/
├── template.json
└── content.gohtml
```

Current page content is only a minimal test:

```html
<h1>Client Signature</h1>
<p>Application is running.</p>
```

The project is currently developed mainly through the **GoERP web editor**.

Do not assume that a local GoERP binary/tooling workflow is available. At the moment, no usable local development binary has been found in the current public GoERP documentation.

PyCharm + Codex may be used for:

- reviewing exported application files;
- preparing Go template / HTML / CSS / JavaScript;
- keeping Git history;
- designing Dynamic API configuration;
- generating snippets to paste into the GoERP web editor.

The GoERP web editor remains the authoritative place for:

- creating templates;
- editing template settings;
- configuring Dynamic API requests;
- configuring KVS API calls;
- configuring routing;
- GoERP-specific template settings;
- testing via Preview;
- saving/deploying the active application.

Do not invent undocumented `template.json` fields.

When a Dynamic API structure is unknown, prefer:
1. configure it once in GoERP editor;
2. export the application;
3. inspect the generated `template.json`;
4. then reproduce that structure safely.

---

## 4. Technology model

This is **not a conventional standalone Go backend project**.

GoERP uses:

- Go HTML templates (`*.gohtml`);
- HTML;
- CSS;
- JavaScript;
- Dynamic API configuration;
- GoERP data sources;
- GoERP Session / Parameters;
- GoERP application/template configuration.

Do not rewrite the project as:

- React SPA;
- Node.js backend;
- AWS Lambda;
- API Gateway;
- DynamoDB;
- PostgreSQL;
- external authentication service;

unless explicitly requested later.

The current goal is to keep the solution inside ERPLY / GoERP.

---

## 5. Main business flow

### Cashier flow

Expected UX:

```text
Cashier in old ERPLY POS
    ↓
Clicks custom button:
"Client Signature" / "Sign Waybill"
    ↓
GoERP Client Signature app opens
    ↓
App identifies or asks cashier to select customer/document
    ↓
Shows recent WAYBILL documents
    ↓
Cashier opens selected WAYBILL
    ↓
Document preview is shown
    ↓
Cashier clicks:
"Send for signature"
    ↓
Customer-facing signature screen receives the document
    ↓
Customer signs
    ↓
Cashier sees success / signed status
```

If the old POS cannot provide `invoiceId`, this is **not a blocker**.

The GoERP application can query ERPLY and locate relevant documents itself.

Possible fallback UX:

```text
Open Client Signature
    ↓
Search/select customer
    ↓
Show recent WAYBILLs
    ↓
Cashier selects correct document
```

Do not silently assume "latest WAYBILL" if several documents may exist.

Prefer an explicit list unless the correct document can be identified reliably.

---

## 6. ERPLY document type

The target document is:

```text
Saateleht
```

ERPLY API document type:

```text
WAYBILL
```

Technical identity:

```text
invoiceID
```

Use `invoiceID` as the stable technical identifier.

Do not use document number as the primary technical key.

---

## 7. ERPLY API usage

The GoERP application should use ERPLY APIs through **GoERP Dynamic API** where possible.

Likely relevant APIs/data sources visible in GoERP editor include:

```text
ErplyApi
KvsApi
CDNApi
PointOfSaleApi
InventoryApi
InventoryDocumentApi
InventoryDocumentsApi
CRMApi
CustomApi
...
```

For sales documents, the likely legacy ERPLY API operations include:

```text
getSalesDocuments
saveSalesDocument
```

The exact Dynamic API configuration must be verified from the GoERP editor / generated export before hardcoding anything.

Potential application operations:

```text
list customer WAYBILL documents
get one WAYBILL by invoiceID
read document custom attributes
write signature custom attributes
obtain document printout / preview
```

Do not expose ERPLY secrets to browser JavaScript.

Prefer GoERP server-side/Dynamic API mechanisms.

---

## 8. Customer / document discovery

The original idea was to get POS runtime context such as:

```text
customerId
invoiceId
employeeId
pointOfSaleId
warehouseId
```

The public old POS documentation did not provide a reliable supported way to access all of this.

Therefore the application must support operation **without direct POS context**.

Preferred hierarchy:

### Best case

Custom button can pass:

```text
invoiceId
```

Then:

```text
invoiceId
    ↓
GoERP app
    ↓
getSalesDocuments
    ↓
WAYBILL + customer + related context
```

### Acceptable fallback

If only customer context is available:

```text
customerId
    ↓
recent WAYBILL list
```

### Full fallback

If no useful context can be passed:

```text
Open app
    ↓
customer search
    ↓
recent WAYBILL list
    ↓
select document
```

The application must remain usable in the full fallback scenario.

---

## 9. Signature type

The application captures a **graphical handwritten signature**.

Requirements:

- touchscreen / mouse / stylus input;
- signature canvas;
- clear/reset action;
- sign/confirm action;
- reject empty signature;
- avoid accidental double submit;
- preferably crop transparent whitespace around the signature;
- normalize image dimensions;
- store only what is needed.

This is not a biometric signature system.

Do not collect:

- pen pressure;
- velocity;
- device fingerprinting;
- biometric signature analysis;

unless explicitly requested later.

---

## 10. Signature storage: ERPLY KVS

The current preferred storage for the graphical signature is **ERPLY Key-Value Storage API (KVS)**.

Do not use ERPLY CDN for signatures as the primary approach, because CDN assets are publicly accessible / inappropriate for sensitive signature images.

KVS dynamic customizable entities support large text fields.

Important observed limits from KVS documentation:

```text
s1–s5   : up to 255 chars each, indexed
s6–s18  : up to 65,535 chars each
s19     : up to 16 MB
s20     : large text field
j1      : JSON object / array
i1–i15  : signed integer fields
i1–i3   : indexed
b1–b5   : boolean, indexed
```

`s19` is a strong candidate for storing base64-encoded signature image data.

Important behavior:

```text
s19 values above the limit may be truncated instead of rejected
```

Therefore the application must enforce its own maximum size before saving.

Suggested application maximum:

```text
MAX_SIGNATURE_BASE64_SIZE <= 500 KB
```

A normal signature should be far smaller.

Store the base64 payload **without** the data URL prefix.

Prefer:

```text
mimeType = image/png
signatureData = iVBORw0...
```

instead of:

```text
data:image/png;base64,iVBORw0...
```

---

## 11. Proposed KVS signature entity

A KVS dynamic entity may represent one signature.

Suggested logical model:

```text
i1  = invoiceId
s1  = SIGNED
s2  = image/png
s3  = SHA-256 of signature payload
s19 = base64 signature image
i2  = signedAt timestamp
i3  = employeeId if reliably available
```

Potential additional fields:

```text
customerId
warehouseId
pointOfSaleId
signatureVersion
```

Only store fields that are actually useful.

Prefer indexed fields for keys that will be searched.

Do not duplicate entire WAYBILL content into KVS.

---

## 12. Link signature to WAYBILL

Use **custom attributes on the ERPLY sales document**.

Do not store base64 image directly in a WAYBILL attribute.

Suggested WAYBILL attributes:

```text
signature_status
signature_kvs_id
signature_signed_at
signature_hash
signature_version
```

Example:

```text
signature_status = SIGNED
signature_kvs_id = 93842
signature_signed_at = 2026-08-17T10:42:13+03:00
signature_hash = <sha256>
signature_version = 1
```

Logical relation:

```text
WAYBILL invoiceID 582731
    ↓
custom attribute:
signature_kvs_id = 93842
    ↓
KVS entity 93842
    ↓
graphical signature data
```

The KVS entity should also store `invoiceId` as a reverse reference.

This gives two-way consistency:

```text
WAYBILL → KVS
KVS → WAYBILL
```

---

## 13. Document rendering

The final graphical signature should appear **inside the printed/generated WAYBILL**.

Preferred solution:

```text
ERPLY document template
```

The document template should contain a signature section, for example:

```text
Receiver / Customer signature

[GRAPHICAL SIGNATURE]

Signed at:
17.08.2026 10:42
```

The template should obtain the signature using the WAYBILL signature linkage.

Important open technical question:

```text
Can an ERPLY document template directly read KVS data,
or does GoERP need to expose/prepare the signature value first?
```

This must be verified before finalizing implementation.

Do not build an external custom PDF generator unless ERPLY document templates cannot achieve the required output.

---

## 14. Customer display / second screen

The intended hardware is a customer-facing touchscreen display.

Likely setup:

```text
cashier PC
+
second touchscreen monitor
```

Candidate hardware discussed:

```text
ELO ET1517L
15"
1024×768
USB touch
POS-grade monitor
```

The customer-facing display should show:

```text
WAYBILL preview

Please review the document

Signature canvas

[Clear] [Confirm & Sign]
```

The exact communication model between cashier UI and customer display is not finalized.

Potential GoERP mechanisms to investigate:

```text
Notifier
Notifier Stream
SSE
GoERP server-side events
shared KVS/session state
```

The exported template currently contains settings such as:

```text
useNotifier
useNotifierStream
useStreamPreloader
```

Do not assume cross-device realtime behavior until verified.

For MVP, polling is acceptable if GoERP provides no simpler supported realtime mechanism.

---

## 15. GoERP UI plan

The application should have a simple staff-facing workflow.

Possible templates/pages:

```text
client-signature-main-page
customer-search-page
waybill-list-page
waybill-details-page
customer-signature-page
signature-success-page
```

Do not create all of them immediately.

Start with the smallest vertical slice.

### Recommended first UI

```text
Client Signature

Customer: [search/select]

Recent Waybills

#104839
17.08.2026
124.90 EUR
Unsigned
[Open]

#104822
16.08.2026
89.00 EUR
Signed
[Open]
```

Document view:

```text
Waybill #104839

[Document preview]

Signature status:
Unsigned

[Send for Signature]
```

---

## 16. Current implementation phase

The project is still at **proof-of-concept / architecture validation** stage.

Do not prematurely implement the entire application.

The next milestone is to prove the critical ERPLY integration loop.

### POC 1 — read WAYBILL

Goal:

```text
GoERP
    ↓
ErplyApi / Dynamic API
    ↓
get recent WAYBILL documents
    ↓
render them in content.gohtml
```

Show at minimum:

```text
invoiceID
document number
date
customer
total
```

### POC 2 — KVS

Goal:

```text
GoERP
    ↓
KvsApi
    ↓
write test dynamic entity
    ↓
read it back
```

### POC 3 — custom attributes

Goal:

```text
selected WAYBILL
    ↓
write test custom attribute
    ↓
read the attribute back
```

### POC 4 — signature canvas

Only after POC 1–3 work:

```text
canvas
    ↓
PNG/base64
    ↓
KVS
```

### POC 5 — document template

Render stored test signature inside WAYBILL printout.

### POC 6 — customer display

Only after the core data flow works.

---

## 17. Current editor workflow

The current development workflow is:

```text
GoERP web editor
    ↓
Save / Preview
    ↓
Export application ZIP
    ↓
PyCharm / Git / Codex review
    ↓
prepare code/config changes
    ↓
manually apply changes back in GoERP editor
```

The exported app is useful for:

- Git history;
- diffing GoERP-generated settings;
- understanding `template.json`;
- Codex context;
- backup.

Do not treat the exported ZIP as evidence that direct local upload tooling exists.

---

## 18. Exported application format

Observed application structure:

```text
application.json

client-signature-main-page/
├── template.json
└── content.gohtml
```

Each template directory contains:

```text
template.json
content.gohtml
```

`content.gohtml` contains the Go template / HTML markup.

`template.json` stores GoERP-specific configuration.

Do not manually add unknown configuration keys.

Use the editor to create a known working configuration, export, then inspect it.

---

## 19. Coding rules for Codex

### Always do

- preserve existing GoERP structure;
- keep changes minimal;
- explain GoERP-specific assumptions;
- use existing generated configuration as the source of truth;
- prefer ERPLY / GoERP-native functionality;
- use Dynamic API for ERPLY data access;
- validate signature size before KVS storage;
- use `invoiceID` as the technical WAYBILL ID;
- use KVS ID + custom attributes for linking;
- keep graphical signature private.

### Never do unless explicitly requested

- introduce AWS;
- introduce Lambda;
- introduce S3;
- introduce DynamoDB;
- introduce external SQL database;
- create a React/Vite app;
- create a Node/Express backend;
- use CDN as signature storage;
- use undocumented old POS Redux/localStorage as production API;
- decrypt `REDUX-userData`;
- invent GoERP API schemas;
- assume document template can read KVS without verification;
- assume realtime customer-display mechanism without verification;
- call graphical signature a digital/qualified signature.

---

## 20. Security / privacy requirements

Graphical signatures are sensitive business data.

Requirements:

- do not expose signature through public URL;
- do not store signature in CDN by default;
- do not log base64 signature data;
- do not put signature data in query parameters;
- do not expose signature in browser console unnecessarily;
- validate data size;
- link signature to exact `invoiceID`;
- store signed timestamp;
- optionally store SHA-256 hash;
- ensure an already signed document cannot be overwritten accidentally.

Potential overwrite rule:

```text
if signature_status == SIGNED:
    require explicit replacement / admin action
```

For MVP, safest behavior:

```text
already signed → read-only
```

---

## 21. Signature lifecycle

Suggested status values:

```text
UNSIGNED
WAITING_FOR_SIGNATURE
SIGNING
SIGNED
FAILED
CANCELLED
```

For the initial MVP, only these may be needed:

```text
UNSIGNED
SIGNED
```

Do not add unnecessary workflow complexity before realtime display is implemented.

---

## 22. Data consistency

A successful signature operation should conceptually be:

```text
1. Validate WAYBILL
2. Validate signature
3. Save signature to KVS
4. Get KVS entity ID
5. Update WAYBILL custom attributes
6. Verify WAYBILL attributes
7. Show SIGNED
```

Failure case:

```text
KVS save succeeds
WAYBILL attribute update fails
```

must be recoverable.

Therefore KVS must contain:

```text
invoiceId
```

even before the WAYBILL attribute is successfully written.

The app should be able to retry the linking step.

Do not delete signature data immediately if WAYBILL update fails.

---

## 23. Search / selection behavior

If no `invoiceId` is provided by POS:

Prefer:

```text
customer search
→ WAYBILL list
→ explicit selection
```

If customer is known:

```text
recent WAYBILL list
→ explicit selection
```

Only auto-select a document when there is exactly one safe candidate.

A reasonable candidate filter may include:

```text
type = WAYBILL
customer = selected customer
recent date range
not already signed
current warehouse if reliably known
```

Do not infer current employee / warehouse from undocumented storage.

---

## 24. UI language

Primary operational UI will likely be Estonian.

Architecture should keep strings easy to translate later to:

```text
et
ru
en
```

Example Estonian labels:

```text
Kliendi dokumendid
Saatelehed
Allkirjastamata
Allkirjastatud
Saada allkirjastamiseks
Allkiri
Tühjenda
Kinnitan ja allkirjastan
Dokument on allkirjastatud
```

Do not hardcode the entire UI in a way that makes later localization difficult.

---

## 25. Terminology

Use these terms consistently:

```text
ERPLY old POS / Brazil POS
GoERP
Flax
Client Signature
WAYBILL
Saateleht
invoiceID
graphical signature
KVS
custom attributes
document template
customer display
```

Distinguish:

```text
graphical signature
≠ digital signature
≠ qualified electronic signature
```

---

## 26. Known open questions

Do not guess these. Mark them as open until verified.

1. What exact ERPLY Dynamic API request should be used in GoERP to list/get WAYBILL documents?
2. How are sales document custom attributes represented in the GoERP Dynamic API?
3. Can a document template directly access KVS?
4. If not, how should KVS signature data be exposed to the document template?
5. What is the best supported GoERP mechanism for cashier UI → customer display realtime communication?
6. Can the old POS custom button pass any useful runtime parameters to the GoERP application?
7. Can GoERP open cleanly from the old POS in an embedded/modal experience, or will it open in a separate tab/window?
8. What exact KVS dynamic entity/topic model should be used?
9. Should signature image be PNG or a more compact format?
10. What exact document-template syntax is required for base64 image rendering?
11. What permissions must the GoERP application request for ErplyApi/KvsApi/document modifications?

---

## 27. Immediate next task for Codex

Do not implement the full signing solution yet.

Work on the first vertical POC.

### Task

Help prepare the GoERP `client-signature-main-page` to display recent ERPLY WAYBILL documents.

Requirements:

1. Inspect the exported `template.json`.
2. Do not invent Dynamic API JSON structure if no working example exists.
3. If Dynamic API configuration is missing, describe exactly what needs to be configured in the GoERP editor.
4. Once a real API response shape is available, prepare `content.gohtml` that renders:
   - invoiceID;
   - document number;
   - date;
   - customer;
   - total.
5. Keep the HTML simple and functional.
6. No signature canvas yet.
7. No KVS write yet.
8. No external backend.
9. No React.
10. No AWS.

After that, the next POC will be KVS write/read.

---

## 28. Desired end-state architecture

```text
┌─────────────────────────────┐
│ Existing ERPLY Brazil POS   │
│                             │
│ [Client Signature] button   │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ GoERP Client Signature App  │
│                             │
│ Staff UI                    │
│ • customer selection        │
│ • WAYBILL list              │
│ • document preview          │
│ • signature status          │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ Customer Display            │
│                             │
│ WAYBILL preview             │
│ graphical signature canvas  │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ ERPLY KVS                   │
│                             │
│ private signature data      │
└──────────────┬──────────────┘
               │ KVS entity id
               ▼
┌─────────────────────────────┐
│ ERPLY WAYBILL               │
│                             │
│ custom attributes           │
│ signature_status            │
│ signature_kvs_id            │
│ signature_signed_at         │
└──────────────┬──────────────┘
               │
               ▼
┌─────────────────────────────┐
│ ERPLY Document Template     │
│                             │
│ renders graphical signature │
│ on final WAYBILL            │
└─────────────────────────────┘
```

This architecture is the current source of truth unless the user explicitly changes it.
