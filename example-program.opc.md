# Program

> Example: solo AI-tools consultant. Fill in your own numbers and offers.

## Goal

- Close 2 retainer clients at ¥15,000/month each within 90 days, moving monthly recurring revenue from ¥8,000 to ¥38,000.
- Reduce weekly founder time on low-leverage admin (scheduling, proposal formatting, follow-up) from 12 hours to under 4 hours through reusable templates and assistant automation.

## Constraints

- Delivery quality must not degrade: existing clients receive the same turnaround standard during any expansion phase.
- Only one active experiment per autoresearch iteration — do not simultaneously redesign offer and outreach channel.
- No dependency on platforms where the founder has no control over reach or pricing.

## Core Axes

- Offer strength: can a cold prospect understand the offer, the outcome, and the price in under 60 seconds?
- Revenue throughput: how quickly does a lead move from first contact to signed contract?
- Delivery reliability: are commitments met on time with no founder panic?
- Founder leverage: is the founder spending time on work only they can do?
- Automation readiness: can the assistant handle recurring tasks without re-explaining context each time?

## Signals

- Monthly recurring revenue (MRR): current ¥8,000, target ¥38,000 in 90 days.
- Pipeline value: sum of open opportunities weighted by close probability.
- Lead response time: hours from first contact to first reply.
- Follow-up completion rate: percentage of logged actions completed within their deadline.
- Proposal reuse rate: fraction of new proposals built from an existing template rather than from scratch.
- Founder hours on admin per week: current 12 h, target < 4 h.

## Near-Term Priorities

- Priority 1: Sharpen the offer one-liner and pricing page so every prospect conversation starts from clarity, not explanation.
- Priority 2: Build a pipeline tracker with stage, value, next step, and deadline for every open opportunity.
- Priority 3: Create a follow-up template library that covers first reply, proposal send, and post-call summary so no lead goes cold by accident.

## Current Monetization Model

- What is being sold: AI workflow audit + 4-week implementation sprint for small business operators.
- To whom: solo founders and two-person teams who waste time on manual reporting, scheduling, and content reformatting.
- At what price: ¥15,000/month retainer after a ¥3,800 diagnostic session.
- Through which channel: warm referral from past clients and LinkedIn DMs to a curated list of 40 target accounts.

## Current Bottlenecks

- Bottleneck 1: offer language is vague — prospects ask "what exactly do you do?" before agreeing to a discovery call.
- Bottleneck 2: no systematic follow-up — leads who did not reply to the first proposal are rarely contacted again.
- Bottleneck 3: proposals are written from scratch each time, costing 3–4 hours per prospect.

## Autoresearch Activation Conditions

`program.md` defines the goal but does not trigger iteration automatically. To enter the loop:

1. A continuous-loop agent (e.g., `sh scripts/autoresearch-loop.sh -n 5 --resume-last`)
2. A mechanical metric: `sh scripts/autoresearch-metric.sh`
3. A guard: `make smoke`
4. A scope: `SKILL.md, program.md, autoresearch/*, assets/templates/*, references/opc-autoresearch.md`

When all four are in place the loop can propose, execute, measure, and keep or discard changes automatically.
