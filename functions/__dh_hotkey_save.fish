function __dh_hotkey_save
    set -l buf (commandline)
    set -l here (pwd -P)
    if test -n "$buf"
        __dh_record_entry $here $buf 1
    else
        set -l last (history search --max 1)
        test -n "$last"; and __dh_record_entry $here $last 1
    end
    echo -s (set_color green) "[dir-history] pinned" (set_color normal)
    commandline -f repaint
end
