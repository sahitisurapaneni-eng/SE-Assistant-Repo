/**
 * Cart API client — intentionally missing 429 retry/backoff for demo hardening agent.
 */
const STOREFRONT_TOKEN = process.env.SHOPIFY_STOREFRONT_TOKEN;
const SHOP_DOMAIN = process.env.SHOPIFY_SHOP_DOMAIN;

export async function addToCart(cartId: string, variantId: string, quantity: number) {
  const response = await fetch(
    `https://${SHOP_DOMAIN}/api/2024-10/graphql.json`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Shopify-Storefront-Access-Token": STOREFRONT_TOKEN!,
      },
      body: JSON.stringify({
        query: `
          mutation cartLinesAdd($cartId: ID!, $lines: [CartLineInput!]!) {
            cartLinesAdd(cartId: $cartId, lines: $lines) {
              cart { id totalQuantity }
              userErrors { field message }
            }
          }
        `,
        variables: {
          cartId,
          lines: [{ merchandiseId: variantId, quantity }],
        },
      }),
    },
  );

  if (!response.ok) {
    throw new Error(`Cart API error: ${response.status}`);
  }

  return response.json();
}

export async function getCart(cartId: string) {
  const response = await fetch(
    `https://${SHOP_DOMAIN}/api/2024-10/graphql.json`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Shopify-Storefront-Access-Token": STOREFRONT_TOKEN!,
      },
      body: JSON.stringify({
        query: `
          query getCart($cartId: ID!) {
            cart(id: $cartId) { id totalQuantity }
          }
        `,
        variables: { cartId },
      }),
    },
  );

  return response.json();
}
