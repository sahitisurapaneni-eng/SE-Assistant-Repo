import { agentLabels, demoDrop } from "./config.js";
import { runHardenAgent } from "./agents/harden.js";
import { runRegisterAgent } from "./agents/register.js";
import { runReviewAgent } from "./agents/review.js";
import { runVerifyAgent } from "./agents/verify.js";
import { runWatchAgent } from "./agents/watch.js";
import type { AgentRunSummary, DemoOptions, ReadinessPhase } from "./types.js";

const phases: ReadinessPhase[] = [
  "register",
  "harden",
  "verify",
  "watch",
  "review",
];

const runners = {
  register: runRegisterAgent,
  harden: runHardenAgent,
  verify: runVerifyAgent,
  watch: runWatchAgent,
  review: runReviewAgent,
} as const;

export async function runReadinessLoop(
  options: DemoOptions = {},
): Promise<AgentRunSummary[]> {
  const drop = options.drop ?? demoDrop;
  const summaries: AgentRunSummary[] = [];

  console.log("Flash-Sale Readiness Loop");
  console.log("=========================");
  console.log(`Drop: ${drop.name}`);
  console.log(`Phases: ${phases.join(" → ")}\n`);

  for (const phase of phases) {
    const result = await runners[phase](options);
    summaries.push({
      phase,
      agentId: result.agentId,
      runId: result.runId,
      status: result.status,
      prUrl: result.prUrl,
    });
    console.log(`\n✓ ${agentLabels[phase]} — ${result.status}\n`);
  }

  return summaries;
}

export { phases, runners };
