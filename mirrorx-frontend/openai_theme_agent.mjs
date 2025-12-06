import dotenv from 'dotenv';
import OpenAI from "openai";

// Load the repository .env (one level up) so the runner can use the same keys
dotenv.config({ path: new URL('../.env', import.meta.url).pathname });

const client = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

console.log('OPENAI_API_KEY present:', !!process.env.OPENAI_API_KEY);

const INSTRUCTIONS = `You are the Mirror-X Theme Extractor.\n\nYour only job is to read a user's reflection history and return a small set of recurring THEMES and TENSIONS, not advice.\n\nRules:\n- Do NOT speak to the user.\n- Do NOT give suggestions, advice, or next steps.\n- Do NOT write prose.\n- ONLY return a compact JSON object.\n\nOutput MUST be valid JSON exactly in this shape:\n{\n  "themes": [ "...", "..." ],\n  "tensions": [ "...", "..." ]\n}\n\nKeep each entry SHORT (5–12 words). Do not include explanations or reasoning in the JSON.`;

export async function runWorkflow(workflow) {
  if (!process.env.OPENAI_API_KEY) {
    throw new Error("OPENAI_API_KEY is not set in the environment");
  }

  const prompt = `${INSTRUCTIONS}\n\nInput:\n${workflow.input_as_text}`;

  const resp = await client.responses.create({
    model: "gpt-4o-mini",
    input: prompt,
    temperature: 0.2,
    max_output_tokens: 800,
  });

  // responses API returns an array of outputs; prefer the first text content
  const output = resp.output?.[0]?.content?.find(c => c.type === "output_text")?.text || resp.output_text || JSON.stringify(resp);

  return { output_text: output };
}
