// Centralized error handler. Keep responses generic — never leak stack
// traces or internal details to the client.
function notFound(req, res, next) {
  res.status(404).json({ message: `Route not found: ${req.originalUrl}` });
}

function errorHandler(err, req, res, next) {
  console.error(err.stack);

  let status = err.statusCode || 500;
  let message = status === 500 ? "Internal server error" : err.message || "Something went wrong";

  // Mongoose throws these with internal details (field names, driver
  // messages) — translate to a safe, generic client-facing message.
  if (err.name === "CastError") {
    status = 400;
    message = "Invalid identifier supplied";
  }
  if (err.name === "ValidationError") {
    status = 400;
    message = "Invalid data supplied";
  }
  if (err.code === 11000) {
    status = 409;
    message = "A record with that value already exists";
  }

  res.status(status).json({ message });
}

module.exports = { notFound, errorHandler };
