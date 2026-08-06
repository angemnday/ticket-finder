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
