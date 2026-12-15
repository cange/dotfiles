---
name: threat-modeling
description: Lightweight threat modeling framework using STRIDE and trust-boundary analysis for features, APIs, and mobile/cloud architectures. Use during architecture reviews, feature design, or security audits to produce actionable technical requirements.
---

# Lightweight Threat Modeling & STRIDE

A pragmatic, developer-focused threat modeling workflow to uncover risks before writing code and convert them into actionable technical requirements.

## 1. Adversarial Thinking & Four Core Questions

1. **What are we building?** (Architecture, data flow, trust boundaries)
2. **What can go wrong?** (STRIDE evaluation across each boundary)
3. **What are we doing about it?** (Testable mitigation requirements)
4. **Did we do a good job?** (Verification via automated tests / review)

## 2. Identify Trust Boundaries & Assets

Map data flows across transitions between different levels of trust:

* **Untrusted $\rightarrow$ Semi-Trusted**: End User / Mobile App $\rightarrow$ API Gateway / WAF
* **Semi-Trusted $\rightarrow$ Trusted**: API Gateway $\rightarrow$ Internal Backend Services
* **Trusted $\rightarrow$ Restricted**: Application Service $\rightarrow$ Database / Vault / Secrets Manager
* **System $\rightarrow$ External**: Application $\rightarrow$ Third-Party Integrations (Stripe, Push Notifications, Analytics)

Classify data handled:
* **Restricted**: Auth tokens, passwords/hashes, private keys, payment data.
* **Confidential**: Personally Identifiable Information (PII), user profile, private messages.
* **Public**: Marketing content, public catalogues, public keys.

## 3. STRIDE Assessment Matrix

Evaluate every component and trust boundary against STRIDE categories:

| Threat | Security Property | Common Attack Vectors | Concrete Mitigations |
|---|---|---|---|
| **S**poofing | Authenticity | Credential stuffing, stolen JWTs, fake client identities | Short-lived tokens, OAuth PKCE, MFA, device integrity checks (Play Integrity / DeviceCheck). |
| **T**ampering | Integrity | Parameter manipulation, MitM payload tampering, cache poisoning | Parameterized DB queries, strict schema validation (Zod/Pydantic), TLS 1.3, HMAC request signatures. |
| **R**epudiation | Non-repudiability | User denies financial transaction or admin denies permission change | Append-only immutable audit logs, structured security events, transaction timestamps. |
| **I**nformation Disclosure | Confidentiality | Verbose error stack traces, unencrypted local storage, API data leakage | Hardware-backed keystore/keychain, stripping stack traces in production, scoping API responses (no full DB dumps). |
| **D**enial of Service | Availability | Resource exhaustion, ReDoS regex bombs, large payload flooding | Strict request body limits, linear-time regex engines, per-user and per-IP rate limiting, circuit breakers. |
| **E**levation of Privilege | Authorization | IDOR/BOLA (accessing another user's object), mass assignment, JWT role forgery | Centralized server-side authorization middleware, resource ownership verification on every DB fetch, strict DTO allowlists. |

## 4. Threat Model Deliverable Template

When asked to threat model a feature, output this lean, structured format:

```markdown
# Threat Model: [Feature / Architecture Name]

## 1. Architecture & Trust Boundaries
- **Client**: [e.g. Mobile App (Untrusted)]
- **API Boundary**: [e.g. Reverse Proxy / Gateway (TLS termination, Rate Limiting)]
- **Service & Storage**: [e.g. Core API Service -> PostgreSQL DB]
- **External Services**: [e.g. Stripe, Push Notifications]

## 2. Key Threats & Mitigations (STRIDE)
| Threat Category | Attack Vector | Impact (High/Med/Low) | Concrete Technical Mitigation |
|---|---|---|---|
| Spoofing | Stolen access token | High | Token expiry 15m; rotate refresh tokens; revoke on logout |
| Tampering | Client modifies price in cart request | Critical | Server calculates prices exclusively from DB; client sends only product IDs |
| Info Disclosure | User ID enumeration in URL | Medium | Use UUIDv4 or server-side ownership checks on `/orders/:id` |
| Elevation | Regular user calls admin endpoint | Critical | RBAC middleware checks `user.role === 'admin'` server-side |

## 3. Actionable Security Requirements (Acceptance Criteria)
- [ ] Requirement 1: [Specific, testable rule, e.g. "Validate all incoming request bodies with schema X"]
- [ ] Requirement 2: [e.g. "Ensure DB queries filter by `tenant_id = req.user.tenantId`"]
- [ ] Requirement 3: [e.g. "Add integration test verifying 403 Forbidden when User A accesses User B's resource"]
```
