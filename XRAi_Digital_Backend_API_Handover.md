# XRAi Digital — Backend API Requirements

**Audience:** Backend / API team  
**Purpose:** UI-derived API handover for XRAi Digital Flutter application  
**Status:** Proposed requirements only; confirm contracts with product/backend before implementation.

## 1. Project inspection findings

The inspected Flutter project has customer authentication, dashboard and diagnostic booking screens, partner/family registration screens, and technician job screens. There is **no existing backend API integration**: no HTTP client, configured API base URL, or network endpoint implementation was found. Endpoints in this document are inferred from UI behavior and data models; none are existing project endpoints.

The customer patient list is stored locally in SharedPreferences. Most other content is hard-coded or held in memory. Several flows are explicitly placeholders. This handover proposes a REST API surface for backend planning and does not claim the app currently calls these APIs.

## 2. Suggested conventions

- Base URL: `https://<api-host>/api/v1` (backend to provide).
- JSON requests/responses; `Content-Type: application/json`, `Accept: application/json`.
- Authenticated requests use `Authorization: Bearer <access_token>`.
- Use opaque string IDs and ISO 8601 timestamps with timezone offsets.
- Choose and document one currency amount convention (minor units or decimal rupees); examples below use rupees as integer values.
- Suggested error envelope:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "One or more fields are invalid.",
    "fields": {"mobileNumber": "Enter a valid mobile number."},
    "requestId": "req_abc123"
  }
}
```

Suggested status codes: `400` malformed body, `401` unauthenticated/expired token, `403` forbidden, `404` not found, `409` conflict/slot unavailable, `422` validation/business rule error, `429` rate limited, `500` server error. Backend should confirm actual conventions.

## 3. Complete proposed endpoint summary

All endpoints below are **inferred/proposed**, not implemented in the app. All require bearer auth except registration, login, OTP, and password recovery.

| Module | Method | Suggested endpoint | Purpose / screen action |
|---|---|---|---|
| Auth | POST | `/auth/register` | Submit sign-up details from Enter Patient Details |
| Auth | POST | `/auth/login` | Password login with username/mobile |
| Auth | POST | `/auth/otp` | Generate OTP for mobile login |
| Auth | POST | `/auth/otp/verify` | Verify OTP and create session |
| Auth | POST | `/auth/otp/resend` | Resend OTP |
| Auth | POST | `/auth/password/forgot` | Request password recovery |
| Auth | POST | `/auth/password/reset` | Reset password with token/code |
| Auth | POST | `/auth/logout` | Revoke current session |
| Account | GET | `/me` | Fetch current user profile |
| Account | PATCH | `/me` | Update profile (UI currently placeholder) |
| Dashboard | GET | `/dashboard` | Summary: profile, appointments, bookings, reports, optional rewards |
| Rewards | GET | `/me/points` | Available/earned/redeemed points, if rewards are in product scope |
| Bookings | GET | `/bookings` | Booking history/recent bookings |
| Bookings | GET | `/bookings/{bookingId}` | Booking detail and status |
| Appointments | GET | `/appointments` | Upcoming/past appointments and visit status |
| Reports | GET | `/reports` | Recent report list |
| Reports | GET | `/reports/{reportId}` | Report detail and secure document metadata/link |
| Patients | GET | `/patients` | Fetch saved patients |
| Patients | POST | `/patients` | Add a patient |
| Patients | GET | `/patients/{patientId}` | Patient detail |
| Patients | PATCH | `/patients/{patientId}` | Edit patient |
| Patients | DELETE | `/patients/{patientId}` | Delete patient, if permitted |
| Catalog | GET | `/test-categories` | Fetch categories |
| Catalog | GET | `/tests` | List/search/filter tests |
| Catalog | GET | `/tests/{testId}` | Test detail, supported options and price |
| Catalog | GET | `/packages` | Fetch diagnostic packages |
| Catalog | GET | `/packages/{packageId}` | Package detail and included tests/services |
| Addresses | GET | `/addresses` | Fetch saved booking addresses |
| Addresses | POST | `/addresses` | Add address |
| Addresses | PATCH | `/addresses/{addressId}` | Edit address |
| Addresses | DELETE | `/addresses/{addressId}` | Delete address |
| Booking | GET | `/availability` | Available dates/time slots for location and services |
| Booking | POST | `/booking-quotes` | Server-authoritative pricing, fees, discounts and points |
| Booking | POST | `/bookings` | Confirm/create booking |
| Booking | GET | `/bookings/{bookingId}` | Fetch confirmation (same detail route as above) |
| Payment | POST | `/payments` | Initialize online payment, if supported |
| Payment | GET | `/payments/{paymentId}` | Payment status |
| Partner | GET | `/partner/profile` | Partner identity/client profile |
| Partner | GET | `/partner/wallet` | Wallet totals and available balance |
| Partner | GET | `/partner/wallet/transactions` | Wallet ledger |
| Partner | POST | `/partner/wallet/top-ups` | Initiate top-up if enabled |
| Partner | GET | `/partner/packages` | Partner health packages |
| Partner | GET | `/partner/families` | List/search family registrations |
| Partner | GET | `/partner/families/{familyId}` | Family registration detail |
| Partner | POST | `/partner/families` | Submit family registration |
| Partner | PATCH | `/partner/families/{familyId}` | Edit registration if allowed |
| Technician | GET | `/technician/jobs` | Assigned jobs with filters/paging |
| Technician | GET | `/technician/jobs/{jobId}` | Job and patient details |
| Technician | PATCH | `/technician/jobs/{jobId}/status` | Update job status |
| Technician | PATCH | `/technician/jobs/{jobId}/location` | Send coordinates if tracking is in scope |
| Technician | GET | `/technician/jobs/{jobId}/reports` | Reports related to a job |
| Technician | POST | `/technician/jobs/{jobId}/reports` | Upload/attach report if supported |

## 4. Module requirements and request/response examples

### 4.1 Authentication and account

**UI:** Welcome, Login (password/OTP selector), OTP entry, Enter Patient Details sign-up form, Forgot Password, profile drawer logout.

**Observed behavior:** OTP validation is hard-coded to `0000`. Login does not authenticate. Sign-up validates locally and navigates to dashboard without submitting. Forgot Password is a static “available soon” screen. Logout only confirms and navigates; there is no token/session handling.

Suggested requests:

```json
POST /auth/register
{
  "fullName": "Ankur Sharma",
  "age": 38,
  "gender": "Male",
  "mobileNumber": "+919876543210",
  "homeAddress": "Flat 402, Tower B, Palm Grove",
  "pinCode": "122002",
  "emailAddress": "ankur@example.com"
}
```

```json
POST /auth/login
{"identifier": "+919876543210", "password": "<password>", "rememberMe": false}
```

```json
POST /auth/otp
{"mobileNumber": "+919876543210", "purpose": "login"}
```

```json
POST /auth/otp/verify
{"challengeId": "otp_ch_123", "otp": "1234"}
```

OTP generate response should include `challengeId`, masked destination, `expiresInSeconds`, and `resendAfterSeconds`. Verify/login/register success should return `user`, `accessToken`, `refreshToken`, and `expiresAt` (or the agreed session mechanism). Resend accepts `challengeId`. Forgot-password request should return a generic acknowledgement to avoid revealing account existence; reset accepts one-time `resetToken` and `newPassword`. Logout should invalidate the server session/refresh token.

Registration UI fields: full name, age, gender (`Male`, `Female`, `Others`), 10-digit Indian mobile, home address, six-digit PIN code, optional email. No password is collected on sign-up. Backend/product must decide whether registration is passwordless and requires OTP verification. Confirm OTP length (UI uses four digits), expiry, retry limits, throttling, country-code handling, password rules, and whether OTP accepts username (screen copy mentions username in one place).

`GET /me` should return user profile and verification state. `PATCH /me` should accept only editable fields. Store tokens in secure device storage, not plain shared preferences.

### 4.2 Dashboard, rewards, appointments, bookings and reports

**UI:** Dashboard header/profile drawer, upcoming appointment/visit tracker, report cards, view report, book again, dashboard tabs.

**Observed behavior:** Profile, one appointment, reports, visit state, labels and dates are sample values. Booking updates are in-memory only. There is no functional rewards/points flow found; points API is conditional on product scope.

`GET /dashboard` should return a summary that can include profile, upcoming appointments, recent bookings, recent reports and optional points summary. Alternatively these may be fetched independently:

- `GET /appointments?status=upcoming&limit=...`: patient, tests, scheduled time, address, payment, technician and status.
- `GET /bookings?limit=...` and `GET /bookings/{bookingId}`: booking summaries/detail.
- `GET /reports?limit=...` and `GET /reports/{reportId}`: report status, reviewer, secure file URL/metadata.
- `GET /me/points`: available, earned, redeemed, optional expiry/ledger.

The UI visit tracker labels are `Confirmed`, `Assigned`, `On the Way`, `Done`; agree the canonical backend status enum and mapping. Dashboard needs distinct loading, empty and error states.

### 4.3 Patient management

**UI:** Select Patient, Add Patient/Quick Patient Profile; chosen patient continues to Test Selection.

**Observed behavior:** `PatientRepository` saves patients to SharedPreferences under `xrai_saved_patients_v1`, deduplicating by ID or normalized phone. There is no server sync. No customer patient detail/edit/delete screen was found; list/create are current necessities, other CRUD operations are conditional future needs.

Suggested `POST /patients` body and response:

```json
{
  "name": "Ankur Sharma",
  "gender": "Male",
  "age": 38,
  "mobileNumber": "+919876543210",
  "homeAddress": "Flat 402, Tower B, Palm Grove",
  "pinCode": "122002",
  "emailAddress": "ankur@example.com"
}
```

```json
{
  "patient": {
    "id": "pat_123",
    "name": "Ankur Sharma",
    "gender": "Male",
    "age": 38,
    "mobileNumber": "+919876543210",
    "homeAddress": "Flat 402, Tower B, Palm Grove",
    "pinCode": "122002",
    "emailAddress": "ankur@example.com"
  }
}
```

`GET /patients` returns the authenticated account's patients; optional query params `search`, `page`, `pageSize`. Validate required name, age bounds, gender enum, phone and PIN formats. Clarify whether patient contact/address can be inherited from the account and whether a patient can be deleted when referenced in history.

### 4.4 Catalog, package, address and booking flow

**UI:** Select Patient → Test Selection. Screen has tests, X-ray view selector, addresses add/edit/delete, time-slot selector, prescription attachment, payment selection, price summary, booking review/confirmation.

**Observed behavior:** Six tests and prices, primary address, visit charge 250, and time slots are static. Slots are not date-availability-backed. Address edits live in memory. Prescription only retains local file name/path. Booking review is a placeholder; another action adds the booking to dashboard memory. Payment gateway is marked “coming soon.”

Catalog endpoints:

- `GET /test-categories`
- `GET /tests?categoryId=&search=&page=&pageSize=`
- `GET /tests/{testId}` for description, prep, supported X-ray views, sample type, availability and price.
- `GET /packages`, `GET /packages/{packageId}` for package services and prices.

Address endpoints: `GET /addresses`, `POST /addresses`, `PATCH /addresses/{addressId}`, `DELETE /addresses/{addressId}`. Booking address shape should include label, address lines, house/street/area/city/state/PIN, and optional coordinates if serviceability requires them.

`GET /availability?dateFrom=&dateTo=&pinCode=&visitType=&testIds=...` should return dates/slots or use agreed request shape. Slots must be service/location-specific and have clear timezone and expiry/hold semantics.

Before confirmation, use server-side quote calculation. Example:

```json
POST /booking-quotes
{
  "patientId": "pat_123",
  "items": [{"type": "test", "id": "chest-x-ray", "xRayViews": ["double"]}],
  "addressId": "addr_456",
  "visitType": "home",
  "slotId": "slot_2026_12_20_0900",
  "pointsToRedeem": 0,
  "couponCode": null
}
```

```json
{
  "quoteId": "quote_789",
  "currency": "INR",
  "items": [{"id": "chest-x-ray", "name": "Chest X-Ray", "unitPrice": 800, "quantity": 1}],
  "visitFee": 250,
  "discount": 0,
  "pointsRedeemed": 0,
  "tax": 0,
  "total": 1050,
  "expiresAt": "2026-12-14T13:30:00Z"
}
```

Confirm booking with `POST /bookings`:

```json
{
  "quoteId": "quote_789",
  "patientId": "pat_123",
  "addressId": "addr_456",
  "slotId": "slot_2026_12_20_0900",
  "paymentMethod": "cash_on_delivery",
  "prescriptionFileId": null,
  "idempotencyKey": "client-generated-unique-value"
}
```

Response should contain booking ID, status, patient, scheduled timestamp, items, total/currency, payment status and method. `GET /bookings/{bookingId}` supplies final confirmation and subsequent status. Backend must recalculate price and validate quote, slot, item, patient/address ownership; never trust client total. Handle slot conflict (`409`), expired quote, invalid ownership, unsupported X-ray view and stale discount/points. Idempotency key should prevent duplicate bookings on retry.

If online payment is in scope, `POST /payments` initializes an intent/order and returns gateway handoff data; `GET /payments/{paymentId}` returns status. Gateway, card/UPI support, app SDK responsibilities and payment state machine require product confirmation. Prescription needs a separate secure upload mechanism returning a server `fileId`; do not send a device path as a backend file reference.

### 4.5 Partner/family flows

**UI:** Partner home/profile, wallet, health package list/details, family search/list, family head/member forms, rural address, photo picker, review/completion.

**Observed behavior:** Profile, wallet balances, packages and family records are demo data. Search filters local data. Head/member/address validation is local. Review/completion explicitly say no backend submission/payment occurred. Top-up, support, notifications/settings are placeholders.

Proposed APIs:

- `GET /partner/profile`: user/client IDs, email, contact, group.
- `GET /partner/wallet`, `GET /partner/wallet/transactions`; `POST /partner/wallet/top-ups` only if enabled.
- `GET /partner/packages`.
- `GET /partner/families?search=&page=&pageSize=`, `GET /partner/families/{familyId}`.
- `POST /partner/families` to submit package, head, members, address, payment choice; `PATCH /partner/families/{familyId}` only if editing is allowed.
- Photo upload requires a secure upload endpoint and server file ID.

Form data includes family head name, loan number, DOB, age, mobile, gender, photo; members include name, relationship, DOB, age, mobile, gender, photo; address includes mobile, address lines, PIN, village, gram panchayat, district, block and state. UI maximum is three people including head according to current view-model calculation; confirm this. Decide required fields, DOB/age authority, duplicate family/loan rules, package eligibility and registration payment flow.

### 4.6 Technician flows

**UI:** Technician jobs list/filters, patient/job detail, patient reports, track location.

**Observed behavior:** Jobs and technician profile are hard-coded. Job filters are local. Tracking page says live coordinates and route are unavailable. No report upload/integration found.

Proposed APIs:

- `GET /technician/jobs?status=&date=&page=`; `GET /technician/jobs/{jobId}`.
- `PATCH /technician/jobs/{jobId}/status` body `{ "status": "in_progress" }`; server validates allowed transitions/timestamps.
- `PATCH /technician/jobs/{jobId}/location` body `{ "latitude": 28.6, "longitude": 77.2, "recordedAt": "2026-12-14T09:00:00Z" }`, only if tracking is in scope and privacy/consent rules are defined.
- `GET /technician/jobs/{jobId}/reports`; `POST /technician/jobs/{jobId}/reports` only if technician upload is supported.

Confirm whether technician mode is in this same app or a separate role-specific app, and define auth roles/token audience. If job payment collection is supported, create an explicit server operation/receipt flow rather than trusting a client-side status.

## 5. Authentication and booking sequences

**Authentication:**

```text
Password: Login → POST /auth/login → securely store token → GET /me or /dashboard
OTP: Login → POST /auth/otp → OTP entry → POST /auth/otp/verify → store token → dashboard
Resend: OTP screen → POST /auth/otp/resend
Signup: Welcome → details form → POST /auth/register → optional OTP verification → dashboard
Logout: profile drawer → POST /auth/logout → clear local credentials → welcome/login
Recovery (future): forgot screen → POST /auth/password/forgot → reset flow → POST /auth/password/reset
```

**Booking:**

```text
GET /patients (or POST /patients)
→ GET /test-categories, GET /tests (and package detail as needed)
→ GET /addresses (or POST /addresses)
→ GET /availability
→ POST /booking-quotes
→ optional points/coupon and payment initialization
→ POST /bookings
→ GET /bookings/{bookingId}
→ dashboard appointment/history refresh
```

Dependencies: authenticated user is required for patients, addresses, quote and booking. Quote depends on valid catalog items, address/location, slot and discounts. Booking depends on a current quote and still-available slot. Dashboard appointment depends on successful booking. Reports depend on completed service and report publication. Points redemption depends on authoritative balance/policy.

## 6. Static/dummy data and integration gaps

| Area | Current state |
|---|---|
| Login/password | UI and local validation only |
| OTP | Hard-coded `0000`; no SMS/API |
| Registration | Local form validation, then dashboard navigation |
| Forgot password | Static “available soon” page |
| Logout/profile | Navigation only; demo profile; edit placeholder |
| Dashboard | Sample profile, appointment, visit status, reports |
| Rewards | No functional points/rewards UI found |
| Patients | SharedPreferences local storage only |
| Tests/categories/packages | Hard-coded test list and partner demo packages |
| Addresses | Static primary address and in-memory edit/delete |
| Availability | Static time labels; no calendar or serviceability lookup |
| Price/discount | Client-side sum of static prices and visit fee |
| Booking | In-memory state and placeholder review; no server confirmation |
| Payment | UI labels only; gateway marked “coming soon” |
| Prescription | Local file path/name only; no upload |
| Partner wallet/family | Demo data and local forms; no submission |
| Technician | Static sample technician/jobs; no server state |
| Technician location | Placeholder; no live coordinates/route |

Patient delete/edit screens were not found. Address edit/delete controls are present. Patient edit/delete API need is therefore a product decision rather than an observed current action.

## 7. Clarifications needed from backend/product

1. API host, versioning, response envelope, token refresh and session revocation policy?
2. Is signup passwordless? UI has no password field, while login offers password and OTP.
3. Does OTP accept mobile only or username too? Confirm length, provider, expiry, retries, cooldown and lockout.
4. Is the account holder also a patient, or are users and bookable patients separate entities?
5. Which patient fields are mandatory? Can contact/address be inherited from account?
6. What are the catalog/category/package entities, test variants, supported views and serviceability rules?
7. Define authoritative prices, taxes, home visit fee, currency convention, coupon and points policy, quote expiry.
8. Are slots date-, test- and PIN-specific? Are slots temporarily held during checkout?
9. Which payments/gateway are supported, and what is payment lifecycle for cash/UPI/card?
10. Are points/rewards in scope? Define earning, expiry and redemption conversion/limits.
11. Are prescriptions required? Accepted file types/size and upload timing?
12. Can a patient/address be deleted if referenced by historical bookings?
13. Are partner and technician features part of this app or separate applications/roles?
14. Does family limit of three include the family head? What fields/photos/payment are mandatory?
15. What does partner wallet represent and how is top-up handled?
16. Which technician status transitions/location updates are allowed? Define consent/retention if tracking is enabled.
17. What reports are visible to customer/technician, and how are files securely delivered?

## 8. Handover conclusion

No existing backend endpoint or API integration was found in the inspected Flutter source. This is a complete proposed API requirements baseline derived from current screens/models/interactions, including customer, partner and technician scope. Backend team should validate scope, naming, auth, payment, scheduling and data rules with product before treating these suggestions as an implementation contract.
