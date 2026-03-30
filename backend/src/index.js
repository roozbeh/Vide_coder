'use strict';

require('dotenv').config();

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');

const generateRoute = require('./routes/generate');
const iterateRoute = require('./routes/iterate');

// ─── App setup ───────────────────────────────────────────────────────────────

const app = express();
const PORT = process.env.PORT || 3000;

// Security headers
app.use(helmet());

// Logging
app.use(morgan('combined'));

// Body parsing (max 64kb — prompts + code)
app.use(express.json({ limit: '64kb' }));

// CORS — lock down to your iOS app's bundle ID origin in production
const corsOptions = {
  origin: process.env.ALLOWED_ORIGIN || '*',
  methods: ['GET', 'POST'],
  allowedHeaders: ['Content-Type', 'Authorization'],
};
app.use(cors(corsOptions));

// Global rate limit — 60 requests per 15 minutes per IP
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 60,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: 'Too many requests. Please slow down.' },
});
app.use(limiter);

// Tighter limit on generation endpoints (expensive AI calls)
const aiLimiter = rateLimit({
  windowMs: 60 * 1000,   // 1 minute
  max: 5,                 // 5 generations per minute
  message: { error: 'Generation rate limit reached. Wait a moment and try again.' },
});

// ─── Routes ──────────────────────────────────────────────────────────────────

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', version: '1.0.0', timestamp: new Date().toISOString() });
});

app.use('/api/generate', aiLimiter, generateRoute);
app.use('/api/iterate',  aiLimiter, iterateRoute);

// 404
app.use((_req, res) => {
  res.status(404).json({ error: 'Not found' });
});

// Global error handler
app.use((err, _req, res, _next) => {
  console.error('[error]', err.message);
  res.status(err.status || 500).json({
    error: process.env.NODE_ENV === 'production'
      ? 'Internal server error'
      : err.message,
  });
});

// ─── Start ────────────────────────────────────────────────────────────────────

app.listen(PORT, () => {
  console.log(`[VidCoder backend] Listening on port ${PORT}`);
  if (!process.env.ANTHROPIC_API_KEY) {
    console.warn('[warn] ANTHROPIC_API_KEY is not set — AI endpoints will fail');
  }
});
