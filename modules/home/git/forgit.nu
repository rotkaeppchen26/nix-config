# Applies a git command to all repos in the current directory, in parallel.
# --wrapped so flags like `forgit status --short` reach git instead of nushell.
def --wrapped forgit [...args: string] {
    let dirs = (ls | where type == dir | get name)
    if ($dirs | is-empty) {
        error make --unspanned { msg: $"forgit: no repositories found in ($env.PWD)" }
    }
    $dirs | par-each --keep-order {|d|
        let r = (git -C $d ...$args | complete)
        $"($d)\n($r.stdout)($r.stderr)----\n"
    } | str join | print --no-newline
}
