import path from "node:path";
import { fileURLToPath } from "node:url";
import type { DropConfig, RuntimeMode } from "./types.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const demoRoot = path.resolve(__dirname, "..");

export const paths = {
  demoRoot,
  sampleStorefront: path.join(demoRoot, "sample-storefront"),
};

export function getApiKey(): string {
  const key = process.env.CURSOR_API_KEY?.trim();
  if (!key) {
    throw new Error(
      "CURSOR_API_KEY is required. Copy .env.example to .env or export the variable.",
    );
  }
  return key;
}

export function getModelId(): string {
  return process.env.CURSOR_MODEL?.trim() || "composer-2.5";
}

export function getRuntimeMode(): RuntimeMode {
  const mode = process.env.RUNTIME?.trim().toLowerCase();
  if (mode === "cloud") return "cloud";
  return "local";
}

export function getCloudRepo() {
  return {
    url:
      process.env.CLOUD_REPO_URL?.trim() ||
      "https://github.com/shopify-playground/se-assistant",
    startingRef: process.env.CLOUD_REPO_REF?.trim() || "main",
  };
}

/** Demo drop used across all agent scripts — matches sample-storefront/drops/calendar.json */
export const demoDrop: DropConfig = {
  id: "drop-2026-07-27-limited-edition",
  name: "Limited Edition Guitar Drop",
  scheduledAt: "2026-07-27T18:00:00Z",
  leadDays: 14,
  skus: ["GTR-LE-001", "GTR-LE-002", "GTR-LE-003"],
  channel: "#drops",
};

export const agentLabels = {
  register: "Drop Registration & Pre-Scale",
  harden: "Resilience Hardening",
  verify: "Inventory Reconciliation & Go/No-Go",
  watch: "Live Drop Monitor & Abuse Watch",
  review: "Post-Drop Review & Post-Mortem",
} as const;
