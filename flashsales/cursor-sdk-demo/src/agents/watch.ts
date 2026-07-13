import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { watchPrompt } from "./prompts.js";

export async function runWatchAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  return runPhase(agentLabels.watch, watchPrompt(drop), {
    ...options,
    runtime: options.runtime ?? "cloud",
  });
}
