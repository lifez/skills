# Security checklist

Trace untrusted input from where it enters to where it is used. A finding needs a path: source → sink → impact.

## Input and injection
- SQL / NoSQL built by string concatenation instead of parameters.
- Shell commands, file paths, template rendering, regex, or `eval` fed by user input.
- Path traversal on file reads/writes; open redirects on URL parameters.
- Deserialisation of untrusted data; unvalidated JSON bodies passed straight to ORM `update`/`create` (mass assignment).
- SSRF: server fetching a URL the user controls.

## AuthN / AuthZ
- New endpoint, handler, or job: who can call it? Is the check enforced server-side?
- Object-level access: can user A read or modify user B's record by changing an ID (IDOR)?
- Role or permission checks done in the UI only.
- Tokens: expiry, signature verified, algorithm pinned, revocation.

## Secrets and data
- Secrets, keys, tokens, or credentials committed in code, config, tests, or fixtures.
- PII, financial data, or tokens written to logs, error messages, analytics, or client responses.
- Responses returning more fields than the client needs.
- Sensitive data stored unencrypted or with weak hashing (passwords need bcrypt/scrypt/argon2).

## Web and API
- XSS: unescaped output, `dangerouslySetInnerHTML`, `innerHTML`, markdown rendering.
- CSRF protection on state-changing cookie-authenticated requests.
- CORS widened (`*` with credentials).
- Missing rate limit on login, OTP, password reset, or expensive endpoints.

## Dependencies and infra
- New dependency: maintained, widely used, pinned? Does it need the permissions it gets?
- Dockerfile, IaC, CI config: running as root, public buckets, wide security groups, secrets in build args.

## Crypto
- Home-made crypto; `Math.random` for tokens; ECB mode; reused IVs; comparing secrets with `==` instead of constant-time compare.

Severity: anything exploitable by an external or lower-privileged user is a `blocker`. Defence-in-depth gaps behind an existing control are `should-fix`.
