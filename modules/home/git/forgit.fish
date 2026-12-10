set -l dirs (find . -mindepth 1 -maxdepth 1 -type d -not -name '.*')
if test (count $dirs) -eq 0
    echo "forgit: no repositories found in "(pwd) >&2
    return 1
end

set -l tmpdir (mktemp -d)
set -l pids

for i in (seq (count $dirs))
    begin
        echo $dirs[$i]
        git -C $dirs[$i] $argv
    end > $tmpdir/$i.out 2>&1 &
    set -a pids $last_pid
end
wait $pids

for i in (seq (count $dirs))
    cat $tmpdir/$i.out
    echo "----"
end
rm -rf $tmpdir
