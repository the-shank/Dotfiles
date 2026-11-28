function smassh-with-stats --description 'Run smassh, then print the average of the last 10 tests'
    smassh
    or return

    jq -r --slurpfile cfg ~/.config/smassh/smassh.json '
        def avg(f): map(f) | add / length * 10 | round / 10;
        $cfg[0] as $c | $c.mode as $m | $c[$m + "_count"] as $k
        | [.data[] | select(.mode == $m and .count == $k and (.failed | not))]
        | .[-10:]
        | if length == 0 then "smassh: no \($m)/\($k) tests yet"
          else "smassh: last \(length) \($m)/\($k) tests: \(avg(.wpm)) wpm, \(avg(.accuracy))% accuracy"
          end' ~/.local/share/smassh/smassh.json
end
