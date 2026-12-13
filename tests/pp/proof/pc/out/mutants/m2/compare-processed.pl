#!/usr/bin/env perl
# Compares the answer of a binned operator with a baseline answer and with the raw samples of the same PV and range.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use Pod::Usage qw(pod2usage);
use Scalar::Util qw(looks_like_number);

=head1 NAME

compare-processed.pl - check a binned retrieval answer against a baseline answer, the raw samples and the signal definition

=head1 SYNOPSIS

  perl tests/pp/compare-processed.pl --pv NAME --raw FILE --processed FILE [--baseline FILE] --width SECONDS
      [--signal counter|sine [--counter-raw FILE --counter-pv NAME] [--sine-period SECONDS]]
      [--rel R] [--floor F] [--sine-tol G] [--max-detail N]
  perl tests/pp/compare-processed.pl --help

=head1 DESCRIPTION

Every file is the answer of the retrieval service for one request (C<getData.json>): a JSON array whose first object holds
C<meta.name> and a C<data> array of samples with C<secs>, C<nanos> and C<val>. One run judges one PV. A sample whose value is
not a number (a waveform element list) is not judged and is counted.

A bin is the whole epoch second divided by C<--width>, rounded down; the time stamp of a processed bin lies inside its bin.
Two values are equal when their difference is at most R times the larger absolute value plus F (defaults 1e-9 and 0).

Checks, each with its own verdict:

=over 4

=item C5

Needs C<--baseline>. The processed answer and the baseline answer have the same number of bins, and each bin pair has the
same C<secs> and C<nanos> and equal values.

=item C6

Each processed bin equals the mean of the raw samples whose time falls in that bin. A processed bin with no raw sample is
Failed. A bin of the raw samples that the processed answer omits is counted and not judged.

=item C7

Needs C<--signal counter>. A processed bin is judged only when the raw values of its bin step by exactly 1 in time order;
it must then equal (first + last) / 2 of those values (exact within R). Other bins are counted as not judged.

=item C8

Needs C<--signal sine>, C<--counter-raw> and C<--counter-pv>. Each raw sample of the PV is compared with sin(2 * pi * c / period), where c is
the counter sample with exactly the same C<secs> and C<nanos>; the difference must be at most G (default 2e-12). A sample
with no counter sample of that time is counted and not judged.

=back

A check that judged no bin and no sample is Incomplete. Verdict of the run: Failed when a check is Failed, otherwise
Incomplete when a check is Incomplete, otherwise Passed.

Exit status: 0 Passed, 1 Failed, 3 Incomplete, 2 invalid usage, 77 an input that is missing or cannot be read as described above.

Required: Perl 5.26 or newer and the core modules.

=head1 OPTIONS

=over 4

=item B<--pv> NAME

The PV name; the files must hold this name.

=item B<--raw> FILE, B<--processed> FILE, B<--baseline> FILE

The raw answer, the answer of the operator under test, and the answer of the operator without the condition under test.

=item B<--width> SECONDS

The bin width of the operator.

=item B<--signal> counter|sine, B<--counter-raw> FILE, B<--sine-period> SECONDS

The declared function of the PV (period default 600).

=item B<--rel> R, B<--floor> F, B<--sine-tol> G

The tolerances. F is 1e-9 of the peak-to-peak range of the declared function, and 0 without a declared function.

=item B<--max-detail> N

At most N detail lines per check (default 5).

=item B<--help>

Print this text and exit 0.

=back

=cut

sub fail_usage {
    my ($msg) = @_;
    print STDERR "compare-processed.pl: $msg\n";
    exit 2;
}

sub unreadable {
    my ($msg) = @_;
    print STDERR "compare-processed.pl: $msg\n";
    exit 77;
}

# Reads one retrieval answer and returns its samples as a list of [secs, nanos, val] sorted by time.
sub read_answer {
    my ($file, $pv) = @_;
    open(my $fh, '<', $file) or unreadable("cannot read $file: $!");
    local $/;
    my $text = <$fh>;
    close $fh;
    my $doc = eval { JSON::PP->new->decode($text) };
    unreadable("$file is not JSON: $@") if $@;
    unreadable("$file is not an array of objects") unless ref $doc eq 'ARRAY' && @$doc && ref $doc->[0] eq 'HASH';
    my $name = $doc->[0]{meta}{name};
    unreadable("$file holds PV " . (defined $name ? $name : '(none)') . ", not $pv") unless defined $name && $name eq $pv;
    my $data = $doc->[0]{data};
    unreadable("$file has no data array") unless ref $data eq 'ARRAY';
    my (@samples, $not_numeric);
    for my $s (@$data) {
        unreadable("$file has a sample without secs, nanos and val")
            unless ref $s eq 'HASH' && defined $s->{secs} && defined $s->{nanos} && exists $s->{val};
        if (!ref $s->{val} && looks_like_number($s->{val})) {
            push @samples, [ $s->{secs} + 0, $s->{nanos} + 0, $s->{val} + 0 ];
        } else {
            $not_numeric++;
        }
    }
    @samples = sort { $a->[0] <=> $b->[0] || $a->[1] <=> $b->[1] } @samples;
    return (\@samples, $not_numeric || 0);
}

sub bin_of {
    my ($secs, $width) = @_;
    return int(($secs + $width / 2) / $width);
}

sub equal_within {
    my ($a, $b, $rel, $floor) = @_;
    my $larger = abs($a) > abs($b) ? abs($a) : abs($b);
    return abs($a - $b) <= $rel * $larger + $floor ? 1 : 0;
}

sub verdict_of {
    my ($failed, $judged) = @_;
    return 'Failed' if $failed;
    return 'Incomplete' unless $judged;
    return 'Passed';
}

sub run {
    my (@argv) = @_;
    my %opt = (rel => 1e-9, floor => 0, 'sine-tol' => 2e-12, 'sine-period' => 600, 'max-detail' => 5);
    GetOptionsFromArray(
        \@argv, \%opt, 'pv=s', 'raw=s', 'processed=s', 'baseline=s', 'width=i', 'signal=s', 'counter-raw=s', 'counter-pv=s',
        'sine-period=f', 'rel=f', 'floor=f', 'sine-tol=f', 'max-detail=i', 'help',
    ) or fail_usage('invalid option');
    pod2usage(-verbose => 1, -exitval => 0, -output => \*STDOUT) if $opt{help};
    fail_usage('--pv, --raw, --processed and --width are required')
        unless defined $opt{pv} && defined $opt{raw} && defined $opt{processed} && $opt{width};
    fail_usage('--signal is counter or sine') if defined $opt{signal} && $opt{signal} !~ /\A(?:counter|sine)\z/;
    fail_usage('--signal sine needs --counter-raw') if defined $opt{signal} && $opt{signal} eq 'sine' && !defined $opt{'counter-raw'};

    my $pv    = $opt{pv};
    my $width = $opt{width};
    my ($raw, $raw_other)  = read_answer($opt{raw}, $pv);
    my ($proc, $proc_other) = read_answer($opt{processed}, $pv);
    my ($base) = defined $opt{baseline} ? read_answer($opt{baseline}, $pv) : (undef);

    my %raw_in_bin;
    for my $s (@$raw) {
        push @{ $raw_in_bin{ bin_of($s->[0], $width) } }, $s;
    }

    my (%verdict, %text);
    my $detail = sub {
        my ($check, $line) = @_;
        $text{$check}{n}++;
        push @{ $text{$check}{lines} }, $line if $text{$check}{n} <= $opt{'max-detail'};
    };

    # C5
    if ($base) {
        my ($failed, $judged) = (0, 0);
        if (@$proc != @$base) {
            $failed++;
            $detail->(C5 => sprintf('bin counts differ: processed %d, baseline %d', scalar @$proc, scalar @$base));
        }
        my $n = @$proc < @$base ? scalar @$proc : scalar @$base;
        for my $i (0 .. $n - 1) {
            my ($p, $b) = ($proc->[$i], $base->[$i]);
            $judged++;
            if ($p->[0] != $b->[0] || $p->[1] != $b->[1]) {
                $failed++;
                $detail->(C5 => sprintf('bin %d time differs: processed %d.%09d, baseline %d.%09d', $i, @$p[ 0, 1 ], @$b[ 0, 1 ]));
            } elsif (!equal_within($p->[2], $b->[2], $opt{rel}, $opt{floor})) {
                $failed++;
                $detail->(C5 => sprintf('bin %d value differs: processed %.17g, baseline %.17g', $i, $p->[2], $b->[2]));
            }
        }
        $verdict{C5} = verdict_of($failed, $judged);
        $text{C5}{summary} = sprintf('processed %d bins, baseline %d bins, %d pairs judged, %d failures', scalar @$proc, scalar @$base, $judged, $failed);
    }

    # C6 and C7
    my %seen_bin;
    my ($f6, $j6, $f7, $j7, $skip7) = (0, 0, 0, 0, 0);
    for my $p (@$proc) {
        my $bin = bin_of($p->[0], $width);
        $seen_bin{$bin} = 1;
        my $samples = $raw_in_bin{$bin};
        if (!$samples) {
            $f6++;
            $detail->(C6 => sprintf('bin %d (time %d) has no raw sample', $bin, $p->[0]));
            next;
        }
        my $sum = 0;
        $sum += $_->[2] for @$samples;
        my $mean = $sum / @$samples;
        $j6++;
        if (!equal_within($p->[2], $mean, $opt{rel}, $opt{floor})) {
            $f6++;
            $detail->(C6 => sprintf('bin %d (time %d) value %.17g, raw mean %.17g over %d samples', $bin, $p->[0], $p->[2], $mean, scalar @$samples));
        }
        next unless defined $opt{signal} && $opt{signal} eq 'counter';
        my $steps = 1;
        for my $i (1 .. $#$samples) {
            $steps = 0 if $samples->[$i][2] - $samples->[ $i - 1 ][2] != 1;
        }
        if (!$steps) {
            $skip7++;
            next;
        }
        my $expected = ($samples->[0][2] + $samples->[-1][2]) / 2;
        $j7++;
        if (!equal_within($p->[2], $expected, $opt{rel}, 0)) {
            $f7++;
            $detail->(C7 => sprintf('bin %d (time %d) value %.17g, (first + last) / 2 = %.17g', $bin, $p->[0], $p->[2], $expected));
        }
    }
    my $omitted = grep { !$seen_bin{$_} } keys %raw_in_bin;
    $verdict{C6} = verdict_of($f6, $j6);
    $text{C6}{summary} = sprintf('%d bins judged, %d failures, %d raw bins omitted by the answer and not judged, %d non-numeric samples not judged',
        $j6, $f6, $omitted, $proc_other + $raw_other);
    if (defined $opt{signal} && $opt{signal} eq 'counter') {
        $verdict{C7} = verdict_of($f7, $j7);
        $text{C7}{summary} = sprintf('%d bins judged, %d failures, %d bins not judged (steps other than 1)', $j7, $f7, $skip7);
    }

    # C8
    if (defined $opt{signal} && $opt{signal} eq 'sine') {
        my ($counter) = read_answer($opt{'counter-raw'}, $opt{'counter-pv'});
        my %counter_at = map { ("$_->[0].$_->[1]" => $_->[2]) } @$counter;
        my ($f8, $j8, $unpaired) = (0, 0, 0);
        my $pi = 4 * atan2(1, 1);
        for my $s (@$raw) {
            my $c = $counter_at{"$s->[0].$s->[1]"};
            if (!defined $c) {
                $unpaired++;
                next;
            }
            $j8++;
            my $expected = sin(2 * $pi * $c / $opt{'sine-period'});
            if (abs($s->[2] - $expected) > $opt{'sine-tol'}) {
                $f8++;
                $detail->(C8 => sprintf('time %d.%09d value %.17g, formula %.17g, counter %.17g', @$s[ 0, 1 ], $s->[2], $expected, $c));
            }
        }
        $verdict{C8} = verdict_of($f8, $j8);
        $text{C8}{summary} = sprintf('%d samples judged, %d failures, %d samples without a counter sample of the same time not judged', $j8, $f8, $unpaired);
    }

    print "$pv\n";
    my $run = 'Passed';
    for my $check (qw(C5 C6 C7 C8)) {
        next unless defined $verdict{$check};
        printf "  [ %-10s ] %s %s\n", $verdict{$check}, $check, $text{$check}{summary};
        printf "      %s\n", $_ for @{ $text{$check}{lines} || [] };
        $run = 'Failed' if $verdict{$check} eq 'Failed';
        $run = 'Incomplete' if $verdict{$check} eq 'Incomplete' && $run ne 'Failed';
    }
    print "Run: $run\n";
    return $run eq 'Passed' ? 0 : $run eq 'Failed' ? 1 : 3;
}

exit run(@ARGV);
