#!/bin/bash
# Count bins returned by mean_3600 for ranges with and without cached pp files.
pv='AASOAK:PP:CNT01'
q() { # $1 label, $2 operator, $3 from, $4 to
  local url="http://localhost:17668/retrieval/data/getData.json"
  local out
  out=$(curl -s -G "$url" --data-urlencode "pv=$2($pv)" --data-urlencode "from=$3" --data-urlencode "to=$4")
  printf '%-34s %-16s bins=%s\n' "$1" "$2" "$(printf '%s' "$out" | perl -MJSON::PP -e 'local $/; my $d=eval{decode_json(<STDIN>)}; print $@ ? "parse-error" : (scalar @{$d->[0]{data}||[]})')"
}
date -u +%FT%TZ
for op in mean_3600 firstSample_3600 lastSample_3600; do
  q 'A LTS with pp (20:00-22:00 12th)' $op 2026-12-12T20:00:00.000Z 2026-12-12T22:00:00.000Z
  q 'B LTS pp + no-pp + MTS (03-06 13th)' $op 2026-12-13T03:00:00.000Z 2026-12-13T06:00:00.000Z
  q 'C no pp files (05:20-05:50 13th)' $op 2026-12-13T05:20:00.000Z 2026-12-13T05:50:00.000Z
done
