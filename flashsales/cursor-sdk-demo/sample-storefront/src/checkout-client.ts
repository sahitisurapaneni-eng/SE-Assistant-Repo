/**
 * Checkout client — no jitter on retries; fails under flash-sale 429 storms.
 */
export async function createCheckout(cartId: string) {
  let attempts = 0;
  while (attempts < 3) {
    const res = await fetch("/api/checkout/create", {
      method: "POST",
      body: JSON.stringify({ cartId }),
    });
    if (res.status === 429) {
      attempts++;
      await new Promise((r) => setTimeout(r, 1000 * attempts));
      continue;
    }
    return res.json();
  }
  throw new Error("Checkout creation failed after retries");
}
