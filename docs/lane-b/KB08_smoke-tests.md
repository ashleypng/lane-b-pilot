# Lane B Knowledge Bank: Smoke tests
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: The quick tests that replace assumptions about a site with facts, how to run them, and what to do with each result.
**Status**: Current; the script was run in the build session, not on any cluster
**Key Sources**: Claude Code setup [R0007]; sandboxing [R0005]; user statements [R0017]
**Review by**: 2026-12-18

## What a smoke test is, and is not
<!-- id: KB08.01 -->

A smoke test is a quick check that something basically works. It replaces "I think so" with a recorded answer.

It shows that something **works**. It does not show that it is **permitted**. Ask the cluster's operators about Claude Code on the login node before you rely on it, whatever the test says.

## The script
<!-- id: KB08.02 -->

`03_course/code/bash/03_smoke_test.sh`. Run it yourself on the login node. It only looks: it installs nothing, changes no settings and prints no environment variables. It writes nothing unless you pass `--write-test`, and then only one empty file per area, removed at once.

| Id | Checks | If it fails or is missing |
|---|---|---|
| S1 | Host, operating system, home filesystem, memory | Compare with Claude Code's requirements [R0007]; note if home is on network storage (KB02.02) |
| S2 | Slurm present; partition names | You are not on a login node, or Slurm needs a module |
| S3 | git, Python, R, curl, a terminal multiplexer, ssh, rsync, a conda-style tool | Load modules, or ask the operators |
| S4 | Claude Code installed; `bwrap` and `socat` for the sandbox | Without both, the sandbox cannot start on Linux [R0005]; ask the operators |
| S5 | Internet from the login node to the code and archive hosts, and to Claude's service | Fetching must happen elsewhere; Claude Code itself needs internet [R0007] |
| S6 | Internet from a compute node (`--compute`; a 2-minute, 1-core step) | Expected by you [R0017]; confirms fetch-before-analyse |
| S7 | Each storage area: exists, readable, writable, free space, against the role you expect | Fix the site file; a writable "retrieve only" area shows as WARN |
| S8 | SSH connection sharing configured (on the machine you SSH from) | Set it so one sign-in serves a session |

Example:

```bash
bash 03_smoke_test.sh --compute --write-test \
  --area scratch=/vast/scratch/users/$USER:rw \
  --area projects=/path/to/projects/yourlab:rw \
  --area retrieve=/path/to/retrieve-only:retrieve
```

The scratch path is the one given in WEHI workshop material [R0009]. The other two paths are placeholders for you to replace.

## Tests you do by hand
<!-- id: KB08.03 -->

| Id | Test | Pass |
|---|---|---|
| S9 | `claude --version`, then `claude doctor` on the login node | A version number; diagnostics with no errors [R0007] |
| S10 | Start a persistent terminal session, run `claude`, ask it to list the current folder, disconnect, reconnect | The session is still there |
| S11 | In that session run `/sandbox` | The sandbox turns on [R0005] |
| S12 | `claude --plugin-dir` with the skills plugin | Your skill is listed [R0003] |
| S13 | After phase B3: start an allocation kernel, load a table, use it in a second run | No reload |
| S14 | After phase B2: run `deid_check` on a synthetic file with a "DOB" column | WARN, and Claude stops |

## Recording the results
<!-- id: KB08.04 -->

Paste the script's table into `.sci-bench/site-profile-<site>.md` in the project repository, with the date. Turn each answer into a line of `.sci-bench/sites.toml` (KB09.03). Update card LB-011. Repeat at each new site (KB02.06).

## Results so far
<!-- id: KB08.05 -->

The script was run once, in the build session's own Linux machine, to check that it works. That machine is not a cluster: Slurm was absent as expected, and the storage checks ran against temporary folders. No test has been run on the WEHI cluster.

### Sources for this file

- [R0003] https://claude.com/docs/plugins/build.md (stored copy)
- [R0005] https://code.claude.com/docs/en/sandboxing.md (read in part)
- [R0007] https://code.claude.com/docs/en/setup.md
- [R0009] https://wehi-education.github.io/Workshop-intermediate-slurm (search excerpts)
- [R0017] User statements, 11 December 2026
