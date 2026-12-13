#!/usr/bin/env perl
# Checks the pp files of the partitions of a range (C3) and that raw files keep their hashes (C9).
use strict;
use warnings;
use Getopt::Long qw(GetOptionsFromArray);
use Pod::Usage qw(pod2usage);
use Time::Local qw(timegm);

=head1 NAME

check-pp-files.pl - check the post-processor files of a range and the hashes of raw files

=head1 SYNOPSIS

  perl tests/pp/check-pp-files.pl partitions --listing FILE --final-name NAME --from UTC --to UTC
      --extension EXT --condition pp|baseline [--max-detail N]
  perl tests/pp/check-pp-files.pl hashes --before FILE --after FILE [--suffix .pb] [--max-detail N]
  perl tests/pp/check-pp-files.pl --help

=head1 DESCRIPTION

B<partitions> (check C3). The listing is the output of
C<find DIR -type f -printf '%f\t%s\t%T@\n'> taken on the store of the PV at the start of the query: one line per file
with the name, the size in bytes and the modification time in seconds with nine fraction digits. The partitions of the
range are the hours from the hour of C<--from> to the hour of C<--to>; a C<--to> exactly on the start of an hour is
refused (exit 2), because the rule for that case is not decided. The files of a partition are named
C<NAME:YYYY_MM_DD_HH.pb> (raw) and C<NAME:YYYY_MM_DD_HH.EXT> (post processor); C<NAME> is the last component of the PV name.

Every partition must hold its raw file; the range is served from that store. With C<--condition pp> every partition must
also hold the file with exactly the extension EXT, and that file must be current: its modification time is not older than
that of the raw file of the same partition (whole seconds, then the nine fraction digits). With C<--condition baseline> no
partition may hold a file with that extension. Files of other extensions are not judged.

B<hashes> (check C9). C<--before> and C<--after> are C<sha256sum> outputs. Only the names that end with C<--suffix>
(default C<.pb>) are judged. A name with another hash, a name only in C<--before> and a name only in C<--after> each make the
run Failed.

A check that judged nothing is Incomplete. Exit status: 0 Passed, 1 Failed, 3 Incomplete, 2 invalid usage, 77 an input that
is missing or cannot be read as described above.

Required: Perl 5.26 or newer and the core modules.

=head1 OPTIONS

=over 4

=item B<--listing> FILE, B<--final-name> NAME, B<--from> UTC, B<--to> UTC, B<--extension> EXT, B<--condition> pp|baseline

The inputs of B<partitions>. The times are C<YYYY-MM-DDTHH:MM:SS[.fff]Z>.

=item B<--before> FILE, B<--after> FILE, B<--suffix> TEXT

The inputs of B<hashes>.

=item B<--max-detail> N

At most N detail lines (default 5).

=item B<--help>

Print this text and exit 0.

=back

=cut

sub fail_usage {
    my ($msg) = @_;
    print STDERR "check-pp-files.pl: $msg\n";
    exit 2;
}

sub unreadable {
    my ($msg) = @_;
    print STDERR "check-pp-files.pl: $msg\n";
    exit 77;
}

sub slurp_lines {
    my ($file) = @_;
    open(my $fh, '<', $file) or unreadable("cannot read $file: $!");
    my @lines = <$fh>;
    close $fh;
    chomp @lines;
    return @lines;
}

# Returns (whole seconds, nanoseconds) of a UTC time text.
sub parse_utc {
    my ($text, $what) = @_;
    fail_usage("$what is not YYYY-MM-DDTHH:MM:SS[.fff]Z: $text")
        unless $text =~ /\A(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)(?:\.(\d{1,9}))?Z\z/;
    my $secs  = timegm($6, $5, $4, $3, $2 - 1, $1);
    my $nanos = defined $7 ? $7 . ('0' x (9 - length $7)) : '000000000';
    return ($secs, $nanos + 0);
}

# Returns (whole seconds, nine fraction digits) of an mtime text such as 1797129609.9082748410.
sub parse_mtime {
    my ($text, $name) = @_;
    unreadable("listing line of $name has an mtime that is not seconds.fraction: $text") unless $text =~ /\A(\d+)(?:\.(\d+))?\z/;
    my $frac = defined $2 ? substr($2 . '000000000', 0, 9) : '000000000';
    return ($1 + 0, $frac + 0);
}

sub older_than {
    my ($a, $b) = @_;
    return $a->[0] < $b->[0] || ($a->[0] == $b->[0] && $a->[1] < $b->[1]) ? 1 : 0;
}

sub hour_name {
    my ($secs) = @_;
    my @t = gmtime($secs);
    return sprintf('%04d_%02d_%02d_%02d', $t[5] + 1900, $t[4] + 1, $t[3], $t[2]);
}

sub partitions {
    my (@argv) = @_;
    my %opt = ('max-detail' => 5);
    GetOptionsFromArray(\@argv, \%opt, 'listing=s', 'final-name=s', 'from=s', 'to=s', 'extension=s', 'condition=s', 'max-detail=i')
        or fail_usage('invalid option');
    for my $k (qw(listing final-name from to extension condition)) {
        fail_usage("--$k is required") unless defined $opt{$k};
    }
    fail_usage('--condition is pp or baseline') unless $opt{condition} =~ /\A(?:pp|baseline)\z/;
    my ($from_s) = parse_utc($opt{from}, '--from');
    my ($to_s, $to_ns) = parse_utc($opt{to}, '--to');
    fail_usage('--to is exactly on the start of a partition; the rule for that case is not decided')
        if $to_s % 3600 == 0 && $to_ns == 0;
    fail_usage('--from is after --to') if $from_s > $to_s;

    my %mtime;
    for my $line (slurp_lines($opt{listing})) {
        next if $line eq '';
        my ($name, $size, $mt) = split /\t/, $line;
        unreadable("listing line has no name, size and mtime: $line") unless defined $mt;
        $mtime{$name} = [ parse_mtime($mt, $name) ];
    }

    my $first = int($from_s / 3600) + 1;
    my $last  = int($to_s / 3600);
    my ($failed, $judged, @detail) = (0, 0);
    printf "partitions in range: %d (%s .. %s)\n", $last - $first + 1, hour_name($first * 3600), hour_name($last * 3600);
    for my $h ($first .. $last) {
        my $part = hour_name($h * 3600);
        my $raw  = "$opt{'final-name'}:$part.pb";
        my $pp   = "$opt{'final-name'}:$part.$opt{extension}";
        $judged++;
        if (!$mtime{$raw}) {
            $failed++;
            push @detail, "$part: raw file missing";
            next;
        }
        if ($opt{condition} eq 'pp') {
            if (!$mtime{$pp}) {
                $failed++;
                push @detail, "$part: $opt{extension} file missing";
            } elsif (older_than($mtime{$pp}, $mtime{$raw})) {
                $failed++;
                push @detail, sprintf('%s: %s file not current, %d s older than the raw file', $part, $opt{extension}, $mtime{$raw}[0] - $mtime{$pp}[0]);
            }
        } elsif ($mtime{$pp}) {
            $failed++;
            push @detail, "$part: $opt{extension} file present";
        }
    }
    my $verdict = $failed ? 'Failed' : $judged ? 'Passed' : 'Incomplete';
    printf "  [ %-10s ] C3 %s, %d partitions judged, %d failures\n", $verdict, $opt{condition}, $judged, $failed;
    my $n = 0;
    for my $d (@detail) {
        last if ++$n > $opt{'max-detail'};
        print "      $d\n";
    }
    print "Run: $verdict\n";
    return $verdict eq 'Passed' ? 0 : $verdict eq 'Failed' ? 1 : 3;
}

sub read_hashes {
    my ($file, $suffix) = @_;
    my %h;
    for my $line (slurp_lines($file)) {
        next if $line eq '';
        unreadable("$file has a line that is not sha256sum output: $line") unless $line =~ /\A([0-9a-f]{64})  (.+)\z/;
        next unless substr($2, -length $suffix) eq $suffix;
        $h{$2} = $1;
    }
    return \%h;
}

sub hashes {
    my (@argv) = @_;
    my %opt = (suffix => '.pb', 'max-detail' => 5);
    GetOptionsFromArray(\@argv, \%opt, 'before=s', 'after=s', 'suffix=s', 'max-detail=i') or fail_usage('invalid option');
    fail_usage('--before and --after are required') unless defined $opt{before} && defined $opt{after};
    my $before = read_hashes($opt{before}, $opt{suffix});
    my $after  = read_hashes($opt{after},  $opt{suffix});
    my ($changed, $missing, $added, @detail) = (0, 0, 0);
    for my $n (sort keys %$before) {
        if (!exists $after->{$n}) {
            $missing++;
            push @detail, "$n: missing after";
        } elsif ($before->{$n} ne $after->{$n}) {
            $changed++;
            push @detail, "$n: hash changed";
        }
    }
    for my $n (sort keys %$after) {
        next if exists $before->{$n};
        $added++;
        push @detail, "$n: added";
    }
    my $judged  = scalar keys %$before;
    my $failed  = $changed + $missing + $added;
    my $verdict = $failed ? 'Failed' : $judged ? 'Passed' : 'Incomplete';
    printf "  [ %-10s ] C9 %d files judged, changed %d, missing %d, added %d\n", $verdict, $judged, $changed, $missing, $added;
    my $n = 0;
    for my $d (@detail) {
        last if ++$n > $opt{'max-detail'};
        print "      $d\n";
    }
    print "Run: $verdict\n";
    return $verdict eq 'Passed' ? 0 : $verdict eq 'Failed' ? 1 : 3;
}

sub main {
    my (@argv) = @_;
    pod2usage(-verbose => 1, -exitval => 0, -output => \*STDOUT) if grep { $_ eq '--help' } @argv;
    my $cmd = shift @argv;
    fail_usage('the first argument is partitions or hashes') unless defined $cmd;
    return partitions(@argv) if $cmd eq 'partitions';
    return hashes(@argv)     if $cmd eq 'hashes';
    fail_usage("unknown subcommand $cmd");
}

exit main(@ARGV);
