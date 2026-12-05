# Clean restart patch series

41 clean-as-is patches, generated from the `advan-x1-restart` branch
in a pristine torvalds/linux tree, by `git format-patch`.

- Base: upstream torvalds/linux `28a23309c8e40d651faf4cc3cc9b71458a11b987`
  (Linux 7.4.0-rc5)
- Order: safest-first, as applied. Do not reorder by group; the order
  is the proven apply order.
- Verified: all 41 apply cleanly, in this order, onto the base above.
- What is NOT here: the 7 clean patches that need a rework foundation
  (01-clk 0003/0004/0006/0007/0008, 03-soc-power 0020/0022), all
  keep-with-rework patches, and all risky patches (CCCI, SCP, VDEC,
  MFGCFG, RTC 0070, etc.).
- No DTS, no clocks, no pinctrl driver in this series. That is why
  there is no `mt6789-advan-x1.dtb` from this series alone.
- Subset compile (defconfig + dtbs + the touched driver subsystems)
  passed locally. Full kernel build is only via GitHub workflow
  dispatch, per the project rule.
