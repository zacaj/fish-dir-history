function __dh_search_step --argument-names delta
    set -g __dh_search_index (math $__dh_search_index + $delta)
    set -l max (count $__dh_search_candidates)
    if test $__dh_search_index -lt 1; or test $max -eq 0
        set -g __dh_search_index 0
        set -g __dh_search_active 0
        commandline -r -- $__dh_search_query
        set -g __dh_search_last_shown $__dh_search_query
        return
    end
    if test $__dh_search_index -gt $max
        set -g __dh_search_index $max
    end
    commandline -r -- $__dh_search_candidates[$__dh_search_index]
    set -g __dh_search_last_shown $__dh_search_candidates[$__dh_search_index]
end
