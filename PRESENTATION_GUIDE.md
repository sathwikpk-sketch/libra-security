# LIBRA — Baseline Demonstration Package

## Purpose
This is the **before-remediation training version** for your Cybersecurity Sprint 1 presentation.
It deliberately preserves a few controlled weaknesses so you can demonstrate Semgrep and ZAP.
It is not the version to deploy or publish.

Do not commit real credentials or the synthetic fixture files to a public repository.

## Semgrep: the requested 5 findings are split into two scans

### A. Three standard Semgrep findings
From the project root run in PowerShell:

```powershell
New-Item -ItemType Directory -Force reports
semgrep scan --config auto --exclude backend/.env --exclude security-lab/custom-rule-fixtures.js --json --output reports/baseline-standard.json .
```

The three intended standard findings are:
1. **Mutable GitHub Actions tag** — `.github/workflows/security.yml` uses `zaproxy/action-baseline@v0.14.0` instead of a full immutable commit SHA. This is a supply-chain integrity risk.
2. **Generic secret pattern** — `security-lab/baseline-only/fake-secret.env` contains a synthetic JWT secret value solely to demonstrate secret detection. It is not a working credential.
3. **CSRF middleware audit notice (INFO)** — the Semgrep Express rule does not find a CSRF middleware. This app uses JWTs in the `Authorization: Bearer` header rather than ambient cookies, so treat this as an architecture review / informational notice, not a confirmed exploitable CSRF bug. If auth changes to cookies, add CSRF protection.

`backend/.env` is excluded from the code scan because it is a local runtime file. Never include or commit the real `.env`. The synthetic `fake-secret.env` is the controlled training example.

### B. Two custom YAML-rule findings
Run separately against the dedicated, non-executed fixture:

```powershell
semgrep scan --config semgrep-rules/library-security.yml --json --output reports/baseline-custom.json security-lab/custom-rule-fixtures.js
```

The two custom findings are:
1. **JWT decoded without verification** — `jwt.decode()` only parses claims; it does not check the JWT signature. Authentication code must use `jwt.verify()`.
2. **Dynamic eval** — `eval(untrustedExpression)` can execute attacker-controlled JavaScript. Never use this with untrusted input.

The fixture file is deliberately not imported by LIBRA. Do not run it. The exercise demonstrates that your custom YAML rules detect the patterns.

### Result presentation
Present the totals as:
- Standard Semgrep scan: 3 findings (1 warning, 1 secret-pattern error, 1 informational CSRF audit notice).
- Custom YAML scan: 2 findings.
- Combined distinct teaching examples: 5.

Do not claim a single Semgrep command returned exactly five. The two reports are intentionally separate so custom and standard results are easy to explain and do not double-count overlapping rules.

## OWASP ZAP baseline

1. Start MongoDB-backed backend and React frontend.
2. For the DAST baseline, use the Vite development server at `http://localhost:5173`.
3. Launch the browser from ZAP → Quick Start → Manual Explore.
4. Browse LIBRA: login, Discover, search, My Reading, borrow and return with test accounts and synthetic data.
5. In ZAP, inspect Sites, History and Alerts.
6. For the limited active-scan exercise, only scan your own local `/api/health` endpoint, disable recursive scanning where available, and use synthetic data.
7. Generate an HTML report to `reports/before-remediation/Before_Report.html`.

The baseline DAST version intentionally has:
- No Helmet middleware on the API response path.
- No security headers configured on the Vite dev server.
- A permissive CORS reflection configuration for demonstrating cross-origin misconfiguration.

## What to say about the ZAP alerts you observed

Your screenshot showed the following alert categories. Confirm the risk, confidence and evidence in your own ZAP instance; alert counts can vary by ZAP version and the routes visited.

| ZAP alert | What it means | How to explain it |
|---|---|---|
| Content Security Policy (CSP) Header Not Set | The page has no CSP defining allowed script/style/image sources. | A browser has fewer restrictions if injected content appears. Add a restrictive CSP. |
| Cross-Domain Misconfiguration | CORS may permit an untrusted origin to read responses. | Check whether `Access-Control-Allow-Origin` reflects arbitrary origins and whether credentials are allowed. This baseline is deliberately permissive. |
| Missing Anti-clickjacking Header | No X-Frame-Options or CSP `frame-ancestors` protection. | Another site could try to frame the page. Set `frame-ancestors 'none'` and X-Frame-Options. |
| Server Leaks Version Information | A response header reveals server/framework information. | Reduces attacker reconnaissance effort. Remove unnecessary version/banner headers. |
| Strict-Transport-Security Header Not Set | HSTS is absent. | HSTS applies to HTTPS. On plain `http://localhost`, record as not applicable to the local lab; configure it on a real HTTPS deployment. |
| X-Content-Type-Options Header Missing | Browser MIME sniffing is not disabled. | Add `X-Content-Type-Options: nosniff`. |
| Timestamp Disclosure - Unix | A timestamp appears in a response. | Usually informational; determine whether it reveals sensitive timing information before calling it a vulnerability. |
| Information Disclosure - Sensitive Information in URL | ZAP believes sensitive-looking data appears in a URL. | Inspect the exact URL. Passwords and tokens should not be placed in query strings or paths. |
| Information Disclosure - Suspicious Comments | Comments may reveal development or internal information. | Review exposed comments; remove sensitive implementation notes from public build output. |
| Re-examine Cache-control Directives | Cache policy may be insufficient for sensitive responses. | Use `Cache-Control: no-store` for authentication and personal API responses. |
| Retrieved from Cache | A response was served from a cache. | An observation, not automatically a vulnerability. Verify whether user-specific data can be cached. |
| Modern Web Application | ZAP identifies a modern client-side application. | Informational technology fingerprint, not a vulnerability. |
| Authentication Request Identified | ZAP recognized the login request. | Informational, not a vulnerability. |
| Session Management Response Identified | ZAP recognized session-related behavior. | Informational, not a vulnerability. |

## Evidence to save
Create these folders and save real outputs/screenshots:
- `evidence/03_OWASP_ZAP/Sites_Tree.png`
- `evidence/03_OWASP_ZAP/HTTP_Request.png`
- `evidence/03_OWASP_ZAP/HTTP_Response.png`
- `evidence/03_OWASP_ZAP/Alerts_Before.png`
- `evidence/03_OWASP_ZAP/Active_Scan.png`
- `reports/before-remediation/Before_Report.html`
- `reports/baseline-standard.json`
- `reports/baseline-custom.json`

Never submit tokens, passwords or real `.env` contents in screenshots or reports.
