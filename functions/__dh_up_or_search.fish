function __dh_up_or_search
    if commandline --paging-mode
        commandline -f up-line
        return
    end
    if test (commandline -L) != 1
        commandline -f up-line
        return
    end
    set -l cur (commandline)
    if test "$__dh_search_active" = 1; and test "$cur" = "$__dh_search_last_shown"
        __dh_search_step 1
        return
    end
    set -g __dh_search_query $cur
    set -g __dh_search_candidates (__dh_build_candidates $cur)
    set -g __dh_search_index 0
    set -g __dh_search_active 1
    __dh_search_step 1
end
