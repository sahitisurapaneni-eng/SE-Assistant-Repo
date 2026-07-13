import { Agent, CursorAgentError, type SDKAgent } from "@cursor/sdk";
import {
  demoDrop,
  getApiKey,
  getCloudRepo,
  getModelId,
  getRuntimeMode,
  paths,
} from "../config.js";
import type { DemoOptions, DropConfig, RuntimeMode } from "../types.js";
import { streamRunToConsole } from "./stream.js";

export interface CreateAgentOptions {
  runtime?: RuntimeMode;
  autoCreatePR?: boolean;
  label?: string;
}

export async function createReadinessAgent(
  options: CreateAgentOptions = {},
): Promise<SDKAgent> {
  const runtime = options.runtime ?? getRuntimeMode();
  const apiKey = getApiKey();
  const model = { id: getModelId() };

  if (runtime === "cloud") {
    const repo = getCloudRepo();
    return Agent.create({
      apiKey,
      model,
      cloud: {
        repos: [repo],
        autoCreatePR: options.autoCreatePR ?? true,
        skipReviewerRequest: true,
      },
    });
  }

  return Agent.create({
    apiKey,
    model,
    local: {
      cwd: paths.sampleStorefront,
      settingSources: [],
    },
  });
}

export async function runPhase(
  phase: string,
  prompt: string,
  options: DemoOptions = {},
): Promise<{ agentId: string; runId: string; status: string; prUrl?: string }> {
  const drop = options.drop ?? demoDrop;
  const runtime = options.runtime ?? getRuntimeMode();

  if (options.dryRun) {
    console.log(`\n── ${phase} (dry run) ──`);
    console.log(`Runtime: ${runtime}`);
    console.log(`Drop: ${drop.name} (${drop.leadDays} days out)`);
    console.log("\nPrompt:\n");
    console.log(prompt);
    return {
      agentId: "dry-run-agent",
      runId: "dry-run",
      status: "dry-run",
    };
  }

  await using agent = await createReadinessAgent({
    runtime,
    autoCreatePR: phase !== "watch",
  });

  console.log(`\n── ${phase} ──`);
  console.log(`Agent: ${agent.agentId}`);
  console.log(`Runtime: ${runtime}`);
  console.log(`Drop: ${drop.name}\n`);

  const run = await agent.send(prompt);
  console.log(`Run: ${run.id}`);

  await streamRunToConsole(run);
  const result = await run.wait();

  if (result.status === "error") {
    throw new Error(`${phase} run failed (${run.id})`);
  }

  const prUrl = result.git?.branches?.[0]?.prUrl;
  if (prUrl) {
    console.log(`\nPR: ${prUrl}`);
  }

  return {
    agentId: agent.agentId,
    runId: run.id,
    status: result.status,
    prUrl,
  };
}

export async function reconnectToRun(
  runId: string,
  agentId: string,
): Promise<void> {
  const apiKey = getApiKey();
  const runtime = agentId.startsWith("bc-") ? "cloud" : "local";

  console.log(`\nReconnecting to run ${runId} (${runtime})…\n`);

  try {
    const run = await Agent.getRun(runId, {
      apiKey,
      runtime,
      agentId,
      ...(runtime === "local" ? { cwd: paths.sampleStorefront } : {}),
    });

    if (run.supports("stream")) {
      await streamRunToConsole(run);
    }

    const result = await run.wait();
    console.log(`\nStatus: ${result.status}`);

    const prUrl = result.git?.branches?.[0]?.prUrl;
    if (prUrl) {
      console.log(`PR: ${prUrl}`);
    }
  } catch (err) {
    if (err instanceof CursorAgentError) {
      throw new Error(
        `Could not reconnect: ${err.message} (retryable=${err.isRetryable})`,
      );
    }
    throw err;
  }
}

export { CursorAgentError };
