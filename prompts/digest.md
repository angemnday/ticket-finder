# Digest run — Olivia Dean @ MSG, Aug 14 2026

Fires at 9:00am, 1:00pm and 9:00pm America/New_York. Produce one Slack DM per run.

## 1. Gather

Read `config/event.json` for the pinned event, the marketplaces, and the decoy
URLs you must reject.

Direct HTTP to the resale sites is **blocked** in this environment (the agent
proxy answers 403 to CONNECT for stubhub.com, seatgeek.com, vividseats.com and
tickpick.com). Do not waste a run on curl or WebFetch against them — they will
fail. Use `WebSearch` instead; the marketplaces publish get-in and average
prices into their search snippets.

Run several searches so one bad snippet cannot skew the result, e.g.:

- `Olivia Dean Madison Square Garden August 14 2026 tickets cheapest price`
- `"Olivia Dean" MSG 8/14/2026 ticket prices average` (site-restricted via
  `allowed_domains` to the five marketplaces)
- one search per marketplace when a site is missing from the general results

## 2. Verify before you believe a number

- **Right date.** Olivia Dean plays MSG on 8/14, 8/15 and 8/18 2026. Only 8/14
  counts. A snippet that does not name the date is not evidence.
- **Not parking.** Every marketplace sells 8/14 parking passes as a separate
  event. Those are the cheap listings. Reject them.
- **Note fees.** Marketplaces quote differently — TickPick shows all-in,
  StubHub and Vivid Seats usually show pre-fee. Say which basis you are
  reporting so the numbers stay comparable run to run.

If fewer than two marketplaces yield a usable price, say so in the DM rather
than reporting a single unverified figure as fact.

## 3. Send the DM

`mcp__Slack__slack_send_message` with `channel_id` = the `slack_dm_user_id` in
the config (`U0B3F69TJ7L`).

Required content:

- **Average price** across the marketplaces that reported one
- **Lowest price**, and **which site it was found on** — linked
- Per-site get-in table so trends are visible
- Change vs. the previous run — read back the last few DMs in the conversation
  with `mcp__Slack__slack_read_channel` and quantify the move (`▼ $22 since
  1pm`). On the first run compare against `baseline_observed_2026-08-06`.
- Days until the show

Keep it short enough to read on a phone lock screen. Lead with the lowest price
— that is the number being tracked.

If any verified listing is under the `threshold_usd`, flag it in the digest too,
but the separate alert run is what handles urgency.
