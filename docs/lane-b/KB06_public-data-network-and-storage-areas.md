# Lane B Knowledge Bank: Public data, network and storage areas
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: How public code and data come in, how network access is controlled in Claude Code, and how storage areas with different access levels are handled.
**Status**: Proposed design; sandbox facts verified from a page read in part
**Key Sources**: Claude Code sandboxing [R0005]; archive papers [R0024], [R0025], [R0026]; user statements [R0017]
**Review by**: 2027-01-15

## The sources
<!-- id: KB06.01 -->

| Source | Holds | Reference |
|---|---|---|
| GitHub | Code and releases | |
| Zenodo | Archived datasets and software with DOIs; has a REST API | [R0014] |
| GEO | Functional genomics datasets | [R0024] |
| SRA | Raw sequencing reads | [R0025] |
| ENA | Raw reads, assemblies and annotation | [R0026] |

Out of scope: controlled-access archives and anything that needs a data access agreement. Fetch those yourself under the terms you signed.

## One recorded door: fetch_data
<!-- id: KB06.02 -->

`fetch_data` takes an accession or DOI and a destination area.

1. It runs only where there is internet. On most clusters that is the login node or a data-transfer node; smoke tests S5 and S6 tell you which (KB08.02).
2. It connects only to the archive hosts in its own list.
3. It checks the download against the archive's published checksum where one exists, and computes its own hash either way.
4. It writes a manifest line (KB05.03).
5. A second call for the same accession finds the manifest line and does not download again.

Because you expect compute nodes to have no internet [R0017], fetching is a separate, earlier step from analysis. A batch job reads only from cluster storage.

## Network control in Claude Code
<!-- id: KB06.03 -->

| Fact | Source |
|---|---|
| The sandbox is off by default. Turn it on with `/sandbox` or `sandbox.enabled`. | [R0005] |
| On Linux it needs the `bubblewrap` and `socat` programs (card LB-002). | [R0005] |
| If the sandbox cannot start, Claude Code by default runs commands unsandboxed; `sandbox.failIfUnavailable` set to true makes it stop instead. | [R0005] |
| The list of allowed domains starts empty. `sandbox.network.allowedDomains` adds to it. | [R0005] |
| A command that needs a new domain produces a prompt in the ordinary permission modes. | [R0005] |
| Plain `ssh` cannot connect from a sandboxed command; git over HTTPS works (card LB-003). | [R0005] |
| File tools, hooks and tool servers run outside the sandbox (card LB-004). | [R0005] |
| An organisation can enforce its own domain list and lock sandbox settings. | [R0005] |

> **⚠ Verify**: The sandbox page was read to 100,000 of its 124,748 characters. Its "Security limitations" section was not reached.

## How the plan uses that control
<!-- id: KB06.04 -->

1. Turn the sandbox on where it is available, and set `failIfUnavailable` so a missing sandbox is noticed, not silently skipped.
2. Keep a short, reviewed list of hosts in the project's settings file, under version control.
3. Approve anything else one prompt at a time.
4. If the login node lacks `bubblewrap` or `socat`, ask the operators. Do not work around it.
5. Use HTTPS for git.

Hosts to expect. Confirm each at its first prompt; these are from general knowledge and from running the smoke test script in the build session, not from the archives' documentation.

| Purpose | Hosts |
|---|---|
| Code | `github.com`, `api.github.com` |
| Zenodo | `zenodo.org` |
| GEO and SRA | `www.ncbi.nlm.nih.gov`, `eutils.ncbi.nlm.nih.gov`, `ftp.ncbi.nlm.nih.gov` |
| ENA | `www.ebi.ac.uk`, `ftp.sra.ebi.ac.uk` |
| Packages | Your conda channel and Python package index hosts |

## Storage areas by role
<!-- id: KB06.05 -->

You described areas with different access levels, including one that is retrieve only [R0017]. The site file gives each area a role, and tools obey the role.

| Role | Meaning | Tools may | Typical use |
|---|---|---|---|
| `work` | Read and write; may be purged | Read, write, delete their own files | Scratch for jobs and intermediates |
| `keep` | Read and write; not purged | Read, write; never delete without asking | Environments, results, ledger copies |
| `source` | Read only | Read | Shared reference data |
| `retrieve` | Read only, and only by copying out | Copy named files to a `work` area with a manifest line; never open in place, never write | Your "scratch, retrieve only" area |
| `closed` | Not for Claude | Nothing | Anything holding identified data |

Rules:

- A purge policy is recorded per area. For an area with a 30-day no-access deletion rule (card LB-008) [R0009], the tool warns when a manifest file there is close to the limit. It does not "touch" files to dodge the policy.
- A `closed` area is also listed in Claude Code's read-deny settings, so the file tools cannot open it [R0005].
- Smoke test S7 checks that each area behaves as its role says (KB08.02).

> **⚠ Verify**: What "retrieve only" means on your cluster is taken from your description [R0017]. Fill in its real path and rules after S7 and after asking the operators.

### Sources for this file

- [R0005] https://code.claude.com/docs/en/sandboxing.md (read in part)
- [R0009] https://wehi-education.github.io/Workshop-intermediate-slurm (search excerpts)
- [R0014] https://developers.zenodo.org/ (search excerpt)
- [R0017] User statements, 11 December 2026
- [R0024] https://doi.org/10.1093/nar/gks1193
- [R0025] https://doi.org/10.1093/nar/gkq1019
- [R0026] https://doi.org/10.1093/nar/gkad1067
