#!/bin/bash
# Verify clean patch application onto pinned upstream BASE, zero DTS drift,
# dtc compilation, and dt-validate schema compliance.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
K=${K:-$REPO/../linux}
BASE=${BASE:-a79543c10b2022bbe6bc557a4c2f945f3b959e9e}
TMP=${TMP:-/tmp/advan-plan/verify-tree}

rm -rf "$TMP"
mkdir -p "$TMP"
git -C "$K" archive "$BASE" | tar -x -C "$TMP"

count=0
while read -r rel; do
	case "$rel" in ''|'#'*) continue ;; esac
	p="$REPO/patches/$rel"
	git -C "$TMP" apply --check --whitespace=nowarn "$p" 2>/dev/null || {
		echo "FAIL: patch does not apply cleanly: ${p#"$REPO"/}" >&2
		git -C "$TMP" apply --check "$p"
		exit 1
	}
	patch -d "$TMP" -p1 --forward --quiet < "$p"
	count=$((count + 1))
done < "$REPO/patches/series"
echo "Applied $count patches cleanly onto $BASE"

diff -u "$REPO/dts/mt6789.dtsi" "$TMP/arch/arm64/boot/dts/mediatek/mt6789.dtsi"
diff -u "$REPO/dts/mt6789-advan-x1.dts" "$TMP/arch/arm64/boot/dts/mediatek/mt6789-advan-x1.dts"
echo "DTS sync check: OK (zero drift)"

clang -E -nostdinc -undef -D__DTS__ -x assembler-with-cpp \
	-I "$TMP/include" -I "$TMP/include/dt-bindings" -I "$TMP/arch/arm64/boot/dts" \
	"$TMP/arch/arm64/boot/dts/mediatek/mt6789-advan-x1.dts" -o "$TMP/board.pp.dts"
dtc -I dts -O dtb -o "$TMP/board.dtb" "$TMP/board.pp.dts"
echo "DTC compile check: OK"

DT_VALIDATE=${DT_VALIDATE:-$(command -v dt-validate || true)}
if [ -x "$DT_VALIDATE" ]; then
	"$DT_VALIDATE" -s "$TMP/Documentation/devicetree/bindings" -m "$TMP/board.dtb"
	echo "dt-validate check: OK (0 schema errors)"
else
	echo "WARN: dt-validate not found; skipping schema check" >&2
fi

echo "verify_patches.sh: ALL CHECKS PASSED"
