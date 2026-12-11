# Lane B Knowledge Bank: Build runbook (model, effort and starting prompt for each stage)
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: For each build stage in KB09.06: which Claude model and effort level to use, how to set them, and a starting prompt to paste. The model and effort choices are the author's judgement and have not been tried on this build.
**Status**: Proposed; setting names verified from a page read in part
**Key Sources**: Claude Code model configuration [R0031]; vendor article on model and effort [R0032]
**Review by**: 2027-01-15

## How to choose
<!-- id: KB10.01 -->

Two settings look as if they "make the answer better". They do different things [R0032].

| Setting | What it changes | Reach for it when |
|---|---|---|
| Model | The overall ability of the assistant | Claude has the right context and still gets it wrong |
| Effort | How much work Claude does per turn: thinking, files read, checks run | Claude skipped a file, did not run the tests, or stopped partway |

Vendor guidance in brief:

- Use each model's default effort for most tasks [R0032].
- Use smaller models for routine work and larger ones for complex or ambiguous work [R0032].
- Fable is described as the most capable and most expensive model, to be saved for tasks that need it [R0032].
- Extra high is designed for long-running coding and agentic tasks; max is for the most difficult, correctness-critical work [R0033].
- Before changing either setting, check your prompt, tools and project instruction file [R0032].

Higher effort uses more of your plan's usage [R0032].

## How to set them
<!-- id: KB10.02 -->

| What | How | Source |
|---|---|---|
| Model for one session | `claude --model sonnet` at launch, or `/model sonnet` inside a session | [R0031] |
| Model names | `fable`, `opus`, `sonnet`, `haiku`. Today these map to Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5 | [R0031] |
| Default model | The `default` alias is currently Opus 5.5 (card LB-012). Switch down on purpose for routine stages. | [R0031] |
| Effort levels | `low`, `medium`, `high`, `xhigh`, `max` on the current models | [R0031] |
| Default effort | `medium` for Fable 5.2, Opus 5.5, Sonnet 5.5 and Haiku 5.5 (card LB-012) | [R0031] |
| Effort for one session | `claude --effort high` at launch, or `/effort high` inside a session | [R0031] |
| Max effort | Only by `/effort`, `--effort` or an environment variable; it lasts for the current session (card LB-013) | [R0031] |
| Plan with one model, build with another | The `opusplan` alias uses Opus in plan mode, then Sonnet | [R0031] |
| An agent's own model and effort | `model` and `effort` fields at the top of the agent's file (card LB-014) | [R0031] |
| A skill's own effort | An `effort` field at the top of the skill's file | [R0031] |

> **⚠ Verify**: Model line-ups and defaults change. Run `/model` to see what your plan offers before each stage. If Fable is not offered, use Opus one effort level higher.

## Stage by stage
<!-- id: KB10.03 -->

Stages are those of KB09.06, with B2, B7 and B8 split so that design, building and review happen in separate sessions.

| Stage | Work | Model | Effort | Launch | Done when |
|---|---|---|---|---|---|
| B0 | Turn your smoke test table into the site profile, site file and settings | Sonnet 5.5 | Medium (default) | `claude --model sonnet` | Site profile committed |
| B1 | Scaffold both plugins; validate; load in both places | Haiku 5.5 | Low | `claude --model haiku --effort low` | One owned skill listed in both places |
| B2a | Design only, in plan mode: tool interfaces, ledger and manifest formats, roles, soft-stop flow | Fable 5.2 | High | `claude --model fable --effort high`, then plan mode | You approved a written design |
| B2b | Build the safeguards: check, soft stop, acknowledgements, roles, secret search | Opus 5.5 | Extra high | `claude --model opus --effort xhigh` | Tests 9, 10, 11 pass |
| B2c | Review B2b in a fresh session that did not write it | Fable 5.2 | Max | `claude --model fable --effort max` | Every finding fixed, or accepted by you in writing |
| B2d | Engine on the device: Python kernel, `run_cell`, `inspect_file`, ledger | Opus 5.5 | High | `claude --model opus --effort high` | Tests 1 and 2 (device) pass |
| B3 | Engine on the cluster: R kernel, allocation kernels, Slurm tools | Opus 5.5 | Extra high | `claude --model opus --effort xhigh` | Tests 2 (allocation) and 7 pass |
| B4 | Public data: `fetch_data`, manifest, checksums, retrieve-only copy-out | Sonnet 5.5 | High | `claude --model sonnet --effort high` | Test 6 passes for one accession per archive |
| B5 | Notebook and analysis export, report command, reviewer agent | Sonnet 5.5 | High | `claude --model sonnet --effort high` | Tests 3, 4, 5 pass |
| B6 | Write six skills; add and try owned skills | Opus 5.5 | High | `claude --model opus --effort high` | One literature review and one figure made |
| B7a | "Reach over": fixed SSH and copy commands | Opus 5.5 | Extra high | `claude --model opus --effort xhigh` | Test 8 passes |
| B7b | Review B7a in a fresh session | Fable 5.2 | Max | `claude --model fable --effort max` | No path runs an arbitrary remote command |
| B8a | HTML report, marketplace repository, documentation | Sonnet 5.5 | Medium (default) | `claude --model sonnet` | A colleague installs it |
| B8b | Full acceptance run; final read of the whole codebase | Fable 5.2 | Extra high | `claude --model fable --effort xhigh` | Eleven tests pass |
| Later | Add a site: smoke tests, site block, install | Sonnet 5.5 | Medium (default) | `claude --model sonnet` | Tests 2, 6, 7, 11 pass there |

Test numbers refer to KB09.04. Suggested dates are in KB09.06.

Why these choices:

- **Safeguards and SSH get the strongest review.** They are the parts where a mistake exposes data or runs commands on a cluster. They are also outside the sandbox (KB03.05).
- **Cluster work gets extra high.** It is long, multi-step and meets a real scheduler.
- **Routine stages step down from the default model.** The default is Opus (card LB-012); scaffolding and formatting do not need it.

## Models for the agents inside the plugin
<!-- id: KB10.04 -->

These run every day after the build, so they matter more for cost than the build does. Set them in each agent's file [R0031].

| Agent or session | Model | Effort | Why |
|---|---|---|---|
| `reviewer` | Opus 5.5 | High | Must catch a number that does not match the ledger |
| `reader` | Haiku 5.5 | Low | Many small reads at once |
| Everyday analysis | Sonnet 5.5 | Medium (default) | Move to Opus when the analysis is hard to reason about |

Example top of `agents/reviewer.md`:

```yaml
---
name: reviewer
description: Read-only check of a draft's numbers and figure claims against the ledger.
tools: Read, Grep, Glob
model: opus
effort: high
---
```

> **⚠ Verify**: The `model` and `effort` fields are confirmed [R0031]. The `tools` line follows common practice for agent files and was not checked against a page in this build.

## Rules for the build
<!-- id: KB10.05 -->

1. **Design and build in separate sessions.** B2a ends with a written design in the repository. Later stages implement it and do not redesign.
2. **The writer never reviews its own safeguards.** B2c and B7b use a different model in a fresh session. You read the findings yourself.
3. **Synthetic data only until B2c is signed off.** No project data is read before then.
4. **Every stage ends by running its tests**, and the test output goes in the repository.
5. **If a stage goes wrong, fix the prompt and context first**, then raise effort, then change model [R0032].

## Starting prompts
<!-- id: KB10.06 -->

> **Local edit, 11 December 2026**: paths in this section were set for this Mac. The sealed bundle (v1.1.0) still has the generic wording.

On this Mac the two repositories live here. The path contains spaces, so keep the quotation marks.

| Repository | Folder | Go there with |
|---|---|---|
| Plugins | `/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/sci-bench-plugins` | `cd "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/sci-bench-plugins"` |
| Project | `/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/project-template` | `cd "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/project-template"` |

In each one the knowledge bank is at `docs/lane-b/`, so the paths inside the prompts are relative and work as written once you are in the right folder. To start a stage: `cd` to the folder named, run the launch command from KB10.03, then paste the prompt.

On the cluster, the repositories are copies under `~/lane-b/` (see "Putting the repositories on the login node" at the end of this section). The prompts work there unchanged, because they use relative paths.

**B0** (project repository: `cd "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/project-template"`, or your clone on the login node)

```
Read docs/lane-b/KB08 and KB09.03. I will paste the output of the smoke test.
From it, write .sci-bench/site-profile-wehi.md (the table, dated) and
.sci-bench/sites.toml. Use only values the table supports; write FILL-IN for
anything it does not show, and list those at the end as questions for me.
Then draft .claude/settings.json per KB06.04. Do not turn anything on yet;
show me the file.
```

**B1** (plugins repository: `cd "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/sci-bench-plugins"`)

```
Read docs/lane-b/KB09.01. Create the two plugin folders exactly as laid out,
with a manifest for each and empty placeholder files. Copy in one skill I
name. Run `claude plugin validate` on both and fix what it reports. Do not
write any tool server code.
```

**B2a** (plugins repository, plan mode: `cd "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/sci-bench-plugins"`)

```
Read docs/lane-b/KB02 to KB07 and KB09. Produce a design document,
docs/design.md, and nothing else. It must give: the name, inputs, outputs and
errors of every tool; the exact fields of a ledger line and a manifest line;
the storage roles and the rule each tool applies to each role; and the
soft-stop flow step by step, including how an acknowledgement is created,
tied to a file hash, and checked. List every place where a tool acts outside
the sandbox and the limit it applies there. List open questions for me.
Write no code.
```

**B2b** (plugins repository)

```
Implement server/safeguards.py, server/areas.py and the secret search in
server/ledger.py to docs/design.md. Start from the reference check in
docs/lane-b (03_deid_check.py). Write tests first, using synthetic files
only: tests 9, 10 and 11 in KB09.04, plus a test that the acknowledgement
command refuses without a terminal and a test that an acknowledgement lapses
when the file changes. Run the tests and show me the output. Do not add any
option that disables a check.
```

**B2c** (plugins repository, fresh session)

```
You did not write this code. Review server/safeguards.py, server/areas.py,
the secret search and hooks/hooks.json against docs/design.md and
docs/lane-b/KB07. Try to find: any way a data file is read before the check
runs; any way Claude could create or reuse an acknowledgement; any path that
reaches a closed area; any place a cell value or secret could be printed or
logged. For each finding give the file, the line, a concrete example and a
fix. Say plainly what you could not check. Change nothing.
```

**B2d** (plugins repository)

```
Implement server/kernel_server.py and the rest of server/ledger.py to
docs/design.md: a Python kernel that keeps state, run_cell, inspect_file,
list_kernels, interrupt, restart. Every run_cell writes a ledger line.
inspect_file calls the safeguards first. Write and run tests 1 and 2
(device) from KB09.04, using the known-answer script. Synthetic data only.
```

**B3** (plugins repository, cloned on the login node; reads the site file from your project clone)

```
Read the site file and site profile from my project clone (I will give
you its path): .sci-bench/sites.toml and .sci-bench/site-profile-wehi.md.
Implement
server/slurm.py to docs/design.md: submit_job, job_status, cancel_job, and
kernels started inside an allocation. Add the R kernel. Nothing heavy runs
on the login node: test with jobs of one core and two minutes. Run tests 2
(allocation) and 7 from KB09.04 and record the job ids.
```

**B4** (plugins repository)

```
Implement server/fetch.py to docs/design.md and KB06.02: fetch_data for
GitHub releases, Zenodo, GEO, SRA and ENA, the manifest, checksum checks,
and copy-out from a retrieve area. It may connect only to the hosts in its
own list. Run test 6 with one small public accession from each archive, on
the login node. Show me the manifest lines.
```

**B5** (plugins repository)

```
Implement server/export.py to docs/design.md and KB05.05: export_notebook,
export_analysis, export_report, and commands/report.md. Write
agents/reviewer.md as read-only with model opus and effort high. Exports
include no input data unless I name a file, and run the safeguards on every
table they include. Run tests 3, 4 and 5 from KB09.04.
```

**B6** (plugins repository)

```
Write the six skills in KB04.03, each as its own SKILL.md, in plain words
and in your own text. Each says when it applies, the rules, and what to do
when a rule cannot be met. Then add the owned skills I name and tell me
which of them assume tools that do not exist in Claude Code.
```

**B7a** (plugins repository)

```
Implement server/remote.py to docs/design.md and KB02.04. It may connect
only to host nicknames in sites.toml and may run only the fixed commands
listed in the design. It takes no free-form command string. Every call
writes a ledger line. Run test 8 from KB09.04.
```

**B7b** (plugins repository, fresh session)

```
You did not write this code. Review server/remote.py against KB02.04. Try to
find any input that makes it connect to an unlisted host, run a command that
is not on the fixed list, or pass text through to a remote shell. For each
finding give a concrete example and a fix. Change nothing.
```

**B8a** (plugins repository)

```
Finish export_report as one self-contained HTML page. Set up the plugins
repository as a marketplace per KB09.01. Write a README for a colleague:
install, first run, what a soft stop is. Keep it under two pages.
```

**B8b** (plugins repository, fresh session)

```
Run all eleven tests in KB09.04 and show the output of each. Then read the
whole codebase once against docs/design.md and docs/lane-b/KB03.05 and
KB07. List anything that does not match, anything untested, and anything
you could not verify. Change nothing.
```

### Putting the repositories on the login node
<!-- id: KB10.06a -->

**Do you need to?** Yes, but not at the start.

| Stage | Needs a copy on the login node? |
|---|---|
| B0, running the smoke test | Only the one script, `docs/lane-b/03_smoke_test.sh`. The project copy is the tidy way to get it there. |
| B1, B2a to B2d | No. These run on your Mac with synthetic data. |
| B3, B4, B7a, B7b | Yes, the plugins repository. Their tests must run on the cluster. |
| Daily use after B8 | Yes, the project repository, one clone per project. |

**Choose where first.** Put each copy in a backed-up area, such as your home folder or a projects area. Do not use scratch: it is not backed up and files are deleted after 30 days without access. Your site file (B0) records which area is which.

**Route 1: copy from the Mac (works today, no GitHub and no sign-in needed on the cluster).** Run this in Terminal on your Mac, not inside Claude Code, and not by Claude. Plain `ssh` does not work from a Claude Code sandbox, and the login is yours to type. Replace the two bracketed parts.

```
ssh <your-wehi-username>@<login-host> "mkdir -p ~/lane-b"
rsync -av "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/project-template/" <your-wehi-username>@<login-host>:lane-b/project-template/
rsync -av "/Users/ang/Desktop/Claude Cowork/Knowledge Banks/lane-b-starter/sci-bench-plugins/" <your-wehi-username>@<login-host>:lane-b/sci-bench-plugins/
```

The trailing slashes matter. `.git` comes across too, so `git status` works on the cluster. To update later, run the same `rsync` line again. Treat the Mac as the master copy and do not edit the same file in both places.

**Route 2: clone from GitHub.** Use this only after the smoke test shows the login node can reach github.com (test S5) and the two private repositories exist.

```
mkdir -p ~/lane-b && cd ~/lane-b
git clone https://github.com/<your-github-name>/<project-repo>.git
git clone https://github.com/<your-github-name>/<plugins-repo>.git
```

Private repositories ask you to sign in. Use your own account only: `gh auth login` if `gh` is installed (`command -v gh`), or a read-only deploy key for each repository. Never paste a token or password into a file, a prompt or a chat. Update later with `git pull`.

**Check it worked.**

```
cd ~/lane-b/project-template && ls docs/lane-b && git log --oneline | head -3
```

No data goes into either repository. The `.gitignore` files already exclude data, environments and ledgers; do not weaken them.

### Sources for this file

- [R0031] https://code.claude.com/docs/en/model-config.md (read in part)
- [R0032] https://claude.com/blog/claude-model-and-effort-level-in-claude-code (stored copy dated 6 October 2026)
- [R0033] https://support.claude.com/en/articles/10574485-using-extended-thinking (search excerpt)
