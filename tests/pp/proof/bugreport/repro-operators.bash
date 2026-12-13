#!/bin/bash
# Reproduce on the appliance host: for a PV whose LTS partitions carry cached post-processor
# files, (1) a consolidated operator returns no bins, (2) removing the cached file of one of
# two partitions removes that partition's data from the answer of an operator that is not
# consolidated. Moved files are restored by the EXIT trap. Needs curl, perl, sudo.
set -u
PV='AASOAK:PP:CNT01'
DIR='/arch/lts/ArchiverStore/AASOAK/PP'
ASIDE='/arch/pp-aside-repro'
FROM='2026-12-12T10:00:00.000Z'
TO='2026-12-12T11:59:59.999Z'    # touches only the partitions of hours 10 and 11
URL='http://localhost:17668/retrieval/data/getData.json'
# operator : cached-file extension
OPS='mean_3600:mean_3600 min_3600:min_3600 max_3600:max_3600 std_3600:std_3600 count_3600:count_3600 median_3600:median_3600 mean_900:mean optimized_100:optimized_100 firstSample_3600:firstSample_3600 deadBand:deadBand ignoreflyers_3600_3:ignoreflyers_3600_3.0'
moved=()
restore() { local f; for f in "${moved[@]}"; do sudo -n mv -n "$ASIDE/$f" "$DIR/$f"; done; moved=(); }
trap restore EXIT
bins() { curl -s -G "$URL" --data-urlencode "pv=$1($PV)" --data-urlencode "from=$FROM" --data-urlencode "to=$TO" |
  perl -MJSON::PP -e 'local $/; my $d=eval{decode_json(<STDIN>)}; print $@ ? "parse-error" : scalar @{$d->[0]{data}||[]}'; }
mv_aside() { local f; for f in "$@"; do sudo -n mv -n "$DIR/$f" "$ASIDE/$f" && moved+=("$f"); done; }
echo "run-start $(date -u +%FT%TZ)"
curl -s http://localhost:17665/mgmt/bpl/getVersions; echo
sudo -n mkdir -p "$ASIDE"
echo "range $FROM .. $TO"
printf '%-22s %-8s %-14s %-14s %-8s\n' operator cached all-aside hour11-aside restored
for pair in $OPS; do
  op=${pair%%:*}; ext=${pair#*:}
  e=${ext//./\\.}
  files=$(sudo -n ls "$DIR" | grep -E "^CNT01:2026_12_12_1[01]\.${e}\$")
  [ "$(printf '%s\n' "$files" | grep -c .)" -eq 2 ] || { echo "$op: expected 2 cached files"; continue; }
  with=$(bins "$op")
  mv_aside $files;                      all=$(bins "$op"); restore
  mv_aside "CNT01:2026_12_12_11.${ext}"; h11=$(bins "$op"); restore
  after=$(bins "$op")
  printf '%-22s %-8s %-14s %-14s %-8s\n' "$op" "$with" "$all" "$h11" "$after"
done
echo "control (no cached files at all for this PV)"
echo "SIN01 mean_3600 $(curl -s -G "$URL" --data-urlencode 'pv=mean_3600(AASOAK:PP:SIN01)' --data-urlencode "from=$FROM" --data-urlencode "to=$TO" | perl -MJSON::PP -e 'local $/; my $d=decode_json(<STDIN>); print scalar @{$d->[0]{data}}')"
echo "skip-log-lines-total $(sudo -n grep -c 'Skipping event stream without a desc' /var/log/messages)"
echo "run-end $(date -u +%FT%TZ)"
