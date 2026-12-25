#!/usr/bin/env perl
# Run via smoke.sh. All approval and Git fixtures live in its disposable projects.
use strict;
use warnings;
use FindBin qw($Bin);
use File::Copy qw(copy);
use Test::More;
use lib "$Bin/../scripts/lib";
use BlueprintScan qw(parse_markdown_text);

my ($full, $lean, $tmp) = @ARGV;
die 'run bash tests/smoke.sh' unless $tmp && -d $tmp && index($full, "$tmp/") == 0;
my $root = "$Bin/..";
my ($v, $d, $p, $sc) = map { "$root/scripts/$_.sh" } qw(validate-docs review-digest preflight scaffold);
my ($idx, $pre, $chk, $phase, $mem) = qw(docs/00-index.md docs/checklists/pre-execution.md
    docs/checklists/requirements.md docs/phases/phase-01-setup.md docs/agents/14-project-memory.md);
sub read_file {
    open my $fh, '<:raw', $_[0] or die "$_[0]: $!";
    local $/;
    return scalar <$fh> // '';
}
sub write_file {
    open my $fh, '>:raw', $_[0] or die "$_[0]: $!";
    print $fh $_[1] or die $!;
    close $fh or die $!;
}
sub edit {
    my ($file, $code) = @_;
    local $_ = read_file($file);
    $code->();
    write_file($file, $_);
}
sub check {
    my ($title, $want, $pattern, @cmd) = @_;
    my $pid = open my $fh, '-|';
    die $! unless defined $pid;
    if (!$pid) {
        open STDERR, '>&', \*STDOUT or die $!;
        exec @cmd or die $!;
    }
    local $/;
    my $out = <$fh> // '';
    close $fh;
    my $status = $?;
    ok($status == ($want << 8) && $out =~ $pattern &&
        (!$want || $out !~ /^Result: READY/m) && $out !~ /uninitialized|syntax error|Can't open/,
        $title) or diag("status $status, expected $want and $pattern\n$out");
    return $out;
}
sub run_ok { system(@_) == 0 or die "@_ failed" }

my $custom = "$tmp/custom project";
run_ok('cp','-R',$lean,$custom);
# Custom uses the full agent pack. Include paths with spaces in the project name.
run_ok('cp','-R',"$full/docs/agents/.", "$custom/docs/agents");
edit("$custom/$idx", sub {
    s/Project mode \| Lean mode/Project mode | Custom subset/;
    s/\| No — lean mode \|/| Not asked |/g;
    s/^(\| `docs\/agents\/.*)N\/A — lean mode/$1Pending/gm;
    s/N\/A — lean mode/N\/A — custom subset/g;
});
for my $dir ($lean, $custom) {
    for my $pair (['08-api-spec.md','API'],['09-uiux-spec.md','UI']) {
        my ($name, $why) = @$pair;
        if ($dir eq $lean) {
            # Skipped brownfield templates deliberately stay on disk.
            write_file("$dir/docs/$name", "TODO [Fill: unused template]\n");
        } else {
            unlink "$dir/docs/$name" or die $!;
        }
        edit("$dir/$idx", sub {
            s/\Q$name\E \| Draft/$name | N\/A/;
            s/^(\| 2 \| `\Q$name\E`[^|]*\|) \|/$1 N\/A |/m;
            s/^(\| `docs\/\Q$name\E` .*)Pending/$1N\/A — no $why/m;
            s/^(\| `docs\/checklists\/web-launch.md` .*)Not yet due/$1N\/A — no web UI/m;
        });
    }
}
for my $dir ($full, $lean, $custom) {
    my $mode = $dir eq $full ? 'full' : $dir eq $lean ? 'lean' : 'custom';
    my $opt = $mode eq 'lean' ? 'No — lean mode' : 'No';
    for my $n (1..4) {
        check("F-08/10 $mode stage $n", 0, qr/Result: PASS/, 'bash',$v,$dir,'--stage',$n);
        check("F-08/10 $mode stage $n digest", 0, qr/through Stage $n\b/, 'bash',$d,$dir,'--stage',$n);
    }
    check("F-09 $mode full before approval",0,qr/Result: PASS/,'bash',$v,$dir);
    edit("$dir/$idx", sub {
        s/\| Not asked \|/| $opt |/g;
        s/^(\| Stage \d [^|]+)\| \| \| \| \|$/$1| Approved | Reviewer | 2026-12-17 | |/gm;
        s/^(\| [1-4] \| [^|]+)\| \| \| \| \|$/$1| Verified | Reviewer | 2026-12-17 | |/gm;
        s/^\| D-01 .*$/| D-01 | Internal only | docs\/01-brd.md §1 | RV | 2026-12-17 |/m;
        s/ \| Pending \|$/ | Verified |/gm;
        s/\.md \| Draft \|/.md | Approved |/g;
        s/phase-01-\*\.md/phase-01-setup.md/g;
        s/setup\.md \| Not started/setup.md | In progress/g;
    });
    edit("$dir/$chk", sub {
        s/^- \[ \]/- [x]/gm;
        s/\| Reviewed by \| \|/| Reviewed by | Reviewer |/;
        s/\| Date \| \|/| Date | 2026-12-17 |/;
    });
    edit("$dir/$pre", sub {
        s/^- \[ \]/- [x]/gm;
        s/^\| Active phase .+$/| Active phase | phase-01-setup.md |/m;
        s/\| Prepared by \| Not yet due/| Prepared by | Agent/;
        s/\| Date \| Not yet due/| Date | 2026-12-17/;
        s/Not yet due \| Not yet due \| Prepared/Agent | 2026-12-17 | Prepared/;
    });
    check("F-09 $mode preparation",0,qr/^Result: PREPARED/m,'bash',$p,$dir,'--prepare','--quiet');
    check("F-01 $mode pending final",1,qr/Confirmed by/,'bash',$p,$dir,'--quiet');
    edit("$dir/$pre", sub {
        s/User confirmation \| Not yet due/User confirmation | Reviewer 2026-12-17/;
        s/Not yet due \| Not yet due \| Not yet due/Reviewer | 2026-12-17 | Confirmed/;
    });
    edit("$dir/$idx", sub {
        s/Not yet due \| Not yet due/Reviewer | 2026-12-17/g;
        s/G1-14\) \| Not yet due/G1-14) | Verified/;
        s/Coding starts \| Not started \| \|/Coding starts | Passed | G1-12 report 123 | 2026-12-17/;
    });
    check("F-01/09 $mode final readiness",0,qr/^Result: READY$/m,'bash',$p,$dir,'--phase',$phase,'--quiet');
}

# Closeout: all phases Done, every task and item checked, evidence filled,
# handoff current, and local web-launch coverage recorded.
my $close = "$tmp/closeout-app";
run_ok('cp','-R',$full,$close);
check('F-23 closeout rejects unfinished phase',1,qr/Phase 1 .*closeout requires every phase Done/,'bash',$p,$close,'--closeout','--quiet');
edit("$close/$phase", sub {
    s/\| Status \| In progress \|/| Status | Done |/;
    s/^- \[ \]/- [x]/gm;
    s/\| Planned \|/| Passed — npm test |/g;
});
edit("$close/$idx", sub {
    s/setup\.md \| In progress \| \| \| \|/setup.md | Done | 2026-12-17 | 2026-12-17 | npm test 4\/4 |/;
    s/^(\| `docs\/checklists\/web-launch\.md` .*)Not yet due/$1Agent-checked/m;
});
check('F-23 closeout ready',0,qr/^Result: CLOSEOUT READY/m,'bash',$p,$close,'--closeout','--quiet');
check('F-23 closeout usage phase',2,qr/do not pass --phase/,'bash',$p,$close,'--closeout','--phase',$phase);
check('F-23 closeout usage prepare',2,qr/cannot be combined/,'bash',$p,$close,'--closeout','--prepare');
my $close_index = read_file("$close/$idx");
my $close_phase = read_file("$close/$phase");
my $close_mem = read_file("$close/$mem");

edit("$close/$mem", sub { s/^(\| SH-\d+ \| )\d{4}-\d{2}-\d{2}/$1 2020-01-01/m });
check('F-23 closeout stale handoff',1,qr/predates the last completed phase/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$mem",$close_mem);

edit("$close/$phase", sub { s/^- \[x\] T-001/- [ ] T-001/m });
check('F-23 closeout unchecked task',1,qr/unchecked task T-001/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$phase",$close_phase);

edit("$close/$phase", sub { s/^- \[x\] AC-01/- [ ] AC-01/m });
check('F-23 closeout unchecked criterion',1,qr/unchecked Acceptance criteria item AC-01/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$phase",$close_phase);

edit("$close/$phase", sub { s/(## Tasks\n\n)/$1- [ ] CT-01 [FR-01] [`README.md`] Close a remaining gap\n/ });
check('F-23 closeout open convergence task',1,qr/open convergence task CT-01/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$phase",$close_phase);

edit("$close/$phase", sub { s/\| Passed — npm test \|/| Planned |/ });
check('F-23 closeout planned evidence',1,qr/incomplete verification evidence/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$phase",$close_phase);

edit("$close/$idx", sub { s/^(\| `docs\/checklists\/web-launch\.md` .*)Agent-checked/$1Not yet due/m });
check('F-23 closeout web launch not due',1,qr/web launch checklist is still 'Not yet due' at closeout/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$idx",$close_index);

edit("$close/$idx", sub { s/setup\.md \| Done/setup.md | In progress/ });
check('F-23 closeout tracker not done',1,qr/Phase 1 in 00-index\.md §4 is 'In progress'/,'bash',$p,$close,'--closeout','--quiet');
write_file("$close/$idx",$close_index);

my $close_extra = "$close/docs/phases/phase-02-extra.md";
write_file($close_extra, $close_phase);
check('F-23 closeout untracked phase file',1,qr/phase file docs\/phases\/phase-02-extra\.md is not listed/,'bash',$p,$close,'--closeout','--quiet');
unlink $close_extra or die $!;
check('F-23 closeout restored',0,qr/^Result: CLOSEOUT READY/m,'bash',$p,$close,'--closeout','--quiet');

# One changed record per failure ensures that each check blocks on its own.
sub reject_change {
    my ($title,$rel,$from,$to,$why) = @_;
    my $file = "$full/$rel";
    my $orig = read_file($file);
    my $bad = $orig;
    $bad =~ s/$from/$to/ or die "fixture not found: $title";
    write_file($file,$bad);
    check($title,1,$why,'bash',$p,$full,'--quiet');
    write_file($file,$orig);
}
reject_change('F-01 user refusal',$idx,qr/\| Approved \| Reviewer/,'| Changes requested | Reviewer',qr/Stage 1 approval is 'Changes requested'/);
reject_change('F-01 document refusal',$idx,qr/Verified \| Reviewer/,'Changes requested | Reviewer',qr/document sign-off/);
reject_change('F-01 impossible date',$idx,qr/Approved \| Reviewer \| 2026-12-17/,'Approved | Reviewer | 2026-02-30',qr/approval is missing/);
reject_change('F-01 user initials',$idx,qr/\| RV \|/,'| |',qr/initials/);
reject_change('F-01 missing confirmation',$idx,qr/G1-14\) \| Verified/,'G1-14) | Not yet due',qr/coverage row/);
reject_change('F-01 user coverage',$idx,qr/Stage 1 approval \| Verified/,'Stage 1 approval | Agent-checked',qr/coverage row/);
reject_change('F-01 gate not passed',$idx,qr/Coding starts \| Passed/,'Coding starts | Failed',qr/Gate 1 is marked Failed/);
reject_change('F-01 missing evidence',$idx,qr/G1-12 report 123/,'G1-12',qr/does not cite/);
reject_change('F-01 PRE missing ID',$pre,qr/^- \[x\] PRE-001.*$/m,'',qr/missing required item PRE-001/);
reject_change('F-01 unchecked PRE',$pre,qr/\[x\] PRE-044/,'[ ] PRE-044',qr/PRE-044 is unchecked/);
reject_change('F-01 PRE refusal',$pre,qr/\| Confirmed \|/,'| Changes requested |',qr/records Changes requested/);
reject_change('F-01 CHK missing ID',$chk,qr/^- \[x\] CHK-040.*$/m,'',qr/missing required item CHK-040/);
reject_change('F-01 missing reviewer',$chk,qr/Reviewed by \| Reviewer/,'Reviewed by | ',qr/Reviewed by is missing/);
reject_change('F-01 handoff',$mem,qr/SH-001/,'none',qr/no session handoff/);
reject_change('F-01 scope',$idx,qr/\| Allowed paths \| filled/,'| Allowed paths | ',qr/Allowed paths.*empty/);
reject_change('F-03 core waiver',$idx,qr/^\| \| \| \| \| \|$/m,'| CHK-042 | Skip | Skip | Reviewer | 2026-12-17 |',qr/cannot waive/);
reject_change('F-19 missing waiver owner and expiry',$idx,qr/^\| \| \| \| \| \|$/m,'| CHK-010 | Wording | Accepted | Reviewer | 2026-12-17 |',qr/owner and expiry/);
reject_change('F-11 integration decision',$idx,qr/security-audit \| No/,'security-audit | Not asked',qr/missing integration decision/);
for my $state (qw(Blocked Done)) {
    reject_change("F-15 status $state",$phase,qr/In progress/,$state,qr/active phase status is $state/);
}
reject_change('F-15 dependencies',$phase,qr/Depends on \| —/,'Depends on | Phase 02',qr/dependency/);
reject_change('F-15 tracker mismatch',$idx,qr/setup.md \| In progress/,'setup.md | Blocked',qr/must match/);
reject_change('F-15 every task',$phase,qr/Create the repository README/,"Create README\n- [ ] T-002 [`foo`] No trace",qr/T-002 has no requirement/);
reject_change('F-15 trace definition',$phase,qr/FR-01/,'FR-99',qr/undefined requirement/);
reject_change('F-15 unsafe path',$phase,qr/`README.md`/,'`../secret`',qr/unsafe or absolute/);
reject_change('F-15 missing AC',$phase,qr/^- .*AC-01.*$/m,'',qr/no AC-xx/);
reject_change('F-15 missing SC',$phase,qr/^- .*SC-01.*$/m,'',qr/no SC-xx/);
reject_change('F-15 evidence',$phase,qr/Scan for secrets/,'',qr/incomplete verification/);
my $second = "$full/docs/phases/phase-02-feature.md";
my $phase_src = read_file("$full/$phase");
write_file($second, $phase_src);
check('F-15 competing active phases',1,qr/multiple phases marked/,'bash',$p,$full,'--phase',$phase);
edit($second,sub { s/In progress/Not started/; $_ .= "\n~~~\n| Status | In progress |\n~~~\n" });
check('F-15 ignore fenced phase status',0,qr/Result: READY/,'bash',$p,$full);
edit("$full/$phase",sub { s/In progress/Not started/ });
edit("$full/$idx",sub { s/setup.md \| In progress/setup.md | Not started/ });
check('F-15 require explicit choice',1,qr/no unique active phase/,'bash',$p,$full);
check('F-15 explicit first phase',0,qr/Result: READY/,'bash',$p,$full,'--phase=phase-01-setup.md');
unlink $second or die $!;
write_file("$full/$phase",$phase_src);
edit("$full/$idx",sub { s/setup.md \| Not started/setup.md | In progress/ });
for my $rel ($idx,$pre) { edit("$full/$rel",sub { s/phase-01-setup/phase-01-set up/g }) }
rename "$full/$phase","$full/docs/phases/phase-01-set up.md" or die $!;
check('F-15 phase with spaces',0,qr/Result: READY/,'bash',$p,$full,'--phase','phase-01-set up.md');
rename "$full/docs/phases/phase-01-set up.md","$full/$phase" or die $!;
for my $rel ($idx,$pre) { edit("$full/$rel",sub { s/phase-01-set up/phase-01-setup/g }) }
check('F-15 absolute phase',2,qr/project-relative/,'bash',$p,$full,'--phase',"$full/$phase");
check('F-15 traversal',2,qr/--phase/,'bash',$p,$full,'--phase','../phase-01-setup.md');
copy($p,"$tmp/preflight.sh") or die $!;
check('F-15 missing validator',2,qr/required validator/,'bash',"$tmp/preflight.sh",$full);

# Scope is cumulative. Later files can be absent, and earlier files stay mandatory.
my $later = "$full/docs/14-drp.md";
my $drp = read_file($later);
edit($later,sub { s/RTO/time/g });
check('F-08 later anchor ignored',0,qr/Result: PASS/,'bash',$v,$full,'--stage=1');
check('F-08 due anchor enforced',1,qr/missing 'RTO' in docs\/14-drp/,'bash',$v,$full,'--stage=3');
write_file($later,$drp);
rename $later, "$tmp/later" or die $!;
check('F-08 missing later document',0,qr/Result: PASS/,'bash',$v,$full,'--stage=2');
check('F-08 missing due document',1,qr/missing required document: docs\/14-drp/,'bash',$v,$full,'--stage=3');
rename "$tmp/later",$later or die $!;
edit($later,sub { $_ .= "\n[ASSUMPTION: stage-three]\n" });
my $stage3 = check('F-21 stage 3 counts',0,qr/Summary: 1 assumption\(s\), 0 open clarification/,'bash',$d,$full,'--stage=3');
like($stage3,qr/Effective scan: 15 file.*\nReadable: 15 of 15/, 'F-21 stage 3 exact scope');
edit($later,sub { s/\n\[ASSUMPTION: stage-three\]\n$// });
rename "$full/$phase","$tmp/no-phase" or die $!;
check('F-08 require a real phase',1,qr/missing required document: docs\/phases/,'bash',$v,$full,'--stage=4');
rename "$tmp/no-phase","$full/$phase" or die $!;
my $extra = "$full/notes with spaces";
mkdir $extra or die $!;
mkdir "$extra/sub" or die $!;
write_file("$extra/sub/é.MD", "TODO [Fill]\n");
write_file("$extra/ignored.md", "TODO\n");
write_file("$full/.blueprintignore", "notes with spaces/ignored.md\n");
for my $tool ($v,$d) {
    check("F-02 protect manifest $tool",1,qr/required document hidden .*docs\/01-brd.md/,'bash',$tool,$full,'--exclude=*');
    check("F-02 protect phase $tool",1,qr/required document hidden .*phase-01-setup/,'bash',$tool,$full,'--stage=4','--exclude','docs/phases/*');
    check("F-07 directory include $tool",$tool eq $v ? 1 : 0,qr/sub\/é.MD:1: TODO/,'bash',$tool,$full,'--include','notes with spaces','--stage=3');
    check("F-07 mixed filters $tool",0,qr/ignored.md/,'bash',$tool,$full,'--include=notes with spaces','--exclude=*/sub/*');
    check("F-20 reject absolute includes",2,qr/project-relative/,'bash',$tool,$full,'--include',"$full/$idx");
    for my $flag (qw(--stage --include --exclude)) {
        check("F-20 empty $flag",2,qr/needs a value/,'bash',$tool,$full,$flag,'');
        check("F-20 empty $flag=",2,qr/needs a value/,'bash',$tool,$full,"$flag=");
    }
}
write_file("$full/.blueprintignore","docs/01-brd.md\n");
check('F-02 ignored mandatory file blocks final',1,qr/required document hidden/,'bash',$p,$full);
unlink "$full/.blueprintignore";
for my $doc (qw(01-brd 05-hld 13-operations-runbook)) {
    reject_change("F-03 invalid Full omission $doc",$idx,qr/\Q$doc\E\.md \| Approved/,"$doc.md | N/A",qr/not allowed for mode/);
}
reject_change('F-03 duplicate tracker',$idx,qr/^\| 1 \| Business Requirement/m,"| 1 | BRD | 01-brd.md | Approved | | |\n| 1 | Business Requirement",qr/duplicate document tracker/);
check('F-10 mode drift',1,qr/Mode migration/,'bash',$sc,$lean,'--mode=full');
my $fixture = "$full/docs/test.MD";
for my $marker ('[Fill method]', '[Fill roles and permissions]', '[Fill roles]', '[Fill; for form success]', '[NEEDS CLARIFICATION]', "[Fill: multi\nline]", "[NEEDS CLARIFICATION: multi\nline]") {
    write_file($fixture,$marker);
    for my $tool ($v,$d) {
        check("F-04/17 malformed $marker",1,qr/malformed marker in docs\/test.MD:1/,'bash',$tool,$full);
    }
}
write_file($fixture,"``TODO ` [Fill]`` `[x](lost.md)`\n~~~~\n~~~\nTODO\n~~~~\n");
check('F-17 code spans and fences',0,qr/Result: PASS/,'bash',$v,$full);
check('F-17 code examples excluded',0,qr/Summary: 0 assumption.*0 unresolved/,'bash',$d,$full);
write_file($fixture,"```sh\n~~~\n");
check('F-17 fence type',1,qr/unbalanced code fences/,'bash',$v,$full);
write_file($fixture,"[link](<lost file.md>)\n[ref]: missing.MD#section\n");
my $links = check('F-17 spaces in links',1,qr/broken Markdown link.*lost file.md/,'bash',$v,$full);
like($links,qr/broken Markdown link.*missing.MD/,'F-17 reference destinations');
chmod 0000, $fixture or die $!;
for my $tool ($v,$d) {
    check("F-16 read error $tool",1,qr/read failures: 1/,'bash',$tool,$full);
}
unlink $fixture or die $!;
write_file("$fixture\nbook.md","TODO");
for my $tool ($v,$d) {
    check("F-16 control characters $tool",1,qr/unsupported control character/,'bash',$tool,$full);
}
unlink "$fixture\nbook.md" or die $!;

my $outside = "$tmp/outside";
mkdir $outside or die $!;
write_file("$outside/note.md","[ASSUMPTION: private-content]\n");
symlink $outside, "$full/docs/linked" or die $!;
my $walk = check('F-05 walker containment',0,qr/Summary: 0 assumption/,'bash',$d,$full);
unlike($walk,qr/private-content|linked\/note/,'F-05 outside content absent');
check('F-05 outside include',2,qr/outside the project/,'bash',$v,$full,'--include','docs/linked');
my $bad = "$tmp/unsafe";
mkdir $bad or die $!;
symlink $outside,"$bad/docs" or die $!;
check('F-05 scaffold directory symlink',2,qr/symlink/,'bash',$sc,$bad);
unlink "$bad/docs";
symlink "$outside/new","$bad/README.md" or die $!;
check('F-05 dangling output symlink',2,qr/symlink/,'env','FORCE=1','bash',$sc,$bad);
ok(!-e "$outside/new" && !-e "$outside/00-index.md",'F-05 outside directory unchanged');
rename "$full/$idx","$tmp/index" or die $!;
symlink "$outside/note.md","$full/$idx" or die $!;
my $res = check('F-05 required symlink',1,qr/missing required document: docs\/00-index.md/,'bash',$d,$full);
unlike($res,qr/private-content/,'F-05 index content not read');
unlink "$full/$idx";
rename "$tmp/index","$full/$idx" or die $!;

run_ok('git','-C',$custom,'init','-q',"--separate-git-dir=$tmp/metadata");
mkdir "$custom/é" or die $!;
write_file("$custom/é/.env",'dummy');
run_ok('git','-C',$custom,'add','-f','é/.env');
check('F-06 gitfile and Unicode path',1,qr/tracked .env-style file in git: é\/.env/,'bash',$v,$custom);
run_ok('git','-C',$custom,'rm','-q','--cached','é/.env');
write_file("$custom/demo.key",'dummy');
run_ok('git','-C',$custom,'add','-f','demo.key');
check('F-06 warnings reach preflight',0,qr/WARN:.*tracked key-like file.*demo.key/,'bash',$p,$custom);
my $rules = read_file("$custom/.gitignore");
write_file("$custom/.gitignore","$rules\n!.env\n");
check('F-06 final negation',1,qr/do not ignore .env/,'bash',$v,$custom);
write_file("$custom/.gitignore","$rules\n.env.example\n");
check('F-06 ignore example',1,qr/.env.example is ignored/,'bash',$v,$custom);
write_file("$custom/.gitignore",$rules);
write_file("$tmp/metadata/index",'corrupt dummy index');
check('F-06 failed index read',1,qr/git ls-files failed/,'bash',$v,$custom);


# Documentation and CI are part of the skill's input. Check both the rendered
# records and the source templates before smoke.sh replaces any placeholders.
my $skill = read_file("$root/SKILL.md");
like($skill,qr/\A---\nname: project-blueprint\ndescription: [^\n]{1,1024}\n---\n/,'F-12 portable frontmatter');
like($skill,qr/Preserve canonical English headings, table headers, field labels/,'F-13 preserve structural labels');
like($skill,qr{/project-blueprint},'F-22 SKILL.md documents the slash command');
like($skill,qr/Q0\.2.*Output language/s,'F-22 SKILL.md documents the output-language question');
my $command = read_file("$root/commands/project-blueprint.md");
like($command,qr/\A---\ndescription: [^\n]+\n---\n\n# Project Blueprint\n/,'F-22 slash command has portable frontmatter and heading');
like($command,qr/\$ARGUMENTS/,'F-22 slash command forwards arguments');
unlike($command,qr/^template:/m,'F-22 slash command never runs shell templates');
for my $doc (qw(README.md README.id.md)) {
    my $text = read_file("$root/$doc");
    like($text,qr{commands/project-blueprint\.md}, "F-22 $doc documents the command file");
    like($text,qr{Q0\.2|Output language}, "F-22 $doc documents output language");
}
like(read_file("$root/site/index.html"),qr{/project-blueprint},'F-22 English landing documents the slash command');
like(read_file("$root/site/id/index.html"),qr{/project-blueprint},'F-22 Indonesian landing documents the slash command');
like(read_file("$root/site/llms.txt"),qr{/project-blueprint},'F-22 llms.txt documents the slash command');
like(read_file("$root/references/document-templates/00-index.md"),qr/^\| Output language \| \[Fill: Bahasa Indonesia \/ English\] \|$/m,'F-22 template records Output language');
my $index_src = read_file("$root/references/document-templates/00-index.md");
unlike($index_src,qr/^\| CR-01 .*\[Fill/m,'F-09 no speculative change request');
like($index_src,qr/Start §2.4, §2.6, §3, §6 and project memory in Stage 1/,'F-09 early records initialized');
for my $rel (qw(checklists/pre-execution.md checklists/web-launch.md)) {
    my $source = read_file("$root/references/$rel");
    unlike($source,qr/\[Fill\b/,'F-09 future evidence is not requested at Stage 4');
    like($source,qr/Not yet due/,'F-09 defer future evidence');
}
my @templates = map { "$root/references/$_" } qw(document-templates checklists vibe-coding scaffold);
for my $dir (@templates) {
    opendir my $dh,$dir or die $!;
    my @bad;
    for my $name (grep { /\.md$/ } readdir $dh) {
        my $raw = read_file("$dir/$name");
        push @bad,$name if @{ parse_markdown_text($raw)->{malformed} }
            || $raw =~ /\[Fill\b(?!\]|:[^\]\n]+\])/;
    }
    is_deeply(\@bad,[], "F-04 valid template markers in $dir");
}
for my $rel (qw(README.md AGENTS.md docs/agents/00-project-rules.md docs/agents/15-workflow.md)) {
    my $text = read_file("$full/$rel");
    like($text, qr/`10-tdd.md` before technical coding/, "F-14 re-confirm TDD in $rel");
    like($text, qr/Before Stage 4 sign-off, before coding, and before Gate 2/, "F-14 full checks in $rel");
    unlike($text, qr/bash scripts\/|<project-dir>/,"F-12 no project-relative scripts in $rel");
}
my $agent = read_file("$full/AGENTS.md");
my ($cmd) = $agent =~ /`(bash "\$SKILL_DIR\/scripts\/preflight.sh" "\$PROJECT_DIR" --phase "\$PHASE")`/;
ok($cmd, 'F-12 command exported to generated AGENTS.md');
if ($cmd) {
    local $ENV{SKILL_DIR} = $root;
    local $ENV{PROJECT_DIR} = $full;
    local $ENV{PHASE} = 'phase-01-setup.md';
    check('F-12 from generated project',0,qr/Result: READY/,'bash','-c','cd "$PROJECT_DIR" && '.$cmd);
}
my $srs = "$full/docs/03-srs.md";
edit($srs,sub { s/filled/Pengguna dapat masuk/g });
check('F-13 localized values with stable keys',0,qr/Result: READY/,'bash',$p,$full);
reject_change('F-13 changed status labels',$idx,qr/Approved \| Reviewer/,'Disetujui | Reviewer',qr/must be Approved/);
my $original_index = read_file("$full/$idx");
my $sad = "$full/docs/04-sad.md";
rename $sad, "$tmp/missing-sad" or die $!;
edit("$full/$idx", sub { $_ .= "\n| 04-sad.md | N/A |\n" });
check('F-03 rows outside tracker ignored',1,qr/missing required document: docs\/04-sad.md/,'bash',$v,$full);
rename "$tmp/missing-sad",$sad or die $!;
write_file("$full/$idx",$original_index);
edit("$full/$idx", sub { s/\| Output language \| English \|/| Output language | French |/ });
check('F-22 invalid output language',1,qr/Output language row.*invalid/,'bash',$v,$full);
edit("$full/$idx", sub { s/\| Output language \| French \|/| Output language | Bahasa Indonesia |/ });
check('F-22 Indonesian output language',0,qr/output language: Bahasa Indonesia/,'bash',$v,$full);
write_file("$full/$idx",$original_index);
edit("$custom/$idx", sub { s/04-sad.md \| Approved/04-sad.md | N\/A/ });
check('F-03 Custom must retain core evidence',1,qr/not allowed for mode 'custom': docs\/04-sad/,'bash',$d,$custom);
my $base = read_file("$root/references/security-baseline.md");
unlike($base,qr/preferably different accounts/,'F-19 account separation is mandatory');
for my $rel (qw(security-gates.md converge.md)) {
    like(read_file("$root/references/$rel"),qr/cannot be waived.*owner and expiry/,"F-19 waiver boundaries in $rel");
}
my $integrations = read_file("$root/references/integrations.md");
like($integrations,qr/VR-09 blocks deployment while enabled/,'F-19 audit failure policy');
unlike($integrations,qr/rm -rf .*security-audit|Yes, install & use \(Recommended\)/,'F-11 no default install or deletion');
my $bank = read_file("$root/references/discovery.md");
like($bank,qr/Q0\.2 — Output language.*`Bahasa Indonesia` — Write documents/s,'F-22 Q0.2 offers the two output languages');
like($bank,qr/It has no `\(Recommended\)` option.*never answer it/,'F-22 Q0.2 has no default');
like($bank,qr/Exclude Round 4 from all defaults.*separate explicit yes per skill/, 'F-11 explicit consent per integration');
like($bank,qr/Skip Round 4 and record both optional skills as `No — lean mode`/,'F-11 Lean opt-out');
like(read_file("$root/references/clarify.md"),qr/at most 3 per message.*remaining 2/,'F-18 clarify batch limit');
my $badbank = "$tmp/mutation.md";
for my $case (
    ['duplicate header',qr/header: `Timeline`/,'header: `Mode`',1,qr/duplicate header/],
    ['late recommendation',qr/`Health data`/,'`Health data (Recommended)`',1,qr/recommendation must be first/],
    ['sensitive recommendation',qr/`Health data`/,'`Health data (Recommended)`',1,qr/no recommendation allowed for Q2.2/],
    ['language recommendation',qr/`Bahasa Indonesia` — Write documents/,'`Bahasa Indonesia (Recommended)` — Write documents',1,qr/no recommendation allowed for Q0.2/],
    ['language options',qr/`English` — Write documents/,'`French` — Write documents',1,qr/output language must offer exactly/],
    ['install default',qr/`Yes, install & use`/,'`Yes, install & use (Recommended)`',1,qr/no recommendation allowed for Q4.1/],
    ['empty bank',qr/.*/s,'',1,qr/missing round/],
    ['Unicode header',qr/header: `Timeline`/,'header: `Été123456789`',0,qr/portable contract/],
    ['target',qr/exact deployment target/,'plan',1,qr/missing explicit deployment target/],
    ['label gloss',qr/Blue-green \/ canary \(gradual rollout\)/,'Blue-green / canary',1,qr/add a gloss/],
) {
    my ($title,$pattern,$replacement,$want,$reason) = @$case;
    my $changed = $bank;
    $changed =~ s/$pattern/$replacement/ or die "stale question fixture: $title";
    write_file($badbank,$changed);
    check("F-18 $title",$want,$reason,$^X,"$root/tests/check-question-bank.pl",$badbank);
}
for my $source (qw(01-brd 02-prd 03-srs 04-sad 07-ddd 11-test-plan 12-deployment-plan 14-drp)) {
    my $text = read_file("$root/references/document-templates/$source.md");
    like($text,qr/## \d+\. Approval\s+[^\n]+§2\.3 after user review/, "F-09 single approval record for $source");
    unlike($text,qr/## \d+\. Approval\n(?:(?!\n##).)*\[Fill/s,"F-09 no early approval for $source");
}
like(read_file("$root/references/document-templates/14-drp.md"), qr/Restore drill \| Not yet due/, 'F-09 defer actual results');
my $pre_count = () = read_file("$root/references/checklists/pre-execution.md") =~ /^- \[ \] PRE-\d+/gm;
is($pre_count,28,'F-20 actual PRE count');
for my $rel (qw(README.md README.id.md CONTRIBUTING.md)) {
    my $text = read_file("$root/$rel");
    like($text,qr/bash -n "\$file" \|\| exit 1/,"F-20 independent shell checks $rel");
    like($text,qr/pre-execution.md`\): $pre_count /,"F-20 PRE count $rel") if $rel =~ /^README/;
}
my $site = "$tmp/site-mutations";
run_ok('cp','-R',"$root/site",$site);
for my $rel (qw(index.html id/index.html sitemap.xml)) {
    my $source = read_file("$site/$rel");
    my $alt = $source;
    $alt =~ s{(hreflang="id" href="[^"]+/)id/"}{$1"} or die "missing id in $rel";
    write_file("$site/$rel",$alt);
    check("F-21 exact alternates $rel",1,qr/incorrect hreflang=id/,$^X,"$root/tests/check-site.pl",$site);
    if ($rel =~ /html$/) {
        for my $element ('<summary>', '</summary>') {
            my $wrong = $source;
            $wrong =~ s/\Q$element\E/$element changed/ or die "missing FAQ";
            write_file("$site/$rel",$wrong);
            check("F-21 compare $element content $rel",1,qr/FAQ content mismatch/,$^X,"$root/tests/check-site.pl",$site);
        }
    }
    write_file("$site/$rel",$source);
}
like(read_file("$root/.github/workflows/pages.yml"),qr/uses: \.\/\.github\/workflows\/ci.yml\s+build:\s+needs: checks/,'F-21 Pages requires CI');
done_testing();
