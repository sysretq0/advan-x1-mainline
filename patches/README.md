# Safe-split restart patch series

120 patches, generated from the `advan-x1-restart` branch in a pristine
torvalds/linux tree, by `git format-patch`. Split-only-safe: each patch
is either clean as-is, or only the safe hunks of its original patch.
Unsafe hunks were left out, not forced.

- Base: upstream torvalds/linux `28a23309c8e40d651faf4cc3cc9b71458a11b987`
  (Linux 7.4.0-rc5)
- Order: safest-first, as applied. Do not reorder by group; the order
  is the proven apply order.
- Verified: all 120 apply cleanly, in this order, onto the base above.
- What is in here: 41 clean-as-is patches, safe-only DTS base
  (`mt6789.dtsi` + `mt6789-advan-x1.dts` + Makefile DTB entry), clock
  drivers, pinctrl driver, power domains, SMI/IOMMU, SPI, LVTS, CW2217,
  ICNL9922C touchscreen, AFE/sound, USB PHY, CCCI, SCP sensorhub,
  AW3641E, VDEC, panfrost GPU, display pipeline, DSI/DSC, and panel.
- What is NOT here: left-out hunks, recorded in
  `~/workspace/projects/advan-x1-restart-SAFE-SPLIT-ALL.md` and
  `advan-x1-restart-DTS-SAFE-SPLIT.md` — e.g. generic genpd flag
  (03-soc-power/0021), RTC epoch (04-peripherals/0070, skipped
  entirely), MUSB OTG/gadget, tps65132, and shared-driver hunks that
  would hit other SoCs.
- `mt6789-advan-x1.dtb` now builds from this series. It is a minimal
  safe DTS, not a full board DTS: many nodes are still out, waiting
  for their foundations.
- Subset compile (defconfig + dtbs + the touched driver subsystems)
  passed locally. Full kernel build is only via GitHub workflow
  dispatch, per the project rule.
