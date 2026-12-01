// BASELINE TRAINING FIXTURE ONLY.
// Do not import or execute this file. It is deliberately not used by the LIBRA app.
// It exists only so the two selected custom Semgrep YAML rules can be demonstrated.

const jwt = require("jsonwebtoken");

// CUSTOM FINDING 1: jwt.decode() does not validate a JWT signature.
function demoDecodeWithoutVerification(token) {
  return jwt.decode(token);
}

// CUSTOM FINDING 2: eval() can execute attacker-controlled JavaScript.
function demoDynamicEvaluation(untrustedExpression) {
  return eval(untrustedExpression);
}

module.exports = { demoDecodeWithoutVerification, demoDynamicEvaluation };
