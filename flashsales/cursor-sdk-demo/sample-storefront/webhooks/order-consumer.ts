/**
 * Synchronous webhook consumer — will backpressure under order flood.
 * Hardening agent should propose queue/buffer pattern.
 */
import fs from "node:fs";

export function handleOrderWebhook(payload: Record<string, unknown>) {
  // Blocks on ERP sync — no queue, no retry
  const orderId = payload.id;
  fs.writeFileSync(
    `./tmp/order-${orderId}.json`,
    JSON.stringify(payload, null, 2),
  );
  syncToErp(payload);
  sendConfirmationEmail(payload);
  updateAnalytics(payload);
}

function syncToErp(_payload: Record<string, unknown>) {
  // Simulated slow ERP call
}

function sendConfirmationEmail(_payload: Record<string, unknown>) {}

function updateAnalytics(_payload: Record<string, unknown>) {}
