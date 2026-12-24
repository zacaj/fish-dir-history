function __dh_read_config --argument-names dir key
    set -l file (__dh_data_dir $dir)/config
    if test -e $file
        while read -l line
            set -l parts (string split -m1 -- = $line)
            if test "$parts[1]" = "$key"
                echo $parts[2]
                return 0
            end
        end < $file
    end
    switch $key
        case size
            echo $dir_history_default_size
        case include_subdirs
            echo $dir_history_default_include_subdirs
        case recent_pct
            echo $dir_history_default_recent_pct
    end
end
