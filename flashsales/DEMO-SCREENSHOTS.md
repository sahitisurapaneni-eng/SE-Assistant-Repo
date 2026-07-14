# Demo Screenshots Cheat Sheet

**Demo focus today:** ① **Prep agent** (sneaker drop — fix fragile code + draft PM PRD) → ② **Monitor agent**  
**Close with:** ③ Register · ④ Verify · ⑤ Review (“how Cursor can do more”)

**Scenario:** Limited Edition Sneaker Drop (`SNK-LE-001`…`003`) — SNKRS-style timed launch.

Look at the picture. Say the **Show this** line. You don’t need to understand the code.

---

### Slide 1 — Title
![Title slide](presenter-screenshots/slide-01-title.png)

**Show this:** Shopify handles the hard flash-sale infrastructure. Cursor agents handle the checklist and coding work your team still owns.

---

### Slide 2 — The Problem (set up Prep agent)
![Problem slide](presenter-screenshots/slide-02-problem.png)

**Show this:** Flash sales break in four ways — but for Cursor, park on the last box: **your own apps and APIs choke under pressure.** That’s what Prep agent fixes live.

![Cart API no retry](presenter-screenshots/demo-02-cart-api-no-retry.png)

**Show this:** This storefront code gives up the first time Shopify says “slow down.” During a drop that happens a lot — buyers fail for a dumb reason. **This is demo #1 (Prep agent).**

![Webhook backpressure](presenter-screenshots/demo-02-webhook-backpressure.png)

**Show this:** Orders flood in with no waiting line — the system chokes. Prep agent also flags this. (Glance only if you have 10 seconds.)

---

### Slide 3 — The Reframe
![Mental model slide](presenter-screenshots/slide-03-mental-model.png)

**Show this:** Green = Shopify already solved the scary infrastructure. Purple = your team’s readiness work. Cursor automates the purple column — starting with Prep and live watch.

---

### Slide 4 — Live focus: Prep + Monitor
![Solution slide](presenter-screenshots/slide-04-solution.png)

**Show this:** Two Cursor moments we’re showing live: **Prep agent** finds/fixes brittle code before the sale, and **Monitor agent** keeps monitoring during the sale even if the laptop closes.

![Agent client SDK code](presenter-screenshots/demo-04-agent-client.png)

**Show this:** This is the “wiring” that starts an agent and watches the result. You don’t read the code — just name it: “same Cursor agents, run as automation.”

---

### Slide 5 — Modernize (optional, keep short)
![Modernize slide](presenter-screenshots/slide-05-modernize.png)

**Show this:** Same idea at company scale — keep today’s site healthy while moving to Shopify. Skip or 20 seconds if the room is tight on time.

---

### Slide 6 — Follow-up: how Cursor can do more (③–⑤)
![Takeaway slide](presenter-screenshots/slide-06-takeaway.png)

**Show this:** Close like this: “Today we prove Prep + Monitor. When you’re ready, Cursor also covers the rest of the readiness loop.”

Then name the three follow-ups in plain English:

| # | Agent | Say this |
|---|--------|----------|
| ③ | **Register** | Files the “big sale coming — please scale us” paperwork on time |
| ④ | **Verify** | Catches wrong inventory counts and writes a clear go / no-go |
| ⑤ | **Review** | Drafts the post-sale write-up so the next drop gets smarter |

![Missing registrations](presenter-screenshots/demo-02-missing-registrations.png)

**Show this (tease ③):** Empty sale-prep folder — Register fills this weeks ahead. *We don’t run it live today; it’s the next build.*

![Inventory drift](presenter-screenshots/demo-02-inventory-drift.png)

**Show this (tease ④):** Warehouse says 120, Shopify says 118 — Verify catches that. *Follow-up after Prep/Monitor.*

---

## Live demo order (do this after slide 4 or after slide 6)

![SDK demo folder](presenter-screenshots/demo-01-sdk-demo-tree.png)

**Show this:** Practice store — left = agents, right = fake merchant site with the broken cart code.

![Terminal transition](presenter-screenshots/demo-06-transition-terminal.png)

**Show this:**  
1. Run **Prep agent** — “See it find the fragile cart code and propose a fix.”  
2. Open **`reports/prep-prd.md`** — “Same run drafts a PRD for the internal PM — business impact, decisions to approve, success metrics — no code required.”  
3. Run **Monitor agent** — “This reads the playbook and writes the live status report.”

---

## Ultra-short version (if you freeze)

1. **Title** — Shopify = infrastructure. Cursor = automation on your checklist/code.  
2. **Problem** — Point at **APIs** — your apps break under pressure.  
3. **Reframe** — Shopify owns crisis; Cursor owns readiness automation.  
4. **Live** — Prep agent (fix code) → Monitor agent (durable live monitor).  
5. **Close** — Cursor can also Register, Verify, Review when you expand the loop.

---

## Terminal commands (short version)

You do **not** type into Cursor chat. Use Terminal.

From the `flashsales` folder:

```bash
cd /Users/sahiti/src/github.com/shopify-playground/se-assistant/flashsales
./start-demo prep       # Prep agent → code fixes + prep-prd.md for PM
./start-demo monitor    # Monitor agent → live-status / live-incident
```

That’s the short form. Same as the long `cd …/cursor-sdk-demo` + `pnpm demo prep|watch --local`.

### If something breaks

| Problem | Type this |
|--------|-----------|
| Want prompt only (no API) | `cd cursor-sdk-demo && pnpm demo watch --dry-run` |
| Forgot API key | Open `cursor-sdk-demo/.env` and set `CURSOR_API_KEY=...` |

### Tiny speaking script

1. “I’m not chatting by hand — I’m running the Prep / Monitor agent as a script.”  
2. `./start-demo prep` → open `reports/prep-prd.md` for the PM.  
3. `./start-demo monitor` → open `reports/live-status.md`.
