import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { hardenPrompt } from "./prompts.js";

export async function runHardenAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  return runPhase(agentLabels.harden, hardenPrompt(drop), options);
}
