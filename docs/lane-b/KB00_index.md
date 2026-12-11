# Lane B Knowledge Bank: Index
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: Navigation and key facts for building and running a self-made Claude Code research plugin on a device and Slurm clusters reached over SSH. Separate from the cs-to-claude-code bundle.
**Status**: Partially verified
**Key Sources**: Claude Code sandboxing [R0005]; setup [R0007]; user statements [R0017]
**Review by**: 2026-12-18

## Key facts
<!-- id: KB00.01 -->

1. Lane B stands alone: the vendor says its Claude Science plugins do not work in Claude Code yet [R0001]. See KB01.01.
2. First site is the WEHI cluster, Milton, which uses Slurm [R0008]. Peter Mac and University of Melbourne clusters come later [R0017]. See KB01.02.
3. Three things about the site are not yet known and are settled by smoke tests, not by assumption (card LB-011). See KB08.
4. The Claude Code sandbox is off by default, needs two programs on Linux, and does not let plain `ssh` through [R0005]. See KB06.03.
5. Tool servers and hooks run outside the sandbox [R0005], so the plugin must carry its own limits. See KB03.05.
6. Only de-identified data, with a local check and a soft stop that a person, not Claude, acknowledges. See KB07.
7. De-identified does not mean risk-free: health and genomic data have been re-identified [R0028], [R0029], [R0030]. See KB07.01.
8. Each build stage has a suggested model, effort level and starting prompt; safeguards and SSH code get an independent review at the highest effort [R0031], [R0032]. See KB10.

## Files
<!-- id: KB00.02 -->

| File | Covers |
|---|---|
| KB01 | Scope, sites and what is known |
| KB02 | Three places, two modes, one record |
| KB03 | The analysis engine |
| KB04 | The science skills |
| KB05 | Ledger, manifest, notebooks and reviewer |
| KB06 | Public data, network and storage areas |
| KB07 | Data safeguards: de-identified only, checks and soft stop |
| KB08 | Smoke tests |
| KB09 | Build shape, phases, tests and risks |
| KB10 | Build runbook: model, effort and starting prompt for each stage |
| implementation_guide.md | How to use the bundle, use cases, vignettes, beginner steps |

## How claims are marked
<!-- id: KB00.03 -->

- `[R0005]` points to a row in `01_evidence/references_master.csv`.
- "card LB-003" points to a dated claim in `01_evidence/cards/evidence_cards.csv`.
- "⚠ Verify" marks a single-source claim, a claim from a page read only in part or as a search excerpt, or a point that depends on a site.
- **Proposed** marks design that has not been built.

### Sources for this file

- [R0001] https://claude.com/docs/claude-science/migration-faq.md
- [R0005] https://code.claude.com/docs/en/sandboxing.md
- [R0007] https://code.claude.com/docs/en/setup.md
- [R0008] https://wehi-researchcomputing.github.io/Workshop-IntroToHPC-Slurm/02-milton.html
- [R0017] User statements, 11 December 2026
- [R0031] https://code.claude.com/docs/en/model-config.md
- [R0032] https://claude.com/blog/claude-model-and-effort-level-in-claude-code
- [R0028] https://doi.org/10.1371/journal.pone.0028071
- [R0029] https://doi.org/10.1126/science.1229566
- [R0030] https://doi.org/10.1038/nrg3723
