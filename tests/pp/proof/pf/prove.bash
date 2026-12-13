#!/usr/bin/env bash
# Proves that tests/pp/check-pp-files.pl can fail, on the real listing and hashes in this folder.
# Expected results are written in EXPECTED.txt before this script runs.
set -u
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)
SCRIPT=$ROOT/tests/pp/check-pp-files.pl
D=$ROOT/tests/pp/proof/pf
OUT=$D/out
mkdir -p "$OUT/mutants"
L="$D/listing-lts.tsv"
R1=(--from 2026-12-12T10:00:00.000Z --to 2026-12-12T11:59:59.999Z)
R2=(--from 2026-12-13T03:00:00.000Z --to 2026-12-13T05:59:59.999Z)

# Copies of the real after-list for h2 to h4 (one change each).
perl -e '
    my ($src, $h2, $h3, $h4) = @ARGV;
    open(my $in, "<", $src) or die; my @l = <$in>; close $in;
    open(my $o2, ">", $h2) or die; open(my $o3, ">", $h3) or die; open(my $o4, ">", $h4) or die;
    for my $i (0 .. $#l) {
        my $c = $l[$i];
        if ($i == 5) { $c =~ s/^([0-9a-f]{63})([0-9a-f])/$1 . (($2 eq "0") ? "1" : "0")/e }
        print $o2 $c;
        print $o3 $l[$i] unless $i == 5;
        print $o4 $l[$i];
    }
    print $o4 "0" x 64, "  CNT01:2026_12_12_99.pb\n";
' "$D/hashes-after.txt" "$OUT/h2.after" "$OUT/h3.after" "$OUT/h4.after" || exit 1

run_case() {  # id script case
    local id=$1 script=$2 case=$3 args
    case $case in
        p1) args=(partitions --listing "$L" --final-name CNT01 "${R1[@]}" --extension mean_3600 --condition pp) ;;
        p2) args=(partitions --listing "$L" --final-name SIN01 "${R1[@]}" --extension mean_3600 --condition baseline) ;;
        p3) args=(partitions --listing "$L" --final-name SIN01 "${R1[@]}" --extension mean_3600 --condition pp) ;;
        p4) args=(partitions --listing "$L" --final-name CNT01 "${R1[@]}" --extension mean_3600 --condition baseline) ;;
        p5) args=(partitions --listing "$L" --final-name CNT01 "${R2[@]}" --extension firstSample_3600 --condition pp) ;;
        p6) args=(partitions --listing "$L" --final-name CNT01 "${R2[@]}" --extension mean_3600 --condition pp) ;;
        h1) args=(hashes --before "$D/hashes-before.txt" --after "$D/hashes-after.txt") ;;
        h2) args=(hashes --before "$D/hashes-before.txt" --after "$OUT/h2.after") ;;
        h3) args=(hashes --before "$D/hashes-before.txt" --after "$OUT/h3.after") ;;
        h4) args=(hashes --before "$D/hashes-before.txt" --after "$OUT/h4.after") ;;
    esac
    perl "$script" "${args[@]}" > "$OUT/$id.out" 2>&1
    echo "rc=$?" >> "$OUT/$id.out"
    printf '%s script=%s inputs=%s\n' "$id" "$(sha256sum < "$script" | cut -c1-12)" "$(cat "$L" "$D/hashes-before.txt" "$D/hashes-after.txt" | sha256sum | cut -c1-12)" > "$OUT/$id.ident"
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
    ' "$SCRIPT" "$dir/check-pp-files.pl" || { echo "mutation $id did not apply" >&2; exit 1; }
    cmp -s "$SCRIPT" "$dir/check-pp-files.pl" && { echo "mutation $id left the copy unchanged" >&2; exit 1; }
}

for c in p1 p2 p3 p4 p5 p6 h1 h2 h3 h4; do run_case $c "$SCRIPT" $c; done
mutate m1 '} elsif (older_than($mtime{$pp}, $mtime{$raw})) {' '} elsif (0) {'
mutate m2 'my $first = int($from_s / 3600);' 'my $first = int($from_s / 3600) + 1;'
mutate m3 '} elsif ($before->{$n} ne $after->{$n}) {' '} elsif (0) {'
run_case m1-p5 "$OUT/mutants/m1/check-pp-files.pl" p5
run_case m2-p1 "$OUT/mutants/m2/check-pp-files.pl" p1
run_case m3-h2 "$OUT/mutants/m3/check-pp-files.pl" h2

for id in p1 p2 p3 p4 p5 p6 h1 h2 h3 h4 m1-p5 m2-p1 m3-h2; do
    echo "=== $id ($(cat "$OUT/$id.ident"))"
    cut -c1-200 "$OUT/$id.out"
done
