import Anthropic from '@anthropic-ai/sdk';
import { Project } from '@/store/projectStore';

const client = new Anthropic({
  apiKey: process.env.EXPO_PUBLIC_ANTHROPIC_API_KEY ?? '',
});

const SYSTEM_PROMPT = `You are an expert React Native and Expo developer. Your job is to generate complete, working React Native apps based on user descriptions.

Rules:
- Output ONLY the complete App.tsx source code (no markdown, no explanation, no triple backticks)
- Use React Native core components (View, Text, TouchableOpacity, ScrollView, FlatList, TextInput, StyleSheet)
- Use hooks (useState, useEffect, useCallback, useMemo)
- Include a complete StyleSheet at the bottom
- Use a dark background (#0A0A0F) with purple accents (#7C3AED) unless the user specifies otherwise
- Make the UI beautiful, modern, and polished
- Handle edge cases gracefully
- Keep the code in a single file
- Do NOT use any external libraries beyond React Native core and @expo/vector-icons
- Export default a functional component named App`;

const ITERATION_SYSTEM_PROMPT = `You are an expert React Native developer. Your job is to update existing React Native app code based on user change requests.

Rules:
- Output ONLY the complete updated App.tsx source code (no markdown, no explanation, no triple backticks)
- Preserve all existing functionality unless asked to remove it
- Make only the changes the user requested
- Keep the same coding style and structure as the original
- Do NOT use any external libraries beyond React Native core and @expo/vector-icons`;

function extractAppName(prompt: string): string {
  const words = prompt.split(' ').slice(0, 4).join(' ');
  return words.charAt(0).toUpperCase() + words.slice(1);
}

function generateId(): string {
  return Math.random().toString(36).slice(2) + Date.now().toString(36);
}

export async function generateApp(prompt: string): Promise<Project> {
  const message = await client.messages.create({
    model: 'claude-sonnet-4-6',
    max_tokens: 4096,
    system: SYSTEM_PROMPT,
    messages: [
      {
        role: 'user',
        content: `Build this app: ${prompt}`,
      },
    ],
  });

  const code = message.content
    .filter((block) => block.type === 'text')
    .map((block) => (block as { type: 'text'; text: string }).text)
    .join('');

  const now = Date.now();
  return {
    id: generateId(),
    name: extractAppName(prompt),
    prompt,
    code,
    status: 'ready',
    createdAt: now,
    updatedAt: now,
    chat: [],
  };
}

export async function iterateOnApp(currentCode: string, userMessage: string): Promise<string> {
  const message = await client.messages.create({
    model: 'claude-sonnet-4-6',
    max_tokens: 4096,
    system: ITERATION_SYSTEM_PROMPT,
    messages: [
      {
        role: 'user',
        content: `Here is the current App.tsx code:\n\n${currentCode}\n\nUser request: ${userMessage}`,
      },
    ],
  });

  return message.content
    .filter((block) => block.type === 'text')
    .map((block) => (block as { type: 'text'; text: string }).text)
    .join('');
}
