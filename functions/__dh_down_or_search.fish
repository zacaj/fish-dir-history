function __dh_down_or_search
    if commandline --paging-mode
        commandline -f down-line
        return
    end
    set -l cur (commandline)
    if test "$__dh_search_active" = 1; and test "$cur" = "$__dh_search_last_shown"
        __dh_search_step -1
        return
    end
    commandline -f down-line
end
