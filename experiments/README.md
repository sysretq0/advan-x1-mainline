# Experiment builds

Separate CI: Actions -> "Experiment builds" -> Run workflow.
Two booleans, any combination, all off = current series.
Artifact name encodes the combination, e.g.
`advan-x1-exp-scp0-pmdomain1`; `experiment-info.txt`
inside the bundle records it too.

This workflow lives on `main` so the dispatch UI is visible from
the default branch. The experiment patches/config and the build
workflow that consumes them live on `mt6789-linux-v2` (PR #3,
not merged); dispatching here forwards the chosen combination to
that branch's `build.yml`, and the build run appears under
Actions on `mt6789-linux-v2`. When PR #3 merges, the forwarding
workflow is replaced by the branch's own `experiments.yml`.

The minimal display quirk set is no longer an
experiment: Q01+Q10+Q11+Q14 is folded into
`patches/series` (2026-12-26). Q01 bgclr, Q10 PHY,
Q11 IOMMU and Q14 panel prepare/unprepare delays are
kept; Q02/Q03/Q06/Q08/Q09/Q12/Q13 and the
shadow-bypass datapath were removed or disabled.
Evidence: first success was
Q01+Q02+Q03+Q06+Q08+Q10+Q11+Q12+Q14+shadow (v2
1bc4870), restoring that exact set (v2 aca796c) worked
again, batch-removing Q01/Q02/Q03/Q08/Q12 (v2 019efff)
failed with static TV noise then freeze and 38 vblank
timeouts, adding back Q02+Q08 (v2 2207361) and Q03+Q12
(v2 8a1897b, only Q01 removed) failed, removing
Q02/Q03/Q08/Q12 together (v2 d4b6781) worked, and
removing shadow-bypass alone keeping Q14 (v2 acb0bb3)
worked. Counted boots for intermittent-failure rate
are still open. Non-Q v2 extras stay in the series
(TPS sync, DSI runtime-PM, mutex/mmsys restore, SMI
sub-common init, CMDQ wiring).

- `scp_enable`: merges `config/extra/scp-enable.configfrag`
  (CONFIG_REMOTEPROC, CONFIG_MTK_SCP_RV55). DTS node is already
  status="okay". Firmware `mediatek/mt6789/scp_rv55.bin` and
  `scp_rv55_dram.bin` must be present in rootfs/initramfs; they are
  not in this repo. Watch for double-start against the
  bootloader-loaded SCP and sensorhub/suspend behavior.
- `pmdomain_keep_active_off`: applies
  `pmdomain-keep-active-off.patch`, reversing pmdomain 0005-0007.
  MD/CONN lose ACTIVE_WAKEUP, CONN loses NO_ATTACH_POWER_ON (and the
  generic genpd flag), multimedia domains lose KEEP_DEFAULT_OFF and
  register as on. Watch suspend/resume, display, modem, connsys.

Experiment patches are not part of `patches/series` and are not
upstream submissions. Default PR/push CI is unchanged.
