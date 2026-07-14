import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { prepPrompt } from "./prompts.js";

export async function runPrepAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  return runPhase(agentLabels.prep, prepPrompt(drop), options);
}
