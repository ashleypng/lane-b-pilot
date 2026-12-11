# Lane B Knowledge Bank: Data safeguards: de-identified only, checks and soft stop
**Created**: 2026-12-11
**Last Updated**: 2026-12-11
**Scope**: The rule that only de-identified data is used, the checks that support it, the soft stop, and how credentials are handled. It is a design, not a compliance statement.
**Status**: Proposed design; the check script exists and was tested on synthetic files
**Key Sources**: User statements [R0017]; El Emam 2011 [R0028]; Erlich 2014 [R0030]; hooks reference [R0006]
**Review by**: 2027-01-15

## The rule, and why it needs checks
<!-- id: KB07.01 -->

Only de-identified data is used, with checks and a soft stop warning [R0017].

Checks are needed because "de-identified" is a claim about a file, and claims can be wrong. A systematic review found successful re-identification attacks on health data [R0028]. Genomes in research datasets have been linked to surnames using public genealogy records [R0029], and a review sets out several routes by which genetic data can identify people [R0030].

Anything Claude reads becomes part of the conversation that Claude Code sends to Anthropic's service to do its work. So the safeguard has to act before Claude reads a file, on the machine where the file lives.

> **⚠ Verify**: This is a technical safeguard. Whether a dataset may be used with this tool at all is decided by its ethics approval, its data custodian and each institution's rules (KB01.04).

## Layer 1: every dataset is registered
<!-- id: KB07.02 -->

Each of your own datasets gets a manifest line (KB05.03) that states who attests it is de-identified, on what date, and under which approval. Registration is a person's act. Claude can draft the line; a person confirms it.

## Layer 2: the tripwire
<!-- id: KB07.03 -->

`deid_check` looks at a file's name, its column names and a sample of rows, locally. It reports column names, counts and kinds of pattern. It never prints cell values.

| It looks for | Examples |
|---|---|
| Direct identifiers in column names | name, surname, initials |
| Record numbers | MRN, UR, Medicare number |
| Dates of birth or death | DOB, date of death |
| Contact details | address, postcode, phone, email |
| Exact event dates | admission, diagnosis, collection date |
| Free text | notes, comments, clinical history |
| Patterns in values | email addresses, phone numbers, long digit strings, full dates, long text |
| Individual-level genomic files | BAM, CRAM, VCF, FASTQ: always a warning |
| File names | "identified", "linkage", "key file" |

Verdicts: **CLEAR** (nothing found) or **WARN**. A reference version is in this bundle at `03_course/code/python/03_deid_check.py`. It was run on three synthetic files and gave the expected verdicts (`04_audit/code_verification_report.md`).

CLEAR is not proof. The check cannot see a renamed column, a rare diagnosis in a small town, or identifiers inside a binary file.

## Layer 3: the soft stop
<!-- id: KB07.04 -->

A soft stop is a warning that halts the step until a person has looked and decided. It is not a permanent block.

| Trigger | What happens |
|---|---|
| A data file has no manifest line | Stop |
| `deid_check` returns WARN | Stop, with the findings |
| A read is aimed at a `closed` area | Refused outright; this one is a hard stop |

How it works:

1. The tool server runs the check before `inspect_file`, before a kernel's first read of a file, and before an export.
2. A hook on Claude Code's own file and shell tools runs the same check when a data file is named. The hooks reference shows such a hook denying a tool call with a reason [R0006].
3. On a stop, Claude is told what was found and that it must not continue or look for another way in.
4. **You** pass the stop by typing `sci-bench ack <file> --reason "..."` in your own terminal. The command needs a real keyboard session and refuses otherwise. A project permission rule also denies Claude running it.
5. The acknowledgement is tied to that file's hash, written to the ledger with your name, the time, the reason and the findings, and lapses if the file changes.

Claude cannot acknowledge on your behalf. That is the point of the design.

> **⚠ Verify**: Whether a hook can return "ask" and show you a prompt directly was not confirmed in the part of the hooks page that was read (card LB-007). The design above needs only "deny with a reason", which was confirmed [R0006].

## What the safeguards do not catch
<!-- id: KB07.05 -->

- A hook sees tool calls, not everything a script does once it is running.
- Shell commands are matched by pattern; an unusual command can slip past.
- The check samples rows; it does not read whole files.
- Individual-level genomic data always warns, because pattern checks cannot judge it [R0029], [R0030].

So the first line of defence is placement: identified data lives only in `closed` areas (KB06.05). The tripwire is the second line.

## Credentials
<!-- id: KB07.06 -->

| Credential | Where it lives | Never |
|---|---|---|
| SSH key for a cluster | Your SSH agent; a host nickname in your SSH configuration | In the plugin, the repository or the ledger |
| GitHub access | The GitHub command-line tool's own sign-in over HTTPS | In a file Claude reads |
| Archive tokens, if used | Environment variables set outside the project, or the system keychain | In `.mcp.json`, skills or committed settings |

Do not put API keys or other secrets in plugin files; everyone who installs a plugin receives its files [R0003]. Only your own credentials are used, at every site.

## A note on "like Perplexity"
<!-- id: KB07.07 -->

You asked for checks "like Perplexity" [R0017]. This bundle reads that as: a visible check that runs first, tells you plainly what it found, and lets you decide whether to go on. If you meant a specific feature of that product, the design in KB07.04 is the place to change.

### Sources for this file

- [R0003] https://claude.com/docs/plugins/build.md (stored copy)
- [R0006] https://code.claude.com/docs/en/hooks.md (read in part)
- [R0017] User statements, 11 December 2026
- [R0028] https://doi.org/10.1371/journal.pone.0028071
- [R0029] https://doi.org/10.1126/science.1229566
- [R0030] https://doi.org/10.1038/nrg3723
