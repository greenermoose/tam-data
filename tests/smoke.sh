#!/bin/sh
set -eu

BIN="${1:-./build/tam-grid}"
TMPDIR="$(mktemp -d "${TMPDIR:-/tmp}/td_smoke_XXXXXX")"
trap 'rm -rf "$TMPDIR"' EXIT

# 1. --version and --help
ver="$("$BIN" --version)"
expected="tam-grid $(cat "$(dirname "$0")/../VERSION")"
case "$ver" in
    "$expected"|"$expected ("*")") ;;
    *) echo "FAIL: unexpected --version output: $ver" >&2; exit 1 ;;
esac

help_out="$("$BIN" --help)"
for pat in "usage: tam-grid " "--json" "--jsonl" "--ini" "--fwf" "--ps" "Space / Ctrl+H" "S / gS / C / gC / O"; do
    case "$help_out" in
        *"$pat"*) ;;
        *) echo "FAIL: --help missing '$pat'" >&2; exit 1 ;;
    esac
done

# 2. Invalid CLI flag returns non-zero
if "$BIN" --no-such-flag >"$TMPDIR/error" 2>&1; then
    echo "FAIL: invalid flag should exit non-zero" >&2
    exit 1
fi

grep -q "^tam-grid: unknown argument: --no-such-flag" "$TMPDIR/error"

# Default configuration prefers the new path and can still read the old one.
export XDG_CONFIG_HOME="$TMPDIR/config"
legacy="$XDG_CONFIG_HOME/tamlinux/tam-data"
current="$XDG_CONFIG_HOME/tamlinux/tam-grid"
mkdir -p "$legacy" "$current"
printf '[tam-data]\nauto_width_cap = invalid\n' >"$legacy/config.ini"
"$BIN" --demo --batch 2>"$TMPDIR/error"
grep -q '^tam-grid: config warning:' "$TMPDIR/error"
printf '[tam-grid]\nauto_width_cap = 60\n' >"$current/config.ini"
"$BIN" --demo --batch 2>"$TMPDIR/error"
test ! -s "$TMPDIR/error"
"$BIN" --config "$legacy/config.ini" --demo --batch 2>"$TMPDIR/error"
grep -q '^tam-grid: config warning:' "$TMPDIR/error"
printf '[tam-data]\nauto_width_cap = 60\n' >"$legacy/config.ini"
"$BIN" --config "$legacy/config.ini" --demo --batch 2>"$TMPDIR/error"
test ! -s "$TMPDIR/error"

# 3. Prepare .vd replay scripts
cat >"$TMPDIR/noop.vd" <<'EOF'
sheet	col	row	longname	input	comment
		0	go-down		
EOF

cat >"$TMPDIR/transform.vd" <<EOF
sheet	col	row	longname	input	comment
		0	addcol-expr	val * 2	
		0	save-sheet	$TMPDIR/out.csv	
EOF

# 4. CSV file + batch expression transform + save
cat >"$TMPDIR/in.csv" <<'EOF'
name,val
alpha,10
beta,20
EOF

"$BIN" -p "$TMPDIR/transform.vd" -b "$TMPDIR/in.csv"
grep -q "alpha,20,10" "$TMPDIR/out.csv"
grep -q "beta,40,20" "$TMPDIR/out.csv"

# 5. Piped stdin CSV
printf 'k,v\nx,1\ny,2\n' | "$BIN" --csv -p "$TMPDIR/noop.vd" -b

# 6. Extended loaders (JSON, JSONL, INI, FWF, directory, --demo)
printf '[{"a":1,"b":"ok"},{"a":2,"b":"yes"}]\n' >"$TMPDIR/in.json"
printf '{"k":"p","n":1}\n{"k":"q","n":2}\n' >"$TMPDIR/in.jsonl"
printf '[sec]\nhost = localhost\nport = 8080\n' >"$TMPDIR/in.ini"
printf 'ID   NAME\n1    Ada\n2    Bob\n' >"$TMPDIR/in.fwf"

"$BIN" -p "$TMPDIR/noop.vd" -b "$TMPDIR/in.json"
"$BIN" -p "$TMPDIR/noop.vd" -b "$TMPDIR/in.jsonl"
"$BIN" -p "$TMPDIR/noop.vd" -b "$TMPDIR/in.ini"
"$BIN" -p "$TMPDIR/noop.vd" -b "$TMPDIR/in.fwf"
"$BIN" -p "$TMPDIR/noop.vd" -b "$TMPDIR"
"$BIN" --demo -p "$TMPDIR/noop.vd" -b

echo "ok: smoke tests passed"
