#!/usr/bin/env bash
# Proves that tests/pp/compare-processed.pl can fail, on the real answers in this folder.
# Expected results are written in EXPECTED.txt before this script runs.
set -u
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)
SCRIPT=$ROOT/tests/pp/compare-processed.pl
D=$ROOT/tests/pp/proof/pc
OUT=$D/out
mkdir -p "$OUT/mutants"

run_case() {  # id script case
    local id=$1 script=$2 case=$3
    case $case in
        k1) args=(--pv AASOAK:PP:SIN01 --raw "$D/sin-raw.json" --processed "$D/sin-mean3600.json" --baseline "$D/sin-mean3600.json" --width 3600 --signal sine --counter-raw "$D/cnt-raw.json" --counter-pv AASOAK:PP:CNT01 --floor 2e-9) ;;
        k2) args=(--pv AASOAK:PP:CNT01 --raw "$D/cnt-raw.json" --processed "$D/cnt-mean3600-aside.json" --baseline "$D/cnt-mean3600-aside.json" --width 3600 --signal counter) ;;
        k3) args=(--pv AASOAK:PP:CNT01 --raw "$D/cnt-raw.json" --processed "$D/cnt-mean3600-cached.json" --baseline "$D/cnt-mean3600-aside.json" --width 3600 --signal counter) ;;
    esac
    perl "$script" "${args[@]}" > "$OUT/$id.out" 2>&1
    echo "rc=$?" >> "$OUT/$id.out"
    printf '%s script=%s inputs=%s\n' "$id" "$(sha256sum < "$script" | cut -c1-12)" "$(cat "$D"/*.json | sha256sum | cut -c1-12)" > "$OUT/$id.ident"
}

mutate() {  # id old new
    local id=$1 old=$2 new=$3 dir="$OUT/mutants/$1"
    mkdir -p "$dir"
    OLD=$old NEW=$new perl -e '
        local $/; open(my $in, "<", $ARGV[0]) or die; my $t = <$in>; close $in;
        my $n = () = $t =~ /\Q$ENV{OLD}\E/g;
        die "mutation text occurs $n times, not once\n" unless $n == 1;
        $t =~ s/\Q$ENV{OLD}\E/$ENV{NEW}/;
        open(my $o, ">", $ARGV[1]) or die; print $o $t; close $o;
    ' "$SCRIPT" "$dir/compare-processed.pl" || { echo "mutation $id did not apply" >&2; exit 1; }
    cmp -s "$SCRIPT" "$dir/compare-processed.pl" && { echo "mutation $id left the copy unchanged" >&2; exit 1; }
}

for k in k1 k2 k3; do run_case $k "$SCRIPT" $k; done
mutate m1 'if (@$proc != @$base) {' 'if (0) {'
mutate m2 'return int($secs / $width);' 'return int(($secs + $width / 2) / $width);'
mutate m3 "'sine-period' => 600" "'sine-period' => 601"
run_case m1-k3 "$OUT/mutants/m1/compare-processed.pl" k3
run_case m2-k2 "$OUT/mutants/m2/compare-processed.pl" k2
run_case m2-k1 "$OUT/mutants/m2/compare-processed.pl" k1
run_case m3-k1 "$OUT/mutants/m3/compare-processed.pl" k1

for id in k1 k2 k3 m1-k3 m2-k2 m2-k1 m3-k1; do
    echo "=== $id ($(cat "$OUT/$id.ident"))"
    cut -c1-220 "$OUT/$id.out"
done
