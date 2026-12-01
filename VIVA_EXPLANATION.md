# Viva / Presentation Notes — LIBRA SAST and DAST

## Semgrep baseline: five teaching examples

### Two custom YAML findings
1. `library.jwt-decode-without-verification` — `jwt.decode()` only reads JWT claims; it does not verify the signature. Authentication decisions should use `jwt.verify()` and validate expected issuer/audience.
2. `library.dynamic-eval` — `eval()` executes a JavaScript string. If attacker-controlled content reaches it, it can execute arbitrary code. Avoid dynamic evaluation.

These two patterns live in `security-lab/custom-rule-fixtures.js`, a file that is deliberately not imported or executed by the app. It is only a training fixture for demonstrating the custom rules.

### Three standard findings
3. **GitHub Actions mutable tag** — a tag such as `@v0.14.0` can be moved. Pin to a verified 40-character commit SHA.
4. **Generic secret detected** — the baseline contains a clearly synthetic JWT-like value in a non-runtime fixture to demonstrate secret detection. It is not a real credential. Real secrets belong in local `.env` or a secret manager and must never be committed.
5. **CSRF middleware audit (INFO)** — the rule did not find a known CSRF middleware. LIBRA currently sends JWTs in an explicit Bearer authorization header, not an auth cookie automatically attached by the browser. Treat as an informational architecture check, not a confirmed exploitable CSRF bug. Reassess if auth changes to cookies.

## ZAP alerts seen in the student's screenshot

- CSP Header Not Set — Medium: no content source policy; add a restrictive CSP.
- Cross-Domain Misconfiguration — review CORS. Verify that an untrusted Origin is not echoed and credentials are not allowed broadly.
- Missing Anti-clickjacking Header — add CSP `frame-ancestors 'none'` and X-Frame-Options.
- Server Leaks Version Information — remove unnecessary server/banner version headers.
- Strict-Transport-Security Not Set — HSTS is for HTTPS. Record as not applicable on local HTTP and enable for HTTPS deployment.
- X-Content-Type-Options Missing — set `nosniff`.
- Timestamp Disclosure — usually informational; assess whether timestamp detail is sensitive.
- Sensitive Information in URL — inspect the exact URL; do not put passwords or tokens in query strings.
- Suspicious Comments — remove internal/development comments from publicly served build assets.
- Cache-Control Directives — use `no-store` on auth and personal-data API responses.
- Retrieved from Cache — an observation; check if sensitive user-specific data was cached.
- Modern Web Application — informational technology fingerprint.
- Authentication Request Identified — informational detection of the login request.
- Session Management Response Identified — informational detection of session behavior.

## How to explain the difference
Semgrep looks at source code patterns (SAST). ZAP observes HTTP traffic from the running app (DAST). Semgrep can flag a pattern that needs manual validation; ZAP checks the behavior and actual HTTP headers. A finding is not automatically a confirmed exploitable vulnerability.
