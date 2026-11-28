function notify_on_long_running --on-event fish_postexec
    set -l last_status $status
    set -l threshold 5000

    # Ignored bins
    set -l ignored_bins \
        # text editors
        nvim vim vi nano helix hx xed \
        # pagers & documentation
        man less bat \
        # remote & shells
        ssh telnet ssh-add \
        # system monitors
        top htop btop nvtop iotop glances \
        # multiplexers
        tmux zellij screen \
        # file managers
        ranger y yazi nnn lf mc joshuto \
        # interactive
        lazygit lazydocker python ipython fzf git rga-fzf ldconfig fg \
        gdu cdh ncspot gemini opencode claude pi codex agy jj jjd zi pomo \
        smassh smassh-with-stats
    set -l cmd_clean (string replace -r '^sudo\s+' '' -- $argv[1])
    set -l cmd_name (string replace -r '^([A-Z_][A-Z0-9_]*=\S+\s+)+' '' -- $cmd_clean | string split -f1 " ")
    if contains -- $cmd_name $ignored_bins
        return
    end

    # ignored command prefixes
    set -l ignored_prefixes \
        "docker container attach" \
        "docker container start" \
        "docker attach" \
        "git rebase"
    for prefix in $ignored_prefixes
        if string match -q -- "$prefix*" $cmd_clean
            return
        end
    end

    if test $CMD_DURATION -gt $threshold
        set -l status_msg Success
        if test $last_status -ne 0
            set status_msg Failed
        end

        if type -q notify-send
            notify-send "Task Finished ($status_msg)" "$argv" --icon utilities-terminal
        else
            send_slack_notification.sh "$status_msg | $argv"
        end
    end
end
