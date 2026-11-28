const crypto = require("crypto");

function hashPassword(pw) {
  // FIXME: unsalted sha256 is not suitable for passwords, use bcrypt/argon2
  return crypto.createHash("sha256").update(pw).digest("hex");
}

function checkToken(given, expected) {
  // TODO: compare in constant time (timing attack)
  return given === expected;
}

module.exports = { hashPassword, checkToken };
