'use strict';

const { Router } = require('express');
const Anthropic = require('@anthropic-ai/sdk');
const { requireAuth } = require('../middleware/auth');

const router = Router();
const anthropic = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });

const SYSTEM_PROMPT = `You are an expert Swift and SwiftUI developer for iOS 17+.
Your job is to update existing SwiftUI app code based on user change requests.

Rules:
- Output ONLY the complete updated Swift source code (no markdown, no explanations, no triple backticks)
- Preserve all existing functionality unless explicitly asked to remove it
- Make only the changes the user requested — do not refactor unrelated code
- Keep the same coding style and structure as the original
- Maintain the same entry point: @main struct GeneratedApp + struct ContentView
- Do NOT import external packages — only use Apple frameworks`;

router.post('/', requireAuth, async (req, res) => {
  const { currentCode, message } = req.body ?? {};

  if (!currentCode || typeof currentCode !== 'string') {
    return res.status(400).json({ error: 'currentCode is required' });
  }

  if (!message || typeof message !== 'string' || message.trim().length === 0) {
    return res.status(400).json({ error: 'message is required' });
  }

  if (message.length > 1000) {
    return res.status(400).json({ error: 'message exceeds 1000 character limit' });
  }

  // Limit code size to avoid excessive token usage
  const codeToSend = currentCode.length > 20000
    ? currentCode.slice(0, 20000) + '\n// ... (truncated)'
    : currentCode;

  try {
    const apiMessage = await anthropic.messages.create({
      model: 'claude-sonnet-4-6',
      max_tokens: 8192,
      system: SYSTEM_PROMPT,
      messages: [
        {
          role: 'user',
          content: `Here is the current Swift app code:\n\n${codeToSend}\n\nUser request: ${message.trim()}`,
        },
      ],
    });

    const code = apiMessage.content
      .filter(block => block.type === 'text')
      .map(block => block.text)
      .join('');

    return res.json({ code, model: apiMessage.model, usage: apiMessage.usage });
  } catch (err) {
    console.error('[iterate] Anthropic error:', err.message);

    if (err.status === 429) {
      return res.status(429).json({ error: 'AI rate limit reached. Please try again shortly.' });
    }

    return res.status(500).json({ error: 'Failed to update app. Please try again.' });
  }
});

module.exports = router;
