import { agentLabels, demoDrop } from "../config.js";
import { runPhase } from "../lib/agent-client.js";
import type { DemoOptions } from "../types.js";
import { registerPrompt } from "./prompts.js";

export async function runRegisterAgent(options: DemoOptions = {}) {
  const drop = options.drop ?? demoDrop;
  return runPhase(agentLabels.register, registerPrompt(drop), options);
}
