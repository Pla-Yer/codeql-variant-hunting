#!/usr/bin/env perl
# dedup_ninja.pl — single-pass removal of all duplicate-output build edges
# across every .ninja file in an OpenHarmony out dir.
#
# Problem: OpenHarmony `gn gen` for rk3568 emits (a) self-referential stamp
# edges `build X: stamp X` (redundant, conflicts with the real action rule that
# also produces X) and (b) test targets that compile the same .cpp to the same
# .o output path via two subninja files. ninja's loader refuses to start when
# two rules produce the same output ("multiple rules generate ..."), which
# blocks ALL builds (even unrelated ones like graphic_2d).
#
# Fix: for each output path produced by 2+ `build <out>: ...` edges, keep the
# FIRST occurrence (by file scan order) and delete the rest (the build line
# plus any immediately following indented variable/continuation lines). The
# removed edges are in apps/tests of OTHER subsystems and do not affect
# graphic_2d module compilation.
#
# Run AFTER `gn gen out/rk3568`. Re-run any time gn gen regenerates the tree.
#
#   usage: perl dedup_ninja.pl <out_dir>
use strict; use warnings;
my $OUT = $ARGV[0] or die "usage: $0 <out_dir>\n";
my @files;
open my $ff, '-|', "find '$OUT' -type f -name '*.ninja'" or die "find: $!";
while (<$ff>) { chomp; push @files, $_; }
close $ff;
my %seen; @files = grep { -f && !$seen{$_}++ } @files;

my %out2edges;
for my $f (@files) {
  open my $fh, '<', $f or next;
  my @lines = <$fh>; close $fh;
  for (my $i = 0; $i < @lines; $i++) {
    # Capture ALL outputs on the build edge (multi-output edges like
    # `build outA outB: rule | deps` are common in OH gn-gen output; the old
    # `(\S+)` regex only saw the first output and missed conflicts where a
    # later output (e.g. a .stamp) is also produced by a redundant self-ref
    # stamp edge. Parse every whitespace-separated token before the first
    # `: ` separator and register each as an output of this edge.
    if ($lines[$i] =~ /^build\s+(.+?):\s/) {
      my @outs = split /\s+/, $1;
      for my $out (@outs) { push @{$out2edges{$out}}, [$f, $i]; }
    }
  }
}

my %del; my $dup_outs = 0; my $edges_to_del = 0;
for my $out (keys %out2edges) {
  my @e = @{$out2edges{$out}};
  next if @e <= 1;
  $dup_outs++;
  shift @e;  # keep first
  $edges_to_del += scalar @e;
  $del{$_->[0]}{$_->[1]} = 1 for @e;
}

my $files_touched = 0;
for my $f (keys %del) {
  open my $fh, '<', $f or next;
  my @lines = <$fh>; close $fh;
  my @new; my $i = 0;
  while ($i < @lines) {
    if ($del{$f}{$i}) {
      $i++;  # skip build line
      while ($i < @lines && $lines[$i] =~ /^[ \t]/) { $i++; }  # skip indented vars
    } else {
      push @new, $lines[$i]; $i++;
    }
  }
  open my $wh, '>', $f or next;
  print $wh @new; close $wh;
  $files_touched++;
}

print "scanned files: ", scalar(@files), "\n";
print "duplicate outputs: $dup_outs\n";
print "edges removed: $edges_to_del\n";
print "files rewritten: $files_touched\n";
