#!/bin/sh
# Argument validation of ajazzyctl. Every case here must be rejected before the
# device is opened, so this is safe to run with a mouse plugged in.
cli=${1:-./ajazzyctl}
failures=0

rejects() {
    want=$1; shift
    out=$("$cli" "$@" 2>&1) && { echo "FAIL (exit 0): $*"; failures=1; return; }
    case $out in
        *"$want"*) ;;
        *) echo "FAIL (no \"$want\"): $*: $out"; failures=1 ;;
    esac
}

rejects "Usage:"
rejects "Usage:" nonsense
rejects "must be a whole number" dpi set 7 800
rejects "must be a whole number" dpi set 1 abc
rejects "must be a whole number" power debounce 300
rejects "Accepted values" rate set 300
rejects "6 hex digits" dpicolor set 1 12zzzz
rejects "Colour must be RRGGBB" rgb steady 12zzzz
rejects "Unknown lighting mode" rgb disco
rejects "Unknown function" keys set 2 ""
rejects "Unknown key" keys set-key 2 ""
rejects "Unknown modifier" keys set-key 2 a hyper
rejects "Unknown action" macro set 2 10 nope
rejects "Expected exactly" raw 00
rejects "Expected exactly" raw 1z00000000000000000000000000000000000000000000000000000000000000

[ $failures = 0 ] && echo "cli arguments: all checks passed"
exit $failures
