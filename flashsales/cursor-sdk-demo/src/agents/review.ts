import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { reviewPrompt } from "./prompts.js";

export async function runReviewAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  return runPhase(agentLabels.review, reviewPrompt(drop), options);
}
