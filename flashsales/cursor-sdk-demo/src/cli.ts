#!/usr/bin/env node
import "./config.js"; // loads .env before anything else
import { reconnectToRun } from "./lib/agent-client.js";
import { runPrepAgent } from "./agents/prep.js";
import { runRegisterAgent } from "./agents/register.js";
import { runReviewAgent } from "./agents/review.js";
import { runVerifyAgent } from "./agents/verify.js";
import { runWatchAgent } from "./agents/watch.js";
import { runReadinessLoop } from "./orchestrator.js";
import type { DemoOptions, ReadinessPhase } from "./types.js";

const HELP = `
Flash-Sale Readiness Demo — Cursor SDK

Usage:
  pnpm demo <command> [options]

Commands:
  register   T-14d  Drop Registration & Pre-Scale agent
  prep       T-3d   Prep agent — strengthen before the sale
  verify     T-1d   Inventory Reconciliation & Go/No-Go agent
  monitor    T-0    Monitor agent — babysit during the sale
  review     T+1d   Post-Drop Review & Post-Mortem agent
  loop       Run all five phases in sequence
  reconnect  Reconnect to a durable run: reconnect <runId> <agentId>

Options:
  --dry-run       Print prompts without calling the SDK
  --local         Force local runtime (sample-storefront cwd)
  --cloud         Force cloud runtime (requires CLOUD_REPO_URL)

Environment:
  CURSOR_API_KEY   Required (except --dry-run)
  CURSOR_MODEL     Default: composer-2.5
  CLOUD_REPO_URL   Cloud repo to clone
  RUNTIME          local | cloud

Examples:
  pnpm demo register --dry-run
  pnpm demo prep --local
  pnpm demo monitor --local
  pnpm demo loop
  pnpm demo reconnect run_abc bc-xyz123

Or from flashsales/:
  ./start-demo prep
  ./start-demo monitor
`.trim();

function parseOptions(args: string[]): DemoOptions {
  return {
    dryRun: args.includes("--dry-run"),
    runtime: args.includes("--cloud")
      ? "cloud"
      : args.includes("--local")
        ? "local"
        : undefined,
  };
}

const runners: Record<
  ReadinessPhase,
  (options: DemoOptions) => Promise<unknown>
> = {
  register: runRegisterAgent,
  prep: runPrepAgent,
  verify: runVerifyAgent,
  watch: runWatchAgent,
  review: runReviewAgent,
};

/** Friendly aliases → canonical phase */
function resolveCommand(command: string): string {
  if (command === "monitor") return "watch";
  return command;
}

async function main(): Promise<void> {
  const [, , command, ...rest] = process.argv;

  if (!command || command === "help" || command === "--help") {
    console.log(HELP);
    return;
  }

  const options = parseOptions(rest);

  if (command === "loop") {
    await runReadinessLoop(options);
    return;
  }

  if (command === "reconnect") {
    const [runId, agentId] = rest.filter((a) => !a.startsWith("--"));
    if (!runId || !agentId) {
      console.error("Usage: pnpm demo reconnect <runId> <agentId>");
      process.exit(1);
    }
    await reconnectToRun(runId, agentId);
    return;
  }

  const phase = resolveCommand(command) as ReadinessPhase;
  const runner = runners[phase];
  if (!runner) {
    console.error(`Unknown command: ${command}\n`);
    console.log(HELP);
    process.exit(1);
  }

  await runner(options);
}

main().catch((err) => {
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
});
