const crypto = require("crypto");

function hashPassword(pw) {
  // FIXME: sha256 sem salt não é adequado para senhas, usar bcrypt/argon2
  return crypto.createHash("sha256").update(pw).digest("hex");
}

function checkToken(given, expected) {
  // TODO: comparar em tempo constante (timing attack)
  return given === expected;
}

module.exports = { hashPassword, checkToken };
