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
- Policy changed 2026-12-25: take phase3 content where it is
  more mainline-proper or more complete, list boot-needed
  deltas, stop deferring. Each consolidation commit is proven
  by applying `patches/series` onto the pinned baseline and
  diffing against the pre-consolidation applied tree: every
  differing file must be an intentional delta listed in the
  topic cover letter, classified boot-needed or provably
  behavior-free (binding-only, MAINTAINERS, fallback
  compatible upgrades). DTB changes are listed node by node.
  Old proven fixes must survive. Where phase3 content is not
  more proper, keep old and say why in the cover letter.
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
- Done under the new policy: gpu (identical content), input
  and adc (phase3 bindings + DTS compatible upgrades,
  behavior-free, DTB delta listed), leds (binding
  description), spi (phase3 delta is comment wording only,
  not more proper, old kept), nvmem (unaligned read, binding
  form; old mt6359p compatible and child schemas kept),
  maintainers (new content, CW2217 dropped), cpufreq
  (cover-only record; old DTS already carries the DVFS
  content, extraction with arm64-dts).
- Earlier deferred deltas taken in one follow-up commit:
  clk infracfg_ao (boot-needed, CLK_IS_CRITICAL set), pinfunc
  and power header renames (behavior-free), pwrap arbiter
  guard + MT6366 slave (boot-needed), thermal CALSCALE +
  PMIC driver variant + binding rename (boot-needed).
- Done: display (43 patches + cover; phase3 shape, old
  hardware-tested content, cold-start/ULPS/CMD_DONE/TPS65132
  wakeup and MM_RST_SEL BIT(9) kept, all Q01-Q14 equivalents
  retained with the minimal-set reduction documented as
  boot-needed open work, quirk-revert scaffolding not
  carried). Only delta is phase3 GCE binding/header/mailbox
  data, behavior-free until the arm64-dts GCE node lands.
  Applied tree identical to pre-consolidation except those
  three files, DTB unchanged.
- Done: old-only/parked topics mmc, power, touch, usb,
  audio (parked), modem (parked), connsys bindings (parked),
  scp, rtc (parked), media (parked), one commit each, old
  hardware-tested content re-homed with cover letters;
  04-peripherals is empty and removed. Power keeps old
  content: the phase3 per-chip quirk split is the proper
  shape but untested on the board per its own cover letter,
  documented in the power cover as a boot-needed rewrite.
  Only delta is the phase3 SCP RV55 remoteproc binding and
  driver (bootloader-loaded, no kernel SCP bootstrap),
  behavior-free until the arm64-dts node lands, then
  boot-needed. Every other topic zero-diff proven, DTB
  unchanged, checkpatch 0 errors on the patches.
- Next: arm64-dts. DTS nodes move to their topic series
  throughout, proven node by node.
