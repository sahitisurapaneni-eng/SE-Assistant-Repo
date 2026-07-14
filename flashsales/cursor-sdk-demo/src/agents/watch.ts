import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { watchPrompt } from "./prompts.js";

export async function runWatchAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  // Default to local for demos — cloud needs a repo your Cursor SCM can access.
  return runPhase(agentLabels.watch, watchPrompt(drop), {
    ...options,
    runtime: options.runtime ?? "local",
  });
}
