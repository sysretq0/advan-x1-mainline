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

## Independent review (2026-12-25)

Verified against the patches and the applied tree, not the
cover letters: `patches/series` lists 186 patches, each
exactly once, every listed file exists, the 27 cover letters
are excluded, and no numeric groups remain. All 186 apply
cleanly in series order onto the pinned baseline
`a79543c10b20`. The applied tree differs from the
pre-consolidation rebase tree in exactly the delta files
listed under "Boot testing" and the behavior-free files
(bindings, MAINTAINERS, renamed headers, compatible
upgrades, GCE/SCP additions). Spot checks: exactly one
`CLK_IS_CRITICAL` remains (66M AP bus, infracfg_ao);
`MM_RST_SEL` is `BIT(9)`; no CW2217 driver or binding is
carried (upstream's driver binds the board node,
`CONFIG_BATTERY_CW2217=y` in the config fragment); no
kernel SCP bootstrap or EMI MPU setup is present (the
removed phase3 commit is not reintroduced); board DTB is
56,457 bytes, sha256 `08dcec0f...`, dtc clean. The board
has no entry in `arch/arm64/boot/dts/mediatek/Makefile`
(pre-existing), so `make dtbs`/`dtbs_check` do not cover
it; direct dtc is the proof. Checkpatch at this baseline
does not recognise `Assisted-by:` and flags all 226
trailers; see the provenance section.

Corrections from this review: the identity-flag list below
is complete (16 patches carry Diky Vinus authorship, not
only the ones named before); the SCP remoteproc node does
not probe yet because `CONFIG_MTK_SCP_RV55` is not in the
config fragment; the LVTS CALSCALE delta writes the same
value on MT6789, so it is behavior-free on this SoC (it
changes other SoCs, which no longer get the write); five
cover-letter patch counts were stale and are fixed.

## Classification

### Mainline convention (shape and content)

Topic directory, cover letter, binding/driver/DTS-companion
split, and phase3 content taken where it is more proper.

| Topic | Patches | Notes |
|---|---|---|
| clk | 17 | phase3 split, multimedia + aud clocks kept, infracfg_ao taken, single critical clock |
| pinctrl | 4 | eint fix as own generic patch, pinfunc header renamed |
| pwrap | 3 | arbiter guard + MT6366 slave taken (boot-needed) |
| soc | 3 | socinfo + MT6366 clkbuf (phase3 lacks clkbuf) |
| watchdog | 1 | binding only; old syscon/reboot-mode form kept |
| thermal | 6 | CALSCALE per-SoC, PMIC variant + binding rename taken |
| gpu | 2 | phase3 and old content identical |
| input | 2 | phase3 bindings, old pmic-keys fix kept |
| leds | 3 | phase3 binding description |
| adc | 2 | phase3 bindings, old auxadc fix kept |
| spi | 2 | phase3 delta was comment-only, old kept |
| nvmem | 4 | unaligned read + binding forms; old mt6359p/child schemas kept |
| maintainers | 1 | new content, CW2217 dropped |
| cpufreq | 0 + cover | record only; nodes extracted in arm64-dts patch 16 |
| mmc | 1 | binding only, phase3 has no MMC topic |
| usb | 4 | old UFS binding kept over phase3 stricter form |
| scp | 4 | phase3 RV55 remoteproc + old sensorhub |

### Mainline-shaped, old content retained

Phase3 shape, but old hardware-tested content wins where
phase3 differs in behaviour. Not parked: the shape is
submission-shaped, the content choice is documented.

| Topic | Patches | Why old content |
|---|---|---|
| display | 43 | phase3 display not reliably working (intermittent vblank stall, TPS65132 probe failure); cold-start, ULPS, CMD_DONE, TPS65132 wakeup, MM_RST_SEL BIT(9), Q01-Q14 equivalents kept; only delta is GCE binding/header/mailbox data |
| power | 5 | phase3 per-chip quirk split is the proper shape but untested on board, ~250 diff lines in bq25890_charger.c; rewrite is a separate boot-needed experiment |
| touch | 5 | phase3 lacks ABBA-deadlock, pending-IRQ and devm fixes |
| arm64-dts | 30 | phase3 placement, old node set (3,538 vs 2,342 lines; phase3 lacks modem/connsys/audio/media/idle nodes); only deltas are GCE and SCP nodes |

### Parked

Stay applied and building, frozen except mechanical rebase
conflicts. Each cover letter states what is wrong, what a
proper version needs, and the unpark trigger (verified).

| Topic | Patches | What is not mainline-shaped | Unpark trigger |
|---|---|---|---|
| modem/CCCI | 18 | vendor char-device bridges + userspace daemons, DPMAIF not wwan-framework shaped | wwan-framework design exists |
| connsys | 1 (bindings) | describes vendor stack, no mainline consumer; drivers out-of-tree | mt76/btmtkuart vs vendor-scaffolding decision (wip/consys on hold) |
| audio | 12 | parallel ACCDET driver vs extending mt6359-accdet, AFE folded into mt8186, accreted wiring | bringup/audio resumes with phone logs + shape decision |
| media | 4 | JPEG DMA-mask workaround, stateless VDEC without firmware-interface docs/conformance | media work resumes with documentation + testing |
| rtc | 1 | 1968 epoch in shared upstream driver | upstream discussion |
| pmdomain (part) | 3 of 8 | keep-active MD/CONN/multimedia policy + generic core.c/pm_domain.h change | genpd-core discussion, or proven suspend/resume letting domains power down |

## Boot testing

Every behaviour-changing delta vs the pre-consolidation
rebase tree, from the applied-tree diff. Nothing here is
proven on hardware yet.

### One boot session covers these together

Check in order; each line names what to look at.

1. clk single critical clock (CPUM, SCP_SEL dropped):
   boots to userspace, no hang at unused-clock cleanup;
   SCP/sensorhub still functions (scp_sel consumer).
2. pwrap arbiter guard + MT6366 slave: PMIC probes,
   regulators/keys/thermal present, no pwrap init failure
   or watchdog-source errors in journal.
3. thermal PMIC variant: thermal zones register, channel
   names pmu/vcore/vproc/vgpu, temperatures plausible.
   (LVTS CALSCALE is behavior-free on MT6789, see review.)
4. GCE node: mailbox@10228000 probes (CONFIG_MTK_CMDQ=y),
   no probe deferral loop; display unaffected (no CMDQ
   client wiring taken).
5. Upstream CW2217: fuel gauge probes, battery
   capacity/voltage/current plausible in
   /sys/class/power_supply.
6. Connsys GPIO/proc conversion (rebase leftover, in
   drivers/connsys, not the patch series): Wi-Fi/BT
   firmware load, wmt proc files readable/writable.
7. DSI poweron union (rebase leftover): picture on panel,
   no DSI IRQ timeout in journal. One clean boot is not
   proof for display; see counted boots.

Behavior-free deltas needing no boot: input/adc binding
and compatible upgrades, leds binding text, nvmem
unaligned read, pinfunc/power header renames, thermal
binding rename, MAINTAINERS, SCP remoteproc driver+node
while CONFIG_MTK_SCP_RV55 is unset (nothing probes).

### Counted boots (intermittent display)

Display success is picture on repeated boots, TPS65132-ok
and DSI-bound, not one clean run. The vblank stall and
TPS65132 -ENXIO are intermittent and independent; group
bisect at 2-3 boots cannot discriminate. Any minimal
quirk-set reduction (absorb Q09-Q11, ditch the rest) is
this category, not the one-boot list.

### Separate experiments (not in this series)

- Display CMDQ client wiring (mboxes,
  mediatek,gce-client-reg): not taken.
- Minimal quirk set: Q01-Q14 equivalents all retained.
- Power per-chip quirk split rewrite: charging, OTG
  boost, VINDPM, reset paths to re-prove.
- SCP remoteproc enabling: set CONFIG_MTK_SCP_RV55,
  firmware files present, then sensorhub interaction;
  the driver loads firmware and releases reset itself,
  which interacts with the bootloader-loaded SCP.
- Phase3 display PHY file/content, if ever taken.

## Open decisions

- Identity: 16 patches carry Diky Vinus
  <dikyvinus@gmail.com> authorship/Signed-off-by exactly
  as phase3 carries it: clk/0016, pinctrl/0004,
  pwrap/0003, pmdomain/0008, thermal/0006, input/0002,
  leds/0002, adc/0002, nvmem/0004, maintainers/0001
  (also the three MAINTAINERS M: lines), display/0015,
  display/0033, scp/0001, scp/0002, arm64-dts/0029,
  arm64-dts/0030. Binding maintainer lines and copyright
  lines in thermal/0006, nvmem/0004, scp/0001, scp/0002
  also carry it. Everything else: 181 patches
  sysretq0@proton.me, 16 GitHub noreply (counts include
  cover letters). Repository commits are CoreShift,
  GPG-signed. Which identity carries the series is
  undecided.
- PR #1 (rebase branch) remains open, CI green, unmerged.
  This branch is local only until told to push; whether
  PR #1 closes once mt6789-linux is pushed is undecided.
- Board DTS Makefile entry: adding one makes dtbs_check
  cover the board; not done, pre-existing gap.

## AI assistance provenance

Added 2026-12-25 at the user's direction, after the
consolidation was complete; before that only four
phase3-derived patches carried a note. The scheme, as
stated by the user, is approximate: the exact per-patch
split of the original work was not recorded.

- Original hardware-tested code (the old series): written
  nearly all with Gemini neon at high effort.
- Rewrite and mainline reshaping in advan-x1-linux
  (phase3-quirks: topic split, bindings, cover letters,
  GCE, SCP remoteproc, MAINTAINERS): Hermes Agent
  (deepseek-v4.1-flash-1214) at xhigh effort.
- Consolidation into mt6789-linux, delta patches taking
  phase3 content, node extraction, and the cover letters:
  CoreShift (Muse Spark).

Every topic cover letter carries an "AI assistance"
section adapted to which layers apply to that topic
(old-only/parked topics have no DeepSeek code layer;
maintainers has no Gemini layer; scp and arm64-dts mix
layers). Per-patch `Assisted-by:` trailers record the
layer each patch came from; mixed patches carry both
lines. Effort levels are recorded in cover-letter prose,
not in the trailer. The tools did not add Signed-off-by
tags; the human author remains responsible for the code
and the DCO. No hardware testing was performed by the
tools. Patch authorship is unchanged by this annotation;
the identity flags above still apply.
Trailers use the kernel coding-assistants form
`Assisted-by: AGENT_NAME:MODEL_VERSION`
(`Gemini:neon`, `Hermes-Agent:deepseek-v4.1-flash-1214`,
`CoreShift:muse-spark-1.3`), replacing the phase3
`AI-assisted:` form on the four patches that carried it.
Checkpatch at the pinned baseline does not recognise the
Assisted-by trailer and reports each one as a non-standard
signature with an unrecognised email address; that is a
checkpatch limitation at this baseline, not a formatting
error in the trailers.
