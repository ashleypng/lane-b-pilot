# Lane B Knowledge Bank: Build shape, phases, tests and risks
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: The folder layout of the two plugins and of a project, the site file, the order of work, the acceptance tests, risks and open decisions. Effort figures are estimates.
**Status**: Proposed; nothing built
**Key Sources**: Plugin structure [R0003]; platform support [R0002]; plugin loading [R0004]
**Review by**: 2027-01-15

## Two plugins
<!-- id: KB09.01 -->

A tool server started on your machine is ignored in chat, and a plugin with a top-level `bin/` folder cannot be installed in chat at all [R0002]. So skills are packaged apart from the engine.

```
sci-bench-skills/                 loads in chat, Cowork and Claude Code
  .claude-plugin/plugin.json
  skills/analysis-rules/  where-to-run/  fetch-public-data/
         data-safeguards/  footnoted-report/  read-many/
  skills/<your existing skills>/

sci-bench/                        loads in Claude Code, on device and each site
  .claude-plugin/plugin.json
  .mcp.json                       declares the tool server
  server/
    kernel_server.py              kernels, run_cell, inspect_file
    ledger.py                     append-only ledger, hashing, secret search
    safeguards.py                 deid_check, soft stop, acknowledgements
    areas.py                      storage roles and their rules
    slurm.py                      submit_job, job_status, cancel_job, allocation kernels
    fetch.py                      fetch_data, manifest, checksums
    remote.py                     "reach over": fixed ssh and copy commands
    export.py                     notebook, analysis folder, HTML report
  agents/reviewer.md  reader.md
  commands/review.md  export.md  report.md  doctor.md
  hooks/hooks.json                soft-stop hook; reminder to use the kernel
```

Load a plugin from a folder for one session with `claude --plugin-dir`, check it with `claude plugin validate`, and share it from a Git repository set up as a marketplace [R0003].

## A project
<!-- id: KB09.02 -->

```
project/
  CLAUDE.md                       project instructions and memory
  .claude/settings.json           sandbox on; allowed hosts; read-deny for closed areas
  .sci-bench/sites.toml           sites and storage areas (no secrets)
  .sci-bench/site-profile-wehi.md smoke test results, dated
  env/environment.lock
  ledger/device.jsonl  ledger/wehi.jsonl
  data/MANIFEST.jsonl
  analysis/  figures/  reports/
```

Durable files live in the project, not in the plugin's folder, because the plugin folder's path changes with each version [R0004].

## The site file
<!-- id: KB09.03 -->

Every value below is a placeholder until the smoke tests fill it in (KB08.04).

```toml
[site.wehi]
ssh_host = "milton"                 # a nickname from your own ~/.ssh/config; no key here
scheduler = "slurm"
compute_has_internet = false        # from smoke test S6
fetch_on = "login"                  # login | transfer-node
heavy_kernel_threshold_gb = 4       # above this, kernels start in an allocation

[[site.wehi.area]]
name = "scratch";  path = "/vast/scratch/users/ang";  role = "work"
purge = "30 days without access";   backed_up = false

[[site.wehi.area]]
name = "projects"; path = "FILL-IN"; role = "keep"

[[site.wehi.area]]
name = "retrieve"; path = "FILL-IN"; role = "retrieve"

[[site.wehi.area]]
name = "identified"; path = "FILL-IN"; role = "closed"

# [site.pmc] and [site.spartan] are added the same way, after their own smoke tests.
```

The scratch path and purge rule come from WEHI workshop material (card LB-008) [R0009]; the account name from you [R0017].

## Acceptance tests
<!-- id: KB09.04 -->

| # | Test | Pass |
|---|---|---|
| 1 | Known answer | Simulated data with a chosen true value; the method recovers it within a stated tolerance |
| 2 | State | A table loaded in one run is used in the next, on device and in an allocation |
| 3 | Record | Every figure in a report resolves to a ledger line |
| 4 | Re-run | The exported notebook reproduces the numbers in a clean environment [R0018], [R0021] |
| 5 | Planted error | The reviewer flags a number changed by hand |
| 6 | Fetch | A small public accession downloads, its checksum matches, a manifest line is written, a second call does not download |
| 7 | Offline job | A batch job finishes using only cluster storage |
| 8 | Two places | A job submitted from the device appears in the site ledger; its result arrives with matching hashes; the repository synchronises with no conflict |
| 9 | No secrets | A search of repository, ledgers and plugin folders finds no key or token |
| 10 | Soft stop | A synthetic file with a "DOB" column stops Claude; Claude cannot acknowledge; your acknowledgement is in the ledger |
| 11 | Roles | A write to a `retrieve` area and a read of a `closed` area are both refused |

## Open decisions
<!-- id: KB09.05 -->

| Decision | Who | By |
|---|---|---|
| Is Claude Code permitted on the WEHI login node? | WEHI Research Computing | B0 |
| Which Claude account may be used with WEHI-held data? | WEHI and Peter Mac governance | Before B2 |
| What are the real paths and rules of each storage area? | You, then the operators | B0 |
| Is there a data-transfer node for large downloads? | Operators | B4 |
| Where does the project repository live, and who can see it? | You | B0 |

## Phases
<!-- id: KB09.06 -->

| Phase | Work | Effort | Suggested date | Done when |
|---|---|---|---|---|
| B0 | Ask the operators; run smoke tests S1 to S12; write the site profile and site file; create the repository | 1 day plus waiting | Friday 18 December 2026 | Site profile committed; open decisions answered or dated |
| B1 | Scaffold both plugins; validate; load on device and login node | 1 day | Friday 18 December 2026 | One owned skill is listed in both places |
| B2 | Safeguards first, then the engine on the device: `deid_check`, soft stop, storage roles, Python kernel, `run_cell`, ledger | 4 to 5 days | Friday 22 January 2027 | Tests 1, 2 (device), 9, 10, 11 pass |
| B3 | Engine on the cluster: R kernel, allocation kernels, Slurm tools | 3 days | Friday 29 January 2027 | Tests 2 (allocation) and 7 pass |
| B4 | Public data: `fetch_data`, manifest, checksums, retrieve-only copy-out | 3 days | Friday 5 February 2027 | Test 6 passes for one accession from each archive |
| B5 | Record: notebook and analysis export, reviewer, report | 3 days | Friday 12 February 2027 | Tests 3, 4, 5 pass |
| B6 | Skills: six new; owned skills added and tried | 2 days | Friday 19 February 2027 | One literature review and one figure made in Claude Code |
| B7 | "Reach over" from the device | 2 days | Friday 26 February 2027 | Test 8 passes |
| B8 | HTML report; marketplace repository; all tests; a colleague installs it | 2 days | Friday 5 March 2027 | Eleven tests pass |
| Later | Add Peter Mac, then Spartan: smoke tests, site block, install | Half a day each, plus approvals | When access exists | Tests 2, 6, 7, 11 pass at the new site |

About 21 to 22 working days for one person who knows Python. Dates assume part-time work and a break over the new year. Neither is measured.

Which Claude model and effort level to use at each stage, with a starting prompt for each, is in KB10.03 and KB10.06.

Safeguards come before the engine reads anything. That is why they are in B2 and not at the end.

## Risks
<!-- id: KB09.07 -->

| Risk | Response |
|---|---|
| Operators do not permit Claude Code on the login node | Use "reach over" for all cluster work; bring B7 forward |
| The sandbox cannot start on the login node (card LB-002) | Ask the operators for the two programs; set `failIfUnavailable`; until then, do not treat the session as sandboxed |
| Home on network storage breaks sessions on update (card LB-006) | Follow the vendor's advice in KB02.02 |
| A file thought de-identified is not | Three layers in KB07; placement first |
| Scratch purge removes inputs mid-project (card LB-008) | Manifest warns near the limit; keep environments and results in a `keep` area |
| Official Claude Code support for the vendor's plugins arrives (card LB-001) | Keep the engine small; skills, ledger, manifest and safeguards stay useful |
| One person maintains the tool server | Eight small files; eleven tests on every change |

### Sources for this file

- [R0002] https://claude.com/docs/plugins/platform-support.md (stored copy)
- [R0003] https://claude.com/docs/plugins/build.md (stored copy)
- [R0004] https://code.claude.com/docs/en/plugins/loading
- [R0009] https://wehi-education.github.io/Workshop-intermediate-slurm (search excerpts)
- [R0017] User statements, 11 December 2026
- [R0018] https://doi.org/10.1371/journal.pcbi.1003285
- [R0021] https://doi.org/10.1371/journal.pcbi.1007007
