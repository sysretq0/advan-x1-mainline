# Experiment builds

Separate CI: Actions -> "Experiment builds" -> Run workflow.
Three booleans, any combination, all off = current series.
Artifact name encodes the combination, e.g.
`advan-x1-exp-minimal1-scp0-pmdomain1`; `experiment-info.txt`
inside the bundle records it too.

This workflow lives on `main` so the dispatch UI is visible from
the default branch. The experiment patches/config and the build
workflow that consumes them live on `mt6789-linux-v2` (PR #3,
not merged); dispatching here forwards the chosen combination to
that branch's `build.yml`, and the build run appears under
Actions on `mt6789-linux-v2`. When PR #3 merges, the forwarding
workflow is replaced by the branch's own `experiments.yml`.

- `minimal_quirk`: applies `minimal-quirk.patch` after the series.
  End state Q01+Q10+Q11+Q14: Q01 bgclr, Q10 PHY, Q11 IOMMU and
  Q14 panel prepare/unprepare delays kept (Q14 is needed);
  Q02/Q03/Q06/Q08/Q09/Q12/Q13 and the shadow-bypass datapath
  removed.
  First success was Q01+Q02+Q03+Q06+Q08+Q10+Q11+Q12+Q14+shadow
  (v2 1bc4870), and restoring that exact set (v2 aca796c) worked
  again. Batch-removing Q01/Q02/Q03/Q08/Q12 (v2 019efff) failed
  with static TV noise then freeze, 38 vblank timeouts from the
  first fbcon commit and no TPS/panel/DSI/IOMMU error. Adding
  back Q02+Q08 (v2 2207361) failed, Q03+Q12 too (v2 8a1897b,
  only Q01 removed) failed, and Q01 back (v2 aca796c) worked, so
  Q01 is necessary in combination if results are not
  intermittent. Removing Q02/Q03/Q08/Q12 together (v2 d4b6781,
  Q01+Q10+Q11+Q14+shadow) worked, so those four are passengers.
  This step removes shadow-bypass only, keeping Q14: success
  over counted boots means shadow-bypass is a passenger and
  Q01+Q10+Q11+Q14 is the candidate minimal set; failure means
  shadow-bypass, or part of it, is needed.
  Counted boots: picture / TPS65132 probe / vblank rate vs baseline.
  Note: non-Q v2 extras stay (TPS sync, DSI runtime-PM, mutex/mmsys
  restore, SMI sub-common init, CMDQ wiring), so this is
  Q01+Q10+Q11+Q14 plus those, not in isolation.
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
