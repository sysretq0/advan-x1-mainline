# MT6789 series consolidation (mt6789-linux)

This branch absorbs the mainline convention of the advan-x1-linux
series (topic directories, cover letters, `patches/series` order,
bindings + driver + DTS companion per topic) while keeping the
completeness of this repository's hardware-tested series. The index
behind the per-topic verdicts was produced 2026-12-25 by syncing
advan-x1-linux `rework/phase3-quirks` (24cf556) onto the same
baseline as this series (`a79543c10b20`) and diffing the applied
trees.

## Rules

- One topic per commit, in dependency order: clk, pinctrl, pwrap,
  pmdomain, soc, watchdog, thermal, gpu, input, leds, adc, spi,
  nvmem, maintainers, cpufreq, display, then the old-only topics.
- Each consolidation commit is proven, not boot-tested: applying
  `patches/series` onto the pinned baseline must produce a tree
  identical to the pre-consolidation applied tree for that topic
  (zero diff), and the board DTB must stay byte-identical. Patch
  boundaries move; content does not.
- Where taking the other series' content would change behavior
  (pwrap arbiter guard, display quirk set, bq25890 quirks, SCP
  remoteproc presence, clk infracfg_ao naming, pmdomain policy,
  DTS node set), the delta is listed in the topic cover letter as
  boot-needed and is not taken silently. Prefer zero-diff old
  content; defer the delta or take it as its own named step.
- `patches/series` is the single application-order file. Cover
  letters (`0000-*.patch`) are documentation, never applied.
  Scripts and CI apply patches in series order.
- Patch authorship inside reshaped patches is kept as-is until the
  author-identity decision is made; repository commits are
  CoreShift, GPG-signed.

## Parked topics

Where neither series is mainline-shaped, the topic is documented
and parked instead of rewritten untested:

- The patches stay in the series, applied and building, re-homed
  into a topic directory like everything else. They are
  hardware-proven; the phone needs them.
- The cover letter states plainly what is not mainline-shaped,
  what a proper version would need, and the unpark trigger.
- Parked topics are frozen except for mechanical rebase-conflict
  resolution, noted as such. No opportunistic fixes during a
  rebase: that is how untested changes enter proven code.
- Parked topics never block consolidation of other topics.

Parked at the start: modem/CCCI (unparks when a wwan-framework
story is designed), connsys (unparks when the mt76 vs vendor
scaffolding decision is made), audio in its interleaved form,
media jpeg/vdec, RTC 1968 epoch (unparks on upstream discussion),
pmdomain keep-active policy and the generic core.c change.

## Status

- Scaffolding: series file, this document, scripts/CI on series
  order. No patch content moved.
- Done: clk (15 patches + cover), pinctrl (3 + cover, eint fix
  moved in), pwrap (2 + cover; arbiter guard and MT6366 slave
  support deferred in cover letter), pmdomain (7 + cover;
  keep-active and generic core.c change parked), soc (3 +
  cover; clkbuf hunks regenerated for series position),
  watchdog (1 + cover), thermal (5 + cover; LVTS CALSCALE,
  binding name and PMIC driver variant deferred). All
  zero-diff proven per commit, DTB byte-identical.
- Next: easy take-new topics (gpu, input, leds, adc, spi,
  nvmem, maintainers, cpufreq), display, old-only topics last.
  DTS nodes move to their topic series throughout, proven node
  by node.
