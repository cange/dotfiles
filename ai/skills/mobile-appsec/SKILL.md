---
name: mobile-appsec
description: Security engineering standards and checklists for mobile applications and their backend APIs. Covers client secrets prevention, secure on-device storage (Keychain/Keystore), OAuth 2.0 PKCE, deep link handling, transport security, and client-side threat mitigation.
---

# Mobile Application Security & Secrets Standards

Engineering standards for building secure mobile applications (iOS/Android/React Native/Flutter) and hardened client-facing APIs.

## 1. Zero Client Secrets (Untrusted Environment)

A mobile client binary runs on an untrusted device and can be decompiled, unpacked, or hooked with runtime tools (Frida, Ghidra).

* **Never embed private API keys or secrets in the client**:
  * *Never* store Stripe Secret Keys, database passwords, private encryption keys, or third-party service tokens in source code, `.env`, plist, or build configs.
  * Public/publishable keys (e.g. Supabase anon key, Stripe publishable key) are acceptable only when backed by strict server-side authorization (e.g. Row Level Security).
* **Broker third-party APIs via Backend-For-Frontend (BFF)**:
  * If a third-party service requires a secret API key, route calls through your own API backend. The mobile app authenticates to your backend; your backend calls the third-party provider.
* **Leak Remediation**:
  * A secret committed to a repository or bundled in an APK/IPA is permanently burned. Revoke and rotate at the provider first; removing it from code or releasing an update is secondary.

## 2. Secure Local Storage (Hardware-Backed)

Never store auth tokens, PII, session data, or encryption keys in plaintext storage.

* **Insecure Storage (Prohibited for sensitive data)**:
  * iOS: `UserDefaults`, plain Core Data, unencrypted SQLite, shared files.
  * Android: `SharedPreferences` (plain), internal/external storage text files.
  * React Native / Flutter: `AsyncStorage`, `SharedPreferences` wrappers.
* **Secure Storage (Enforced)**:
  * **iOS**: Hardware-backed Keychain Services with explicit accessibility attributes (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`).
  * **Android**: `EncryptedSharedPreferences` / Jetpack Security backed by the Android Keystore system.
  * **Cross-Platform**: `expo-secure-store`, `react-native-keychain`, or `flutter_secure_storage`.
  * Invalidate stored credentials immediately on user logout or session revocation.

## 3. Authentication & Session Management

Mobile clients cannot maintain a confidential OAuth client secret.

* **OAuth 2.0 + PKCE (Proof Key for Code Exchange)**:
  * Mandatory for all authorization code flows (RFC 7636). Never use the implicit grant flow or store OAuth `client_secret` in the mobile app.
* **System Browser / ASWebAuthenticationSession**:
  * Run OAuth flows in the system browser (`ASWebAuthenticationSession` on iOS, `Custom Tabs` on Android), never in embedded webviews (`WKWebView` / `WebView`), to prevent credential sniffing and clickjacking.
* **Token Lifecycle**:
  * Use short-lived access tokens (15–60 min) with refresh token rotation.
  * Bind refresh tokens to specific devices/clients server-side.
  * Wipe local tokens immediately on 401 Unauthorized responses or explicit logout.

## 4. Transport Security & Network Boundaries

* **Enforce Modern TLS**:
  * TLS 1.3 preferred, TLS 1.2 minimum.
  * Respect platform policies: iOS App Transport Security (ATS) must not have arbitrary loads allowed (`NSAllowsArbitraryLoads: false`). Android `networkSecurityConfig` must disable cleartext traffic (`cleartextTrafficPermitted="false"`).
* **Certificate Pinning**:
  * Evaluate risk vs. maintenance: Pinning prevents MitM interception but risks app bricking on unexpected certificate rotation. If implementing, always pin leaf/backup intermediate public keys (SPKI) with a tested emergency rotation plan.

## 5. IPC, Deep Links & Input Validation

Deep links and custom schemes are public interfaces accessible by any app on the device.

* **Universal Links / App Links over Custom URL Schemes**:
  * Use verified App Links (Android) and Universal Links (iOS) via domain association files (`assetlinks.json`, `apple-app-site-association`).
  * Treat custom URL schemes (`myapp://`) as completely untrusted; any malicious app can register or invoke them.
* **Sanitize Link Payloads**:
  * Validate all URL query params and paths at the boundary with schemas (e.g. Zod).
  * Never perform destructive actions (password reset, payments, account deletion) directly via deep link invocation without re-authenticating the user.

## 6. Server-Side Enforcement (Never Trust the Client)

* **Business Logic on the Server**:
  * All authorization checks (IDOR/BOLA protection), role validation, pricing calculations, and transaction limits must be verified on the backend.
  * The mobile app is only a presentation layer; an attacker can forge any HTTP request the app can make.
* **Rate Limiting & Abuse Prevention**:
  * Implement IP and user-based rate limiting on sensitive endpoints (login, OTP request, password reset).
  * Use DeviceCheck (iOS) or Play Integrity (Android) on high-risk endpoints to verify device authenticity if fraud is a threat vector.
