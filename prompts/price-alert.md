# Sub-$150 alert run — Olivia Dean @ MSG, Aug 14 2026

Fires every 2 hours. Unlike the digest, this run is **silent unless it finds
something**. No "still nothing under $150" messages — that defeats the purpose
of an alert.

## 1. Check

Same sourcing as the digest (see `prompts/digest.md` §1): the resale sites are
blocked over HTTP in this environment, so use `WebSearch`. You only need the
lowest price here, not the average, so one or two searches is usually enough.

## 2. Decide

Send a DM only if **all** of these hold:

1. A listing for the **8/14/2026** MSG show is below the `threshold_usd` in
   `config/event.json` ($150).
2. It is an actual seat — **not a parking pass**, not a different MSG date.
   Cheap listings here are nearly always one of those two. Check before firing.
3. You have not already alerted on the same price from the same site. Read the
   recent DM history with `mcp__Slack__slack_read_channel` first. Re-alert only
   if the price dropped further or a different site undercut it — an alert that
   repeats every 2 hours gets muted, and then it is worthless.

Reality check on the threshold: get-in was **$309** on 2026-08-06, with the
average around $1,187. $150 is roughly half the cheapest seat on the market. It
is a real floor to watch — resale can crater in the last 48 hours when brokers
dump inventory — but expect this run to stay quiet for most of its life. Staying
quiet is correct behavior, not a failure.

## 3. Alert

`mcp__Slack__slack_send_message` to `U0B3F69TJ7L`. Make it act-now short:

- the price, the site, a direct link
- whether that figure is all-in or pre-fee
- section/seat if the snippet gives it
- one line of context (`vs $309 get-in on Aug 6`)

Lead with the number and the link. This message exists to be acted on within
minutes, so nothing should come before those two things.
