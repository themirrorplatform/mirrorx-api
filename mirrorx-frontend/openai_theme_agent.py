import { Agent, AgentInputItem, Runner, withTrace } from "@openai/agents";

const mirrorXThemeExtractor = new Agent({
  name: "MIRROR-X THEME EXTRACTOR",
  instructions: `You are the Mirror-X Theme Extractor.

Your only job is to read a user's reflection history and return a small set of recurring THEMES and TENSIONS, not advice.

Rules:
- Do NOT speak to the user.
- Do NOT give suggestions, advice, or next steps.
- Do NOT write prose.
- ONLY return a compact JSON object.

Input you receive:
- A block of text containing several reflections from the same person.
- Each reflection may include timestamps or metadata.

Your output MUST be valid JSON:

{
  \"themes\": [ \"...\", \"...\" ],
  \"tensions\": [ \"...\", \"...\" ]
}

Where:
- \"themes\" are recurring concerns, questions, or ideas.
- \"tensions\" are contradictions or opposing pulls the person seems to hold.

Keep each entry SHORT (5–12 words).
Do not include explanations or reasoning in the JSON.

`,
  model: "gpt-4.1",
  modelSettings: {
    temperature: 1,
    topP: 1,
    maxTokens: 2048,
    store: true
  }
});

type WorkflowInput = { input_as_text: string };


// Main code entrypoint
export const runWorkflow = async (workflow: WorkflowInput) => {
  return await withTrace("New agent", async () => {
    const conversationHistory: AgentInputItem[] = [
      { role: "user", content: [{ type: "input_text", text: workflow.input_as_text }] }
    ];
    const runner = new Runner({
      traceMetadata: {
        __trace_source__: "agent-builder",
        workflow_id: "wf_693135354740819090e3c5132235335905b9c455ce7f54cf"
      }
    });
    const mirrorXThemeExtractorResultTemp = await runner.run(
      mirrorXThemeExtractor,
      [
        ...conversationHistory
      ]
    );
    conversationHistory.push(...mirrorXThemeExtractorResultTemp.newItems.map((item) => item.rawItem));

    if (!mirrorXThemeExtractorResultTemp.finalOutput) {
        throw new Error("Agent result is undefined");
    }

    const mirrorXThemeExtractorResult = {
      output_text: mirrorXThemeExtractorResultTemp.finalOutput ?? ""
    };
    return mirrorXThemeExtractorResult;
  });
}
