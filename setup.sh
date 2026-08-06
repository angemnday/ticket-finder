#!/bin/bash
# Creates the Olivia Dean ticket monitor files. Run from inside ~/ticket-finder
set -e
mkdir -p config prompts

cat > README.md <<'CLAUDE_EOF_MARKER'
# Olivia Dean @ MSG — resale ticket monitor

Watches resale marketplaces for **Olivia Dean, Madison Square Garden, Fri Aug 14
2026, 8:00 PM** (*The Art of Loving Live*, w/ Baby Rose) and Slack-DMs
[@Ange](https://hedralworkspace.slack.com/team/U0B3F69TJ7L) (`U0B3F69TJ7L`).

Two independent schedules:

| Run | Cadence (America/New_York) | Behavior |
|---|---|---|
| **Price digest** | 9:00am, 1:00pm, 9:00pm daily | Always DMs: average price, lowest price, which site had the lowest, per-site breakdown, move since last run |
| **Sub-$150 alert** | every 2 hours | DMs **only** when a verified 8/14 seat is under $150 — silent otherwise |

Both are Claude Code Routines (scheduled triggers). Each firing starts a fresh
session that reads its prompt from this repo, so editing
`prompts/digest.md` or `prompts/price-alert.md` changes agent behavior on the
next run — no need to recreate the schedule.

## Layout

```
config/event.json      pinned event, marketplace URLs, $150 threshold, decoy URLs
prompts/digest.md      the 3x-daily digest run
prompts/price-alert.md the every-2-hours sub-$150 run
```

## How prices are actually obtained

**The resale sites are not reachable from this environment.** The agent proxy
answers `403` to `CONNECT` for `stubhub.com`, `seatgeek.com`, `vividseats.com`
and `tickpick.com` under the current network policy, so scraping — curl,
WebFetch, Playwright — cannot work here. Verified 2026-08-06.

So the monitor reads prices out of **`WebSearch` result snippets**, which the
marketplaces populate with live get-in and average prices. This works and was
tested, with real limits worth knowing:

- Snippet figures lag the live listing page by minutes to hours.
- Coverage varies per run; some marketplaces will be missing from some runs.
- You get get-in and average prices, **not** the full listing table — so
  "lowest" means lowest advertised get-in, not a guaranteed purchasable seat.

To upgrade to exact live data, allowlist the five marketplace hosts in the
environment's network policy, then have the runs fetch the listing pages
directly; the prompts note where that swap goes. A marketplace API key
(SeatGeek's Platform API, or TickPick's feed) would be steadier still.

## Two traps the prompts guard against

1. **Multiple MSG dates.** Olivia Dean also plays MSG 8/15 and 8/18 2026.
   Cross-date price bleed is the easiest way to get a wrong "lowest".
2. **Parking passes.** Every marketplace lists 8/14 parking as its own event at
   ~$30. Unfiltered, that fires the $150 alert on day one, every day.

Both decoy URL sets are enumerated in `config/event.json` under
`must_not_count`.

## Baseline (2026-08-06)

Get-in **$309** (TickPick, lowest of five), range seen $281–$348, average
**$1,187** (Vivid Seats). The $150 threshold sits well under the cheapest seat
on the market, so expect the alert to stay quiet unless resale collapses near
the date.

## Changing things

- **Threshold** — `alert.threshold_usd` in `config/event.json`, and the figure
  quoted in `prompts/price-alert.md`.
- **Digest times / alert cadence** — stored in the Routines, not this repo.
  Cron is evaluated in **UTC**; in August, New York is EDT (UTC−4), so
  9am/1pm/9pm ET is `3 1,13,17 * * *`. This breaks if it is still running past
  the Nov 1 2026 DST shift — irrelevant for an August show, but note it if the
  repo is reused.
- **Stopping** — delete the Routines. They otherwise keep firing past the show.
CLAUDE_EOF_MARKER

cat > config/event.json <<'CLAUDE_EOF_MARKER'
{
  "event": {
    "artist": "Olivia Dean",
    "tour": "The Art of Loving Live",
    "support": "Baby Rose",
    "venue": "Madison Square Garden",
    "city": "New York, NY",
    "date_local": "2026-08-14",
    "doors_local": "20:00",
    "timezone": "America/New_York"
  },

  "alert": {
    "threshold_usd": 150,
    "comment": "DM immediately if any all-in listing for the 8/14 event is under this."
  },

  "digest_times_local": ["09:00", "13:00", "21:00"],
  "slack_dm_user_id": "U0B3F69TJ7L",

  "resale_sources": [
    {
      "name": "StubHub",
      "url": "https://www.stubhub.com/olivia-dean-new-york-tickets-8-14-2026/event/159871321"
    },
    {
      "name": "SeatGeek",
      "url": "https://seatgeek.com/olivia-dean-tickets/new-york-new-york-madison-square-garden-2026-08-14-8-pm/concert/17906870"
    },
    {
      "name": "Vivid Seats",
      "url": "https://www.vividseats.com/olivia-dean-tickets-new-york-madison-square-garden-8-14-2026--concerts-pop/production/6299809"
    },
    {
      "name": "TickPick",
      "url": "https://www.tickpick.com/buy-olivia-dean-tickets-madison-square-garden-8-14-26-8pm/7561737/"
    },
    {
      "name": "Gametime",
      "url": "https://gametime.co/concert/olivia-dean-tickets/8-14-2026-new-york-ny-madison-square-garden/events/69175ca2f2dfb3a78867f504"
    }
  ],

  "must_not_count": {
    "comment": "Olivia Dean plays MSG more than once in Aug 2026, and every marketplace lists parking separately. These are the exact decoys to reject - a $30 'ticket' is always a parking pass.",
    "other_dates": [
      "https://www.vividseats.com/olivia-dean-tickets-new-york-madison-square-garden-8-15-2026--concerts-pop/production/6314520",
      "https://www.vividseats.com/olivia-dean-tickets-new-york-madison-square-garden-8-18-2026--concerts-pop/production/6316959",
      "https://seatgeek.com/olivia-dean-tickets/new-york-new-york-madison-square-garden-2026-08-18-8-pm/concert/17917395"
    ],
    "parking_only": [
      "https://www.stubhub.com/parking-passes-only-olivia-dean-new-york-tickets-8-14-2026/event/159871327/",
      "https://www.vividseats.com/olivia-dean-parking-tickets-new-york-madison-square-garden-parking-8-14-2026/production/6299810"
    ]
  },

  "baseline_observed_2026-08-06": {
    "comment": "First reading, for trend context. Get-in prices, before fees unless noted.",
    "lowest_get_in_usd": 309,
    "lowest_get_in_source": "TickPick",
    "range_seen_usd": [281, 348],
    "average_usd": 1187,
    "average_source": "Vivid Seats"
  }
}
CLAUDE_EOF_MARKER

cat > prompts/digest.md <<'CLAUDE_EOF_MARKER'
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
CLAUDE_EOF_MARKER

cat > prompts/price-alert.md <<'CLAUDE_EOF_MARKER'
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
CLAUDE_EOF_MARKER

echo "Wrote: README.md config/event.json prompts/digest.md prompts/price-alert.md"
