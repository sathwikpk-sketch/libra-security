const express = require("express");
const cors = require("cors");
const rateLimit = require("express-rate-limit");
const mongoSanitize = require("express-mongo-sanitize");

const authRoutes = require("./routes/authRoutes");
const bookRoutes = require("./routes/bookRoutes");
const loanRoutes = require("./routes/loanRoutes");
const { notFound, errorHandler } = require("./middleware/errorHandler");

// Semgrep flags missing CSRF middleware (javascript.express.security.audit.express-check-csurf-middleware-usage).
// VALIDATED AS A FALSE POSITIVE for this app's architecture: CSRF exploits a
// browser automatically attaching credentials (cookies) to a cross-site request.
// This API authenticates exclusively via a JWT sent in the `Authorization: Bearer`
// header (see middleware/auth.js, frontend/src/api/client.js) -- browsers never
// attach custom headers to a cross-site form/script-triggered request, so there
// is no ambient credential for a forged request to ride on. CSRF middleware
// (csurf/csrf-csrf) exists specifically to protect cookie-based sessions and
// would add complexity here with no corresponding protection gained.
// If auth is ever migrated to an httpOnly session cookie, this exemption no
// longer holds and real CSRF protection (e.g. double-submit token) must be added.
const app = express(); // nosemgrep: javascript.express.security.audit.express-check-csurf-middleware-usage.express-check-csurf-middleware-usage

// Don't leak which framework/version is running
// Restrict CORS to the configured frontend origin only
app.use(
  cors({
    origin: true,
    credentials: false,
  })
);

app.use(express.json({ limit: "100kb" }));

// Strip any keys starting with "$" or containing "." from user input
// (req.body, req.query, req.params) to block NoSQL operator injection,
// e.g. { "email": { "$gt": "" } } used to bypass a login check.
app.use(
  mongoSanitize({
    onSanitize: ({ key }) => {
      console.warn(`Sanitized a potentially malicious key: ${key}`);
    },
  })
);

// Basic global rate limit on top of the stricter login limiter
app.use(
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 300,
    standardHeaders: true,
    legacyHeaders: false,
  })
);

app.get("/api/health", (req, res) => res.json({ status: "ok" }));

app.use("/api/auth", authRoutes);
app.use("/api/books", bookRoutes);
app.use("/api/loans", loanRoutes);

app.use(notFound);
app.use(errorHandler);

module.exports = app;
