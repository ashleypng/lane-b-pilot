#!/usr/bin/env bash
# Lane B smoke test. Run it yourself on the cluster's login node (and, if you like, on your device).
# It only looks: it installs nothing, changes no settings, prints no environment variables,
# and writes nothing unless you pass --write-test, in which case it creates and removes one
# empty file in each directory you name as writable.
#
# Usage:
#   bash 03_smoke_test.sh [--compute] [--write-test] [--area NAME=PATH[:expect]] ...
#     --compute      also run a 2-minute, 1-core Slurm step to test internet from a compute node
#     --write-test   really try to create (then delete) one empty file in areas expected rw
#     --area         a storage area to check; expect is rw, ro or retrieve (read, no write)
#   Example:
#     bash 03_smoke_test.sh --compute --area scratch=/vast/scratch/users/$USER:rw \
#          --area projects=/path/to/projects/mylab:rw --area retrieve=/path/to/retrieve-only:retrieve
#
# A PASS here shows that something works. It does not show that it is permitted.
set -u
COMPUTE=0; WRITE=0; AREAS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --compute) COMPUTE=1 ;;
    --write-test) WRITE=1 ;;
    --area) shift; AREAS+=("${1:-}") ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac; shift
done
HOSTS="github.com api.github.com zenodo.org www.ncbi.nlm.nih.gov eutils.ncbi.nlm.nih.gov ftp.ncbi.nlm.nih.gov www.ebi.ac.uk api.anthropic.com claude.ai"
row() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4"; }   # id, check, result, detail
have() { command -v "$1" >/dev/null 2>&1; }
ver() { "$@" 2>&1 | head -n 1 | cut -c1-80; }
probe() {  # prints HTTP status, or "none" when no answer came back
  local code
  code=$(curl -s -o /dev/null -m 10 -w '%{http_code}' "https://$1" 2>/dev/null)
  [ -z "$code" ] || [ "$code" = "000" ] && code=none
  echo "$code"
}
echo "# Lane B smoke test  $(date '+%Y-%m-%d %H:%M %Z')"
printf 'id\tcheck\tresult\tdetail\n'

# S1 where am I
row S1 host INFO "$(hostname 2>/dev/null) ($(uname -sm))"
OS=$( ( . /etc/os-release 2>/dev/null && echo "$NAME $VERSION_ID" ) || echo unknown )
row S1 operating-system INFO "$OS"
row S1 home-filesystem INFO "$(df -PT "$HOME" 2>/dev/null | awk 'NR==2{print $2" on "$1}')"
row S1 memory-GB INFO "$(awk '/MemTotal/{printf "%.0f", $2/1048576}' /proc/meminfo 2>/dev/null)"

# S2 scheduler
if have sbatch; then row S2 slurm PASS "$(ver sbatch --version)"
  row S2 partitions INFO "$(sinfo -h -o '%P' 2>/dev/null | tr '\n' ' ' | cut -c1-120)"
else row S2 slurm FAIL "sbatch not found (expected on a cluster login node)"; fi

# S3 tools the plan relies on
for t in git python3 R curl tmux screen ssh rsync; do
  if have "$t"; then row S3 "tool:$t" PASS "$(command -v "$t")"; else row S3 "tool:$t" MISSING "-"; fi
done
CONDA=none; for t in micromamba mamba conda; do have "$t" && { CONDA=$t; break; }; done
[ "$CONDA" = none ] && row S3 conda-style-tool MISSING "micromamba, mamba or conda (may need a module)" || row S3 conda-style-tool PASS "$CONDA"
if have module || type module >/dev/null 2>&1; then row S3 environment-modules PASS "module command present"; else row S3 environment-modules INFO "no module command in this shell"; fi

# S4 Claude Code and its sandbox prerequisites
if have claude; then row S4 claude-code PASS "$(ver claude --version) at $(command -v claude)"
else row S4 claude-code MISSING "not installed; installing it is your decision and the operators'"; fi
for t in bwrap socat; do
  if have "$t"; then row S4 "sandbox:$t" PASS "$(command -v "$t")"; else row S4 "sandbox:$t" MISSING "sandbox cannot start without it on Linux"; fi
done

# S5 internet from this node
if have curl; then for h in $HOSTS; do
  c=$(probe "$h"); [ "$c" = none ] && row S5 "login-net:$h" FAIL "no answer in 10 s" || row S5 "login-net:$h" PASS "HTTP $c"
done; else row S5 login-net SKIP "curl not found"; fi

# S6 internet from a compute node (only with --compute)
if [ "$COMPUTE" = 1 ] && have srun; then
  out=$(srun --quiet --time=2 --cpus-per-task=1 --mem=200M bash -c '
    printf "%s " "$(hostname)"
    for h in github.com www.ncbi.nlm.nih.gov www.ebi.ac.uk; do
      c=$(curl -s -o /dev/null -m 10 -w "%{http_code}" "https://$h" 2>/dev/null); [ -z "$c" ] || [ "$c" = 000 ] && c=none
      printf "%s=%s " "$h" "$c"
    done' 2>&1 | tail -n 1)
  case "$out" in *=2*|*=3*|*=4*) row S6 compute-net PASS "$out" ;; *=none*) row S6 compute-net NO-INTERNET "$out" ;; *) row S6 compute-net ERROR "$(echo "$out" | cut -c1-120)" ;; esac
else row S6 compute-net SKIP "pass --compute to run a 2-minute Slurm step"; fi

# S7 storage areas
[ ${#AREAS[@]} -eq 0 ] && row S7 storage SKIP "name areas with --area NAME=PATH:rw|ro|retrieve"
for a in ${AREAS[@]+"${AREAS[@]}"}; do
  name=${a%%=*}; rest=${a#*=}; path=${rest%:*}; exp=${rest##*:}; [ "$exp" = "$rest" ] && exp=rw
  if [ ! -d "$path" ]; then row S7 "area:$name" FAIL "not a directory: $path"; continue; fi
  r=no; w=no; [ -r "$path" ] && [ -x "$path" ] && r=yes; [ -w "$path" ] && w=yes
  if [ "$WRITE" = 1 ] && [ "$exp" = rw ]; then
    f="$path/.lane-b-smoke-$$"; if ( : > "$f" ) 2>/dev/null; then rm -f "$f"; w=yes-tested; else w=no-tested; fi
  fi
  free=$(df -Ph "$path" 2>/dev/null | awk 'NR==2{print $4" free of "$2}')
  case "$exp:$r:$w" in
    rw:yes:yes*|ro:yes:no|retrieve:yes:no) res=PASS ;;
    ro:yes:yes*|retrieve:yes:yes*) res=WARN ;;   # writable where you expected read-only
    *) res=FAIL ;;
  esac
  row S7 "area:$name" "$res" "expected $exp; read $r; write $w; $free"
done

# S8 one sign-in per session (device side): is connection sharing configured?
if [ -r "$HOME/.ssh/config" ] && grep -qi '^[[:space:]]*ControlMaster' "$HOME/.ssh/config"; then
  row S8 ssh-connection-sharing PASS "ControlMaster set in ~/.ssh/config"
else row S8 ssh-connection-sharing INFO "not set here (only matters on the machine you ssh from)"; fi
echo "# Done. Copy this table into the site profile. PASS means it works, not that it is allowed."
