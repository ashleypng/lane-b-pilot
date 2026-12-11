# Project instructions

## Data
- De-identified data only. Every data file needs a line in `data/MANIFEST.jsonl` before it is read.
- If a check warns or a file is unregistered, stop, say what was found, and wait. Do not look for another way to read the file.
- Never read from an area whose role is `closed` in `.sci-bench/sites.toml`.

## Where to run
- Fetch public data on the login node, before analysis. Compute nodes are assumed to have no internet until the site profile says otherwise.
- Heavy work goes to a Slurm job or an allocation kernel, never the login node.

## Record
- Compute every number in the kernel and print the numbers you quote.
- Do not edit `ledger/*.jsonl` by hand.

## Site facts
- `.sci-bench/site-profile-<site>.md` holds dated smoke test results. `.sci-bench/sites.toml` is derived from it.
