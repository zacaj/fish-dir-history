function __dh_load_aliases --argument-names dir
    set -g __dh_loaded_aliases
    __dh_load_aliases_from $dir
    for anc in (__dh_ancestors $dir)
        test -e (__dh_data_dir $anc)/config; or continue
        if test (__dh_read_config $anc include_subdirs) = true
            __dh_load_aliases_from $anc
        end
    end
end
