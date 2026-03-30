'use strict';

const { Router } = require('express');
const Anthropic = require('@anthropic-ai/sdk');
const { requireAuth } = require('../middleware/auth');

const router = Router();
const anthropic = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY });

const SYSTEM_PROMPT = `You are an expert Swift and SwiftUI developer for iOS 17+.
Your job is to generate complete, working SwiftUI apps based on user descriptions.

Rules:
- Output ONLY the complete Swift source code (no markdown, no explanations, no triple backticks)
- Write a single self-contained Swift file
- Use SwiftUI for all UI (no UIKit unless unavoidable)
- Use modern Swift: async/await, @Observable or ObservableObject, @State, @Binding
- Target iOS 17+ — you may use newer APIs freely
- Use a dark background (#0A0A0F) with purple accents (#7C3AED) unless user specifies otherwise
- Include a complete, beautiful, polished UI
- Handle edge cases and empty states gracefully
- Do NOT import external packages — only use Apple frameworks (SwiftUI, Foundation, Combine, etc.)
- The entry point must be a struct named ContentView conforming to View
- Wrap with a @main App struct named GeneratedApp
- Export as a single .swift file — no separate files needed`;

router.post('/', requireAuth, async (req, res) => {
  const { prompt } = req.body ?? {};

  if (!prompt || typeof prompt !== 'string' || prompt.trim().length === 0) {
    return res.status(400).json({ error: 'prompt is required' });
  }

  if (prompt.length > 2000) {
    return res.status(400).json({ error: 'prompt exceeds 2000 character limit' });
  }

  try {
    const message = await anthropic.messages.create({
      model: 'claude-sonnet-4-6',
      max_tokens: 8192,
      system: SYSTEM_PROMPT,
      messages: [
        {
          role: 'user',
          content: `Build this iOS app: ${prompt.trim()}`,
        },
      ],
    });

    const code = message.content
      .filter(block => block.type === 'text')
      .map(block => block.text)
      .join('');

    return res.json({ code, model: message.model, usage: message.usage });
  } catch (err) {
    console.error('[generate] Anthropic error:', err.message);

    if (err.status === 429) {
      return res.status(429).json({ error: 'AI rate limit reached. Please try again shortly.' });
    }
    if (err.status === 401) {
      return res.status(500).json({ error: 'Server API key is invalid.' });
    }

    return res.status(500).json({ error: 'Failed to generate app. Please try again.' });
  }
});

module.exports = router;
