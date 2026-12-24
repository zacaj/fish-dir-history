function __dh_write_config --argument-names dir key value
    __dh_ensure_dir (__dh_data_dir $dir); or return 1
    set -l file (__dh_data_dir $dir)/config
    set -l tmp (mktemp)
    set -l found 0
    if test -e $file
        while read -l line
            set -l parts (string split -m1 -- = $line)
            if test "$parts[1]" = "$key"
                echo "$key=$value" >> $tmp
                set found 1
            else
                echo $line >> $tmp
            end
        end < $file
    end
    if test $found = 0
        echo "$key=$value" >> $tmp
    end
    mv $tmp $file
end
