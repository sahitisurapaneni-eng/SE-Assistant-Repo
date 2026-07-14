import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import type { DropConfig, RuntimeMode } from "./types.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const demoRoot = path.resolve(__dirname, "..");

export const paths = {
  demoRoot,
  sampleStorefront: path.join(demoRoot, "sample-storefront"),
};

/** Load cursor-sdk-demo/.env into process.env (does not override existing vars). */
export function loadEnvFile(): void {
  const envPath = path.join(demoRoot, ".env");
  if (!fs.existsSync(envPath)) return;

  for (const line of fs.readFileSync(envPath, "utf8").split("\n")) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#")) continue;
    const eq = trimmed.indexOf("=");
    if (eq <= 0) continue;
    const key = trimmed.slice(0, eq).trim();
    let value = trimmed.slice(eq + 1).trim();
    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }
    if (process.env[key] === undefined) {
      process.env[key] = value;
    }
  }
}

loadEnvFile();

export function getApiKey(): string {
  const key = process.env.CURSOR_API_KEY?.trim();
  if (!key || key === "your_key_here" || key === "cursor_...") {
    throw new Error(
      "CURSOR_API_KEY is missing or still a placeholder.\n" +
        "1. Get a key: https://cursor.com/dashboard/integrations\n" +
        "2. Copy .env.example to .env\n" +
        "3. Paste your real key after CURSOR_API_KEY=\n" +
        "   Then run: pnpm demo watch --local",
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
  id: "drop-2026-07-27-sneaker-city-pack",
  name: "Limited Edition Sneaker Drop",
  scheduledAt: "2026-07-27T18:00:00Z",
  leadDays: 14,
  skus: ["SNK-LE-001", "SNK-LE-002", "SNK-LE-003"],
  channel: "#drops",
};

export const agentLabels = {
  register: "Drop Registration & Pre-Scale",
  prep: "Prep agent (strengthen before the sale)",
  verify: "Inventory Reconciliation & Go/No-Go",
  watch: "Monitor agent (babysit during the sale)",
  review: "Post-Drop Review & Post-Mortem",
} as const;
