export type RuntimeMode = "local" | "cloud";

export type ReadinessPhase =
  | "register"
  | "harden"
  | "verify"
  | "watch"
  | "review";

export interface DropConfig {
  id: string;
  name: string;
  scheduledAt: string;
  leadDays: number;
  skus: string[];
  channel: string;
}

export interface AgentRunSummary {
  phase: ReadinessPhase;
  agentId: string;
  runId: string;
  status: string;
  prUrl?: string;
}

export interface DemoOptions {
  dryRun?: boolean;
  runtime?: RuntimeMode;
  drop?: DropConfig;
}
