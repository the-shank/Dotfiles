function agy --wraps agy
    if set -q AGY_PROJECT
        and test -n "$AGY_PROJECT"
        and not contains -- --project $argv
        and not contains -- --new-project $argv
        and not string match -q -- '--project=*' $argv
        command agy --project "$AGY_PROJECT" $argv
    else
        command agy $argv
    end
end
