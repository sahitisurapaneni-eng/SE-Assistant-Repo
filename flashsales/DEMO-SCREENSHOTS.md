# Demo Screenshots Cheat Sheet

**How to use this:** Look at the picture. Say the **Show this** line out loud (or close to it). That’s your talking point.

Tip: Put this next to you while presenting. You don’t need to understand the code — just what the picture means for the merchant.

---

### Slide 1 — Title
![Title slide](presenter-screenshots/slide-01-title.png)

**Show this:** This is the whole story in one slide: Shopify handles the hard flash-sale infrastructure, and Cursor agents handle the checklist work your team still has to do.

---

### Slide 2 — The Problem
![Problem slide](presenter-screenshots/slide-02-problem.png)

**Show this:** A flash sale is basically a planned stampede. These four boxes are what usually breaks — too much traffic, selling out stock twice, bots winning the inventory, and your own apps choking under pressure.

![Missing registrations](presenter-screenshots/demo-02-missing-registrations.png)

**Show this:** This folder is empty on purpose — nobody submitted the “hey Shopify, big sale coming, please scale us up” paperwork. That’s often the most preventable miss, and an agent can create that paperwork for you weeks ahead.

![Inventory drift](presenter-screenshots/demo-02-inventory-drift.png)

**Show this:** Your warehouse system says you have 120 units, but Shopify thinks you only have 118. If you don’t catch that before the sale, you’ve already got a messy day. An agent can spot the mismatch for you.

![Cart API no retry](presenter-screenshots/demo-02-cart-api-no-retry.png)

**Show this:** This is storefront code that gives up the first time Shopify says “slow down.” During a flash sale that happens a lot — so buyers fail for a dumb reason. An agent can find this and fix it.

![Webhook backpressure](presenter-screenshots/demo-02-webhook-backpressure.png)

**Show this:** When orders flood in, this system tries to process everything immediately with no waiting line. It’ll choke. An agent flags that and suggests putting a buffer in front so nothing gets lost.

---

### Slide 3 — The Reframe
![Mental model slide](presenter-screenshots/slide-03-mental-model.png)

**Show this:** Left side (green): Shopify already solved the scary infrastructure. Right side (purple): your team still owns prep, monitoring, and cleanup — the checklist work. That’s what we wrap in Cursor agents.

---

### Slide 4 — The Solution (agent loop)
![Solution slide](presenter-screenshots/slide-04-solution.png)

**Show this:** One repeatable playbook: book the sale early → strengthen the code → double-check inventory & go/no-go → watch live → write the post-mortem. Agents run that playbook for you so humans don’t have to remember it under pressure.

![Agent CLI map](presenter-screenshots/demo-04-agent-loop-tree.png)

**Show this:** Each step of that playbook is just a button/command we can run — Register, Harden, Verify, Watch, Review. You’re not asking engineers to “remember the runbook”; you run the step and it does the work.

![Agent client SDK code](presenter-screenshots/demo-04-agent-client.png)

**Show this:** This is the real “wiring” — a short recipe that starts an agent, gives it the job, and watches the result. You don’t need to read the code; just know this is how the playbook becomes automation, not a Slack thread.

---

### Slide 5 — Modernize without lights off
![Modernize slide](presenter-screenshots/slide-05-modernize.png)

**Show this:** Merchants can’t pause the business to rebuild. Same agent approach helps keep today’s site healthy *and* move to Shopify bit by bit — in parallel, not “after the fires stop.”

---

### Slide 6 — Takeaway → live demo
![Takeaway slide](presenter-screenshots/slide-06-takeaway.png)

**Show this:** Punchline: Shopify removes the crisis, Cursor agents remove the busywork. Next we actually run one of those agents live.

![SDK demo folder](presenter-screenshots/demo-01-sdk-demo-tree.png)

**Show this:** This folder is our practice store. Left side = the automated helpers. Right side = a fake merchant site with the gaps we just talked about, so you can see the agents do real work.

![Terminal transition](presenter-screenshots/demo-06-transition-terminal.png)

**Show this:** We leave the slides and start the first step — “Register.” In the room you can say: “Now watch it create the missing sale-prep paperwork we just showed was empty.”

---

## Ultra-short version (if you freeze)

1. **Title** — Shopify = infrastructure. Cursor = checklist automation.  
2. **Problem** — Four ways drops break: traffic, oversell, bots, fragile apps.  
3. **Gaps** — Empty paperwork · wrong inventory counts · brittle checkout code · no order waiting line.  
4. **Reframe** — Shopify owns the crisis; your team owns readiness.  
5. **Loop** — Prep early → fix code → go/no-go → watch live → learn after.  
6. **Close** — Then run it live so they feel it, not just hear it.
