#!/usr/bin/env perl
# Checks that every archived raw sample equals a sample that a Channel Access monitor log recorded.
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use JSON::PP;
use Pod::Usage qw(pod2usage);
use Scalar::Util qw(looks_like_number);
use Time::Local qw(timegm);

=head1 NAME

compare-raw-to-monitor.pl - compare archived raw samples with a camonitor log of the same PVs

=head1 SYNOPSIS

  perl tests/pp/compare-raw-to-monitor.pl --log-utc --log FILE [--log FILE ...] --raw FILE [--raw FILE ...]
      [--max-detail N]
  perl tests/pp/compare-raw-to-monitor.pl --help

=head1 DESCRIPTION

Each C<--raw> file is the answer of the retrieval service for one request (C<getData.json>): a JSON array of objects that
hold C<meta.name> and a C<data> array of samples with C<secs>, C<nanos> and C<val>. Each C<--log> file is the unmodified
output of C<camonitor> run with C<-g 17>, so that a double is printed with all its digits: one line per update, the PV name,
the date and time with microseconds, and the value (a waveform: the element count, then the elements).

An archived sample matches a logged sample of the same PV when the logged time equals the archived time and the values are
equal. The archived time is C<secs> and C<nanos> rounded to the nearest microsecond (half up, carrying into the second),
because C<camonitor> prints the nearest microsecond; the log time is read as it stands. The rule was decided by the owner and
is not taken from the data: a sample that does not match under it is reported, and the rule is not changed to fit. The values
are compared as numbers of double precision, element by element for a waveform, with no tolerance.

The log times are read as UTC, so the log must come from a C<camonitor> that ran with C<TZ=UTC>; C<--log-utc> states that
and is required. A sample whose time is before the first or after the last logged update of its PV is counted as outside
the log and is not judged. The number of archived and of logged samples is reported and is not judged: the archive can hold
fewer samples than the log.

Verdict of one PV: Failed when an archived sample has no logged sample of the same time, or has one with another value;
otherwise Incomplete when its log has a line that reports a lost connection (a line with C<***>), when a sample is outside
the log, when it has no archived sample, or when the PV is absent from the log; otherwise Passed. The run is Failed when
one PV is Failed, otherwise Incomplete when one PV is Incomplete or a log line could not be parsed, otherwise Passed.
A confirmed Failed stays visible when other evidence is missing.

Required: Perl 5.26 or newer and the core modules.

=head1 OPTIONS

=over 4

=item B<--raw> FILE

A retrieval answer. Repeatable. Samples of the same PV and time in several files count once.

=item B<--log> FILE

A camonitor log. Repeatable (a restarted observer writes a new file).

=item B<--log-utc>

States that the log times are UTC. Required.

=item B<--max-detail> N

The number of mismatching samples listed for each PV. Default 5.

=item B<--help>

Print this text and exit 0.

=back

=head1 EXIT STATUS

0 Passed, 1 Failed, 3 Incomplete, 2 invalid usage, 77 an input that is missing or cannot be read as described above.

=cut

my $PASSED     = 0;
my $FAILED     = 1;
my $USAGE      = 2;
my $INCOMPLETE = 3;
my $UNUSABLE   = 77;

sub usage_error {
    my ($message) = @_;
    print STDERR "compare-raw-to-monitor.pl: $message\n";
    return $USAGE;
}

sub unusable {
    my ($message) = @_;
    print STDERR "compare-raw-to-monitor.pl: $message\n";
    return $UNUSABLE;
}

sub read_bytes {
    my ($path) = @_;
    open(my $in, '<:raw', $path) or return;
    local $/;
    my $bytes = <$in>;
    close($in);
    return $bytes;
}

# Returns (\%archived, undef) or (undef, $message). archived{pv} is a list of [secs, usec, value].
sub load_raw {
    my ($paths) = @_;
    my (%archived, %seen);
    for my $path (@$paths) {
        my $bytes = read_bytes($path);
        return (undef, "cannot read $path: $!") unless defined $bytes;
        my $decoded = eval { JSON::PP->new->utf8->decode($bytes) };
        return (undef, "$path is not JSON: $@") unless defined $decoded;
        return (undef, "$path does not hold an array of objects") unless ref $decoded eq 'ARRAY';
        for my $object (@$decoded) {
            my $name = ref $object eq 'HASH' && ref $object->{meta} eq 'HASH' ? $object->{meta}{name} : undef;
            return (undef, "$path holds an object without meta.name") unless defined $name;
            return (undef, "$path holds no data array for $name") unless ref $object->{data} eq 'ARRAY';
            $archived{$name} //= [];
            for my $sample (@{ $object->{data} }) {
                for my $field (qw(secs nanos val)) {
                    return (undef, "$path holds a sample of $name without $field")
                        unless ref $sample eq 'HASH' && defined $sample->{$field};
                }
                next if $seen{$name}{"$sample->{secs}.$sample->{nanos}"}++;
                my $micro = int(($sample->{nanos} + 500) / 1000);    # camonitor rounds to the nearest microsecond
                my $secs  = $sample->{secs};
                if ($micro >= 1_000_000) {
                    $micro -= 1_000_000;
                    $secs++;
                }
                push @{ $archived{$name} }, [ $secs, $micro, $sample->{val} ];
            }
        }
    }
    return (\%archived, undef);
}

# Reads the logs for the PVs of %$archived. Returns a hash reference with the logged updates inside the window of each PV
# and, for each PV, the first and last logged time, the count of updates, the lines that report a lost connection, and the
# number of lines that could not be parsed.
sub load_logs {
    my ($paths, $archived) = @_;
    my %window;
    for my $pv (keys %$archived) {
        my @secs = map { $_->[0] } @{ $archived->{$pv} };
        next unless @secs;
        my ($low, $high) = ($secs[0], $secs[0]);
        for my $s (@secs) {
            $low  = $s if $s < $low;
            $high = $s if $s > $high;
        }
        $window{$pv} = [ $low, $high ];
    }
    my %log = (updates => {}, first => {}, last => {}, count => {}, lost => {}, unparsed => 0);
    for my $path (@$paths) {
        open(my $in, '<:raw', $path) or return (undef, "cannot read $path: $!");
        while (my $line = <$in>) {
            $line =~ s/\r?\n\z//;
            if ($line =~ /^(\S+)\s+(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)\.(\d{6})\s+(.*?)\s*\z/) {
                my ($pv, $y, $mo, $d, $h, $mi, $s, $us, $rest) = ($1, $2, $3, $4, $5, $6, $7, $8, $9);
                next unless exists $archived->{$pv};
                my $epoch = timegm($s, $mi, $h, $d, $mo - 1, $y);
                my $stamp = $epoch * 1_000_000 + $us;
                $log{count}{$pv}++;
                $log{first}{$pv} = $stamp if !defined $log{first}{$pv} || $stamp < $log{first}{$pv};
                $log{last}{$pv}  = $stamp if !defined $log{last}{$pv}  || $stamp > $log{last}{$pv};
                my $w = $window{$pv} or next;
                next if $epoch < $w->[0] - 1 || $epoch > $w->[1] + 1;
                push @{ $log{updates}{$pv}{"$epoch.$us"} }, $rest;
            }
            elsif ($line =~ /^(\S+)\s.*\*\*\*/) {
                $log{lost}{$1}++ if exists $archived->{$1};
            }
            elsif ($line ne '') {
                $log{unparsed}++;
            }
        }
        close($in);
    }
    return (\%log, undef);
}

sub number_equal {
    my ($archived, $logged) = @_;
    return 0 unless defined $archived && defined $logged;
    return 0 unless looks_like_number($archived) && looks_like_number($logged);
    return $archived == $logged ? 1 : 0;
}

# The logged text of one update against the archived value (a number or a list of numbers).
sub value_equal {
    my ($archived, $text) = @_;
    my @token = split ' ', $text;
    return 0 unless @token;
    if (ref $archived eq 'ARRAY') {
        my $count = shift @token;
        return 0 unless $count =~ /\A\d+\z/ && $count == @$archived && @token >= $count;
        for my $i (0 .. $#$archived) {
            return 0 unless number_equal($archived->[$i], $token[$i]);
        }
        return 1;
    }
    return number_equal($archived, $token[0]);
}

sub show_value {
    my ($value) = @_;
    return '[' . join(' ', map { sprintf('%.17g', $_) } @$value) . ']' if ref $value eq 'ARRAY';
    return looks_like_number($value) ? sprintf('%.17g', $value) : "$value";
}

sub utc_text {
    my ($secs, $usec) = @_;
    my @t = gmtime($secs);
    return sprintf('%04d-%02d-%02dT%02d:%02d:%02d.%06dZ', $t[5] + 1900, $t[4] + 1, $t[3], $t[2], $t[1], $t[0], $usec);
}

sub judge {
    my ($archived, $log, $max_detail) = @_;
    my (%result, @detail);
    for my $pv (sort keys %$archived) {
        my %n = (archived => scalar @{ $archived->{$pv} }, logged => $log->{count}{$pv} // 0,
                 matched => 0, wrong_value => 0, no_log_sample => 0, outside => 0);
        my $listed = 0;
        for my $sample (@{ $archived->{$pv} }) {
            my ($secs, $usec, $value) = @$sample;
            my $first = $log->{first}{$pv};
            my $last  = $log->{last}{$pv};
            my $stamp = $secs * 1_000_000 + $usec;
            if (!defined $first || $stamp < $first || $stamp > $last) {
                $n{outside}++;
                next;
            }
            my $key  = sprintf('%d.%06d', $secs, $usec);
            my $list = $log->{updates}{$pv}{$key};
            if (!$list) {
                $n{no_log_sample}++;
                push @detail, sprintf('%s %s archived %s: no logged sample at this time', $pv, utc_text($secs, $usec), show_value($value))
                    if $listed++ < $max_detail;
                next;
            }
            if (grep { value_equal($value, $_) } @$list) {
                $n{matched}++;
            }
            else {
                $n{wrong_value}++;
                push @detail, sprintf('%s %s archived %s, logged %s', $pv, utc_text($secs, $usec), show_value($value),
                    join(' | ', map { length($_) > 80 ? substr($_, 0, 80) . '...' : $_ } @$list))
                    if $listed++ < $max_detail;
            }
        }
        $n{lost} = $log->{lost}{$pv} // 0;
        my $verdict;
        if ($n{wrong_value} || $n{no_log_sample}) {
            $verdict = 'Failed';
        }
        elsif ($n{lost} || $n{outside} || !$n{archived} || !$n{logged}) {
            $verdict = 'Incomplete';
        }
        else {
            $verdict = 'Passed';
        }
        $n{verdict} = $verdict;
        $result{$pv} = \%n;
    }
    return (\%result, \@detail);
}

sub main {
    my @argv = @_;
    my (@raw, @log, $log_utc, $help);
    my $max_detail = 5;
    GetOptionsFromArray(\@argv, 'raw=s' => \@raw, 'log=s' => \@log, 'log-utc' => \$log_utc,
        'max-detail=i' => \$max_detail, 'help' => \$help) or return usage_error('invalid option');
    if ($help) {
        pod2usage(-exitval => 'NOEXIT', -verbose => 1, -output => \*STDOUT);
        return $PASSED;
    }
    return usage_error('unexpected argument') if @argv;
    return usage_error('--raw is required') unless @raw;
    return usage_error('--log is required') unless @log;
    return usage_error('--log-utc is required: the log times are read as UTC') unless $log_utc;
    return usage_error('--max-detail must not be negative') if $max_detail < 0;

    my ($archived, $raw_error) = load_raw(\@raw);
    return unusable($raw_error) unless $archived;
    my ($log, $log_error) = load_logs(\@log, $archived);
    return unusable($log_error) unless $log;

    my ($result, $detail) = judge($archived, $log, $max_detail);
    printf("%-28s %9s %9s %9s %7s %7s %8s %5s %s\n", qw(PV archived logged matched wrong no_log outside lost verdict));
    my %count;
    for my $pv (sort keys %$result) {
        my $n = $result->{$pv};
        printf("%-28s %9d %9d %9d %7d %7d %8d %5d %s\n", $pv, @{$n}{qw(archived logged matched wrong_value no_log_sample outside lost verdict)});
        $count{ $n->{verdict} }++;
    }
    print "$_\n" for @$detail;
    print "unparsed log lines: $log->{unparsed}\n";
    my $run = $count{Failed} ? 'Failed' : ($count{Incomplete} || $log->{unparsed}) ? 'Incomplete' : 'Passed';
    printf("PVs: %d Passed, %d Failed, %d Incomplete. Run: %s\n", $count{Passed} // 0, $count{Failed} // 0,
        $count{Incomplete} // 0, $run);
    return $run eq 'Failed' ? $FAILED : $run eq 'Incomplete' ? $INCOMPLETE : $PASSED;
}

my $status = main(@ARGV);
exit $status;
