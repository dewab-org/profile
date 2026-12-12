is-executable dfx || return

# dfx replaces df. On macOS, statfs(2) reports container-wide figures for
# every APFS volume, so df -- and duf and dysk with it -- shows identical
# usage for volumes that differ wildly; dfx reads per-volume figures through
# getattrlist(2) instead.
#
# Safe to alias over df because dfx keeps df's -h as human-readable rather
# than help, so `df -h /` still does what muscle memory expects. Use
# `dfx --help` for help, and `dfx -P` where POSIX output is wanted.
alias df='dfx'

# dfx generates its own completion, so cache it rather than vendoring one.
autoload -Uz _dfx command-completion
(( ${+_comps} )) || typeset -g -A _comps
_comps[dfx]=_dfx
command-completion "${ZSH_CACHE_DIR}/completions/_dfx" dfx completion zsh &|
