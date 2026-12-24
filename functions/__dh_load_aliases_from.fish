function __dh_load_aliases_from --argument-names dir
    set -l f (__dh_data_dir $dir)/aliases
    test -e $f; or return 0
    while read -l line
        set -l parts (string split -m1 -- \t $line)
        test (count $parts) -lt 2; and continue
        set -l name $parts[1]
        set -l esc_cmd $parts[2]
        if type -q $name
            echo "dir-history: alias '$name' skipped (would shadow an existing command)" >&2
            continue
        end
        set -l def "function $name --no-scope-shadowing --description \"dir-history alias ($dir)\"
    eval $esc_cmd \$argv
end"
        eval $def
        set -g __dh_loaded_aliases $__dh_loaded_aliases $name
    end < $f
end
