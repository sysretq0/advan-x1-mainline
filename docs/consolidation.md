# MT6789 series consolidation (mt6789-linux-v2)

This branch carries the MT6789 support as topic directories
with cover letters and a single application order,
`patches/series`, against the pinned baseline
`a79543c10b20`. The content combines the old
hardware-tested series with content from advan-x1-linux
`rework/phase3-quirks` where that content is more proper,
under the policy set 2026-12-25: take phase3 content where
it is more mainline-proper or more complete, list
boot-needed deltas, stop deferring.

## History of this branch (honest provenance)

`mt6789-linux-v2` is a fresh local history built from
scratch off `rebase-upstream-master-2026-12-25`
(`b2ce2ea`): one scaffolding commit (this document,
`patches/series`, the series-driven build/verify scripts
and CI, and removal of the old numbered patch groups),
then one commit per topic in dependency order, arm64-dts
last (with the `dts/` mirror sync). Each topic commit
imports the final patch files and cover letter verbatim
from the fixed reference head `mt6789-linux` `9725ef3`,
where the phase3-default choices were already applied and
the delta patches already squashed. This is not a
cherry-pick of the reference consolidation commits, and
the content was not re-derived blind: the content target
is that fixed reference, and equivalence to it is proven
below. There are no delta patches and no residue from the
old numbered groups. Patch subjects are the renumbered
per-topic subjects from the reference; `Assisted-by:`
trailers and cover letters are preserved verbatim, so
some cover text still describes the reference-branch
consolidation batches; that text is inherited, not a claim
about this branch's history. `mt6789-linux` and PR #2 are
untouched.

Non-patch content (connsys drivers under
`drivers/connsys`, config, rootfs, gentoo) is inherited
from the base `b2ce2ea`, which is byte-identical to the
reference for those paths, so it needs no topic commit.

This document was rewritten 2026-12-25 after the shape
audit (batch 3, reconsolidation v2). The previous version
claimed 17 mainline-convention topics. That count used
"phase3 shape, phase3 content taken where more proper" as
the criterion, which is a consolidation criterion, not an
upstream-acceptability criterion, and it was wrong: two of
the 17 (pwrap, thermal) were internally inconsistent as an
applied set, because phase3 binding/driver content had been
taken without its DTS companion. The classification below
is the honest recount. 9 of 27 topics are
upstream-shaped, two of them halves (clk and pinctrl
count: per-subsystem tristate Kconfig, consistent
binding/driver/DTS and a single CLK_IS_CRITICAL for
clk, phase3 tables/binding with generated equivalence
for pinctrl; boot-tested 2026-12-25 after the topckgen
_ck parent-name fix).

## Rules

- One topic per directory, in dependency order in
  `patches/series`. Cover letters (`0000-*.patch`) are
  documentation, never applied.
- DTS companions live at the end of each subsystem
  topic; arm64-dts keeps only the SoC binding and the
  SoC/board base patches. Display is split per
  subsystem under `patches/display/` (soc, drm, phy,
  panel, i2c, pwm, smi-iommu, mailbox, regulator),
  each with its own cover letter. Both splits are
  boundary-only (2026-12-25): application order in
  `patches/series` and patch content are unchanged,
  only directories and `[PATCH n/m]` numbering moved.
  Proof: 184 patches apply cleanly onto `a79543c10b20`
  before and after, full applied-tree sha256 manifest
  (98,431 files) identical, board DTB identical at
  56,864 bytes, sha256
  `dfe5b5f11295ae17abf3ebfb408c82dd8a9a55afad32793eedcc55cfd1ef2670`,
  DTS mirror zero drift. No boot test needed for the
  reshape itself; the pre-reshape image was boot-tested
  2026-12-25 (debounce mt6878 and CMDQ wiring included,
  everything working).
- Every behaviour-changing delta vs the old
  hardware-tested series is listed under "Boot testing",
  classified boot-needed or provably behavior-free.
  Nothing in that list is proven on hardware yet.
- Generic-driver changes are separate patches with their
  own justification, not folded into SoC patches: pwrap
  arbiter guard, LVTS CALSCALE, spi host flags, leds
  optional vin-supply, usb musb glue and gadget, media
  JPEG DMA mask. Two generic changes remain parked inside
  their topics, documented there: the pmdomain core.c
  flag (only meaningful with the keep-active policy) and
  the RTC epoch (shared driver, needs upstream
  discussion).
- Patch authorship inside patches is kept as-is until the
  author-identity decision is made; repository commits are
  CoreShift, GPG-signed.

## Verification (2026-12-25, mt6789-linux-v2)

- `patches/series` lists 184 patches, each exactly once,
  every listed file exists, cover letters excluded
  (27 topic covers plus 9 display subtopic covers).
- All 184 apply cleanly in series order onto
  `a79543c10b20` (git apply, no fuzz).
- The applied kernel tree is byte-identical to the
  applied tree of the fixed reference `9725ef3` (same
  baseline, same series): full-tree sha256 manifest
  identical, zero differing files. The only repository
  difference from the reference is this document's
  history/verification wording.
- Board DTB is byte-identical to the reference:
  56,449 bytes, sha256
  `b1d205f38363a5e06b5873f8a9977f03ed7b21b7d66708b83bd9f7c33064f94e`,
  dtc clean. That is an equivalence proof, not a boot
  proof.
- Checkpatch (`--strict`) on the 184 patches: the only
  errors are the 231 `Assisted-by:` trailers, which
  checkpatch at this baseline does not recognise (see
  provenance). Pre-existing warnings/checks in inherited
  content remain; this branch introduced none, because
  the patch files are verbatim from the reference.
- The board has a Makefile entry (arm64-dts patch 3), so
  `make dtbs` covers it and `dtbs_check` will too.
  dtbs_check (dt-validate) run 2026-12-25: only the
  parked connsys node errors (consys@18002000 pmic
  property type, no schema match for
  mediatek,mt6789-consys, example schema error in
  mediatek,mt6789-consys.yaml), plus an upstream
  qcom,eud.yaml parse error unrelated to this series.
  Fixing the parked bindings is not done here.
- DTS mirror: `dts/mt6789.dtsi` and
  `dts/mt6789-advan-x1.dts` match the applied DTS
  exactly (zero drift), which is what
  `scripts/verify_patches.sh` checks.
- No full kernel build was run for this branch; CI
  builds it.

## Arm64-dts node audit vs phase3 (2026-12-25)

Node-by-node comparison of the v2 DTS (`dts/mt6789.dtsi`
2,209 lines + `dts/mt6789-advan-x1.dts` 1,372 lines)
against the phase3-quirks DTS synced onto the same
baseline (1,006 + 1,336 lines), matching nodes by path
or unique label and comparing direct properties.
Method limit: SoC and board files are merged before
comparison, so board overrides appear as `&label` nodes;
child nodes are counted separately. Counts: v2 471
nodes, phase3 366 nodes; 173 identical properties,
22 phase3-subset, 3 v2-subset, 68 differing, 205
v2-only, 100 phase3-only.

Taken: nothing. The 173 identical nodes are already
identical, so there is no smaller phase3 form to take.
The 22 phase3-subset nodes are not identical: phase3
omits properties v2 carries, and none was proven to be
a binding default, so taking them would change the DTB
and is boot-needed, not equivalence. The omissions are
the display/SPI aliases, `cpu-idle-states` on all 8
CPUs, `mediatek,pad-select` on spi0, i2c6 and
TPS65132 pinctrl, `regulator-boot-on` on TPS65132
outp/outn, pwrap `status = "okay"`, six PMIC
`regulator-ramp-delay` values, and the sensorhub
`memory-region`. Several are known load-bearing
(TPS65132 wakeup, idle states), so the subset form is
rejected, not deferred as cleanup.

Differing nodes (68), listed boot-needed, not taken:
`/psci`, `/timer`, `/soc/performance-controller@11bc10`, `/soc/interrupt-controller@c000000`, `/soc/clock-controller@10000000`, `/soc/clock-controller@10001000`, `/soc/syscon@10006000`, `/soc/clock-controller@1000c000`, `/soc/pinctrl@10005000`, `/soc/watchdog@10007000`, `/soc/keyboard@10010000`, `/soc/mailbox@10228000`, `/soc/pwrap@10026000`, `/soc/sensorhub@10724000`, `/soc/serial@11002000`, `/soc/spi@1100a000`, `/soc/auxadc@11001000`, `/soc/thermal-sensor@1100b000`, `/soc/pwm@1100e000`, `/soc/gpu@13000000`, `/soc/clock-controller@13fbf000`, `/soc/efuse@11c10000`, `/soc/clock-controller@1101b000`, `/soc/clock-controller@11e02000`, `/soc/clock-controller@11eb4000`, `/soc/clock-controller@11f01000`, `/soc/i2c@11e00000`, `/soc/i2c@11017000`, `/soc/i2c@1101a000`, `/soc/dsi-phy@11f60000`, `/soc/syscon@14000000`, `/soc/mutex@14001000`, `/soc/smi@14002000`, `/soc/smi@14003000`, `/soc/smi@14004000`, `/soc/ovl@14005000`, `/soc/rdma@14007000`, `/soc/color@14009000`, `/soc/ccorr@1400b000`, `/soc/aal@1400c000`, `/soc/gamma@1400d000`, `/soc/postmask@1400e000`, `/soc/dither@1400f000`, `/soc/dsc@14012000`, `/soc/dsi@14013000`, `/soc/iommu@14016000`, `/soc/smi@1401b000`, `/soc/smi@1401c000`, `/chosen`, `/backlight`, `/reserved-memory/ramoops@48090000`, `/reserved-memory/memory@8c000000`, `/reserved-memory/memory@8e000000`, `/reserved-memory/memory@8f000000`, `/reserved-memory/memory@bf800000`, `/reserved-memory/memory@dc000000`, `/reserved-memory/memory@ddc00000`, `/reserved-memory/memory@de800000`, `/reserved-memory/memory@e3200000`, `/memory@40000000`, `/&uart0`, `/&pwrap/pmic`, `/&pwrap/pmic/efuse`, `/&pwrap/pmic/regulators/vmodem`, `/&pwrap/pmic/regulators/vsram-others`, `/&pwrap/pmic/regulators/vsram-proc11`, `/&pwrap/pmic/regulators/vsram-proc12`, `/&pwrap/pmic/regulators/vsram-core`.

V2-only (205) is mostly the completeness phase3 lacks:
79 soc nodes (multimedia, modem, connsys, audio, media
and their clocks/SMI), 45 pinctrl states, 23
reserved-memory carveouts, 20 PMIC/regulator nodes,
idle-states, sound, usb and mmc nodes. Phase3-only
(100) is mostly placement form, not missing hardware:
60 soc nodes including display `ports/port/endpoint`
graph nodes and power-domain nodes named by
`MT6789_POWER_DOMAIN_*` unit addresses, 12 pinctrl
pin-group children, 6 thermal zones (ap/ltepa NTC and
PMIC pmu/vcore/vproc/vgpu), 2 reserved-memory regions.
Adopting any of those forms changes node paths or
properties and is a boot-needed delta per topic, to be
taken only where a log diff or binding argument
implicates it, not as a bulk shrink. Conclusion: the
2,342 vs 3,581 line gap is completeness and proven
properties, not removable fat; no equivalence-proven
shrink exists.

## Classification

### Upstream-shaped

Structure and mechanism follow upstream convention.
Register data is still inherited and unproven.

| Topic | Patches | Notes |
|---|---|---|
| gpu | 2 | phase3 and old content identical; GPU_PM_RT vs GPU_PM_CLK_DIS elsewhere, justified by mfgcfg coupling |
| spi | 3 | generic host-flags fix split out; must_rx claim unevidenced |
| input | 2 | fallback-only compatibles, identity asserted not proven |
| adc | 3 | bindings split per device; MT6366=MT6358 and MT6789=MT6765 identities unproven |
| mmc | 1 | binding only, fallback form; only mmc1 |
| cpufreq | 1 | DTS companion only; generic mediatek,cpufreq-hw |
| soc | 1 | socinfo is exact upstream form |
| thermal (half) | 3 of 6 | LVTS binding, generic mechanisms, MT6789 data |
| clk | 19 | per-subsystem tristates, single CLK_IS_CRITICAL (66M AP bus), phase3 _ck parent names; boot-tested 2026-12-25. MT6366 DCXO clock provider (xo_soc/wcn/nfc/cel, CLK_IGNORE_UNUSED) + st-nci optional ref clock moved from soc, provider/consumer path unbooted |
| pinctrl | 3 | phase3 tables/binding, generated equivalence 222 pins 0 reg diffs; debounce mt6878 (vendor table), boot-needed wake test |

### Upstream-shaped shell, re-homed or phase3 content

| Topic | Patches | Notes |
|---|---|---|
| display | 42 + 2 DTS | split per subsystem (soc/drm/phy/panel/i2c/pwm/smi-iommu/mailbox/regulator) with DTS companions in drm and mailbox; DDP per-component split sound, minimal quirk set Q01+Q10+Q11+Q14 folded in, PHY per-SoC file with old content verbatim |
| arm64-dts | 3 | SoC binding and SoC/board base only; per-topic DTS companions moved into subsystem topics, boundary-only |
| touch | 2 | phase3 base since batch 2; firmware-in-probe delta boot-needed with counted suspend/resume |
| power | 9 | phase3 per-chip quirk split since batch 2, rename-first; real deltas boot-needed |

### Re-homed old content, not upstream-shaped

| Topic | Patches | What is wrong |
|---|---|---|
| leds | 3 | generic vin-supply split out in batch 3; no DTS in topic |
| nvmem | 3 | mt6366-efuse fallback wired in DTS, dead mt6359p dropped, stride=2 guarantees even offsets |
| watchdog | 1 | binding only; syscon+simple-mfd+reboot-mode is required mechanism (NONRST_REG2 0x24, values match Loki U-Boot), timeout-sec 31 explicit, bark IRQ unproven and omitted like mt8183/8186/8188/8192/8195 |
| usb | 4 | generic musb patches separated in batch 3; tphy force-OTG bits and sleeps remain |
| thermal (half) | 3 of 6 | PMIC driver re-homed with phase3 naming; binding/driver/DTS now agree, probe unproven |
| pwrap | 3 | arbiter guard separated in batch 3; binding/driver/DTS now agree, four-clock form unbooted |
| maintainers | 1 | F: completed in batch 3 for MT6789-specific files; shared files deliberately unclaimed; identity undecided |
| scp (half) | 2 of 4 | RV55 remoteproc phase3 shape; dormant, CONFIG_MTK_SCP_RV55 unset, firmware-loading vs preloaded-SCP conflict unresolved |

### Parked

Stay applied and building, frozen except mechanical
rebase-conflict resolution. Each cover letter states what
is wrong, what a proper version needs, and the unpark
trigger.

| Topic | Patches | What is not mainline-shaped | Unpark trigger |
|---|---|---|---|
| modem/CCCI | 18 | vendor char-device bridges + userspace daemons, DPMAIF not wwan-framework shaped | wwan-framework design exists |
| connsys | 1 (bindings) | generic compatibles, vendor props, no mainline consumer; drivers out-of-tree | mt76/btmtkuart vs vendor-scaffolding decision (wip/consys on hold) |
| audio | 12 | parallel ACCDET driver vs extending mt6359-accdet, AFE folded into mt8186, accreted wiring | bringup/audio resumes with phone logs + shape decision |
| media | 4 | JPEG DMA mask now a separate generic patch; VDEC parallel tree, no register docs or conformance (firmware-free) | media work resumes with documentation + testing |
| rtc | 1 | 1968 epoch in shared upstream driver, no opt-in | upstream discussion |
| pmdomain (part) | 3 of 7 | keep-active MD/CONN/multimedia policy + generic core.c/pm_domain.h flag, deliberately not split out | genpd-core discussion, or proven suspend/resume letting domains power down |
| scp sensorhub (half) | 2 of 4 | custom driver, EL3 SMC, preloaded-SCP assumption, parallel to upstream mtk_scp.c | design fitting upstream SCP/IIO shape, or drop decision |

## Boot testing

Every behaviour-changing delta vs the old
hardware-tested series, including batches 1 and 2.
Nothing here is proven on hardware yet.

### One boot session covers these together

Check in order; each line names what to look at.

1. clk single critical clock (CPUM and SCP_SEL dropped):
   boots to userspace, no hang at unused-clock cleanup;
   SCP/sensorhub still functions (scp_sel consumer).
2. pwrap arbiter guard, MT6366 slave, four-clock DTS:
   PMIC probes, regulators/keys/thermal present, no
   pwrap init failure or watchdog-source errors; ulposc
   clocks enabled by the bulk get.
3. Thermal PMIC variant with phase3 names: thermal
   zones register, channel names pmu/vcore/vproc/vgpu,
   calibration cell read, temperatures plausible. LVTS
   CALSCALE is behavior-free on MT6789.
4. GCE node + CMDQ wiring: mailbox@10228000 probes
   (CONFIG_MTK_CMDQ=y), no mmsys mbox parse error,
   display commits via CMDQ path, picture holds.
5. Upstream CW2217: fuel gauge probes, battery
   capacity/voltage/current plausible in
   /sys/class/power_supply.
6. Pinctrl phase3 tables (batch 2): GPIOs, EINT and
   touch wake behave; debounce now mt6878 vendor values.
7. Power quirk split (batch 2): charging on PD 9V and
   non-PD, OTG boost, suspend/resume, unplug. The four
   real deltas (INIT_WORK race fix, props_no_temp array,
   VINDPM error propagation, psy_nb guards) are in the
   patches; deterministic, not counted.
8. Touch phase3 base (batch 2): probe succeeds with
   firmware present, input works; firmware requested in
   probe, so absent firmware now fails probe instead of
   idling. Counted suspend/resume cycles below.
9. Display PHY file split (batch 2, old content
   verbatim): picture on panel, one sanity boot; counted
   boots still govern display success.
10. Connsys GPIO/proc conversion (rebase leftover, in
    drivers/connsys, not the patch series): Wi-Fi/BT
    firmware load, wmt proc files readable/writable.
11. DSI poweron union (rebase leftover): picture on
    panel, no DSI IRQ timeout in journal.

Behavior-free deltas needing no boot: UFS binding
phys:false form (batch 1, current DTS already conforms),
board Makefile entry, clk Kconfig tristate split
(defaults preserve the =y set), infracfg_ao reset macro
renames, input/adc/leds/nvmem binding forms, header
renames, MAINTAINERS, SCP remoteproc driver and node
while CONFIG_MTK_SCP_RV55 is unset, and the whole of
batch 3 (reshape only, DTB byte-identical).

### Counted boots and cycles

Display success is picture on repeated boots, TPS65132-ok
and DSI-bound, not one clean run. The vblank stall and
TPS65132 -ENXIO are intermittent and independent; group
bisect at 2-3 boots cannot discriminate. Touch phase3
needs counted suspend/resume cycles. The minimal
quirk set Q01+Q10+Q11+Q14 was folded into the series
2026-12-26 after the minimal-quirk test series; its
intermittent-failure rate still needs counted boots.

### Deferred design questions (not in this series)

- Minimal quirk set: folded into the series
  (Q01+Q10+Q11+Q14); disabled quirk infrastructure
  remains as dead flag-gated data, removal is
  separate cleanup.
- Phase3 display PHY content (different code, not the
  file split): counted boots + resume cycles if ever.
- SCP remoteproc enabling: set CONFIG_MTK_SCP_RV55,
  firmware files present, resolve the
  firmware-loading vs preloaded-SCP and sensorhub
  interaction first.
- Pmdomain keep-active removal and the generic core.c
  flag: genpd-core discussion first.
- LVTS CALSCALE and pwrap arbiter guard on other SoCs:
  maintainer confirmation; unproven outside MT6789.

## Open decisions

- Identity: of the 185 series patches, 147 are authored
  sysretq0@proton.me, 24 Diky Vinus
  <dikyvinus@gmail.com>, 14 the GitHub noreply address.
  Squashing in batch 3 spread Diky Vinus Signed-off-by
  trailers onto the patches that absorbed phase3 delta
  content (clk infracfg_ao, pwrap, pmdomain header,
  thermal, leds binding, adc bindings, nvmem), and
  binding maintainer and copyright lines carry it in
  thermal, nvmem, touch, power, pinctrl, scp and the
  MAINTAINERS M: lines. Repository commits are
  CoreShift, GPG-signed. Which identity carries the
  series is undecided and blocks submission.
- PR #2 and `mt6789-linux` are untouched by this
  branch; `mt6789-linux-v2` is local only until told to
  push. PR #1 (rebase branch) remains open; whether it
  closes once a consolidated branch is pushed is
  undecided.
- dtbs_check: only parked connsys errors remain (see
  Verification).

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
- Reconsolidation from scratch into mt6789-linux-v2
  (fresh history, verbatim final topic content imported
  from the fixed mt6789-linux reference, equivalence
  proven): CoreShift (Muse Spark).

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
