'use strict';

/**
 * Optional bearer-token auth.
 * Set API_SECRET in .env to enable; leave blank to disable (open API).
 */
function requireAuth(req, res, next) {
  const secret = process.env.API_SECRET;
  if (!secret) {
    // Auth disabled — pass through
    return next();
  }

  const header = req.headers['authorization'] ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;

  if (token !== secret) {
    return res.status(401).json({ error: 'Unauthorized' });
  }

  next();
}

module.exports = { requireAuth };
