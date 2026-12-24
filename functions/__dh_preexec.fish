function __dh_preexec --on-event fish_preexec --argument-names cmd
    test -n "$cmd"; or return
    # per-session history (newest first); mirror fish's own history filter
    set -l keep 1
    if functions -q fish_should_add_to_history
        fish_should_add_to_history $cmd; or set keep 0
    else if string match -q -- ' *' $cmd
        set keep 0
    end
    if test $keep = 1
        set -l idx (contains -i -- $cmd $__dh_session_hist); and set -e __dh_session_hist[$idx]
        set -g __dh_session_hist $cmd $__dh_session_hist
    end
    set -l here (pwd -P)
    __dh_record_entry $here $cmd
    for anc in (__dh_ancestors $here)
        test -e (__dh_data_dir $anc)/config; or continue
        if test (__dh_read_config $anc include_subdirs) = true
            __dh_record_entry $anc $cmd
        end
    end
end
