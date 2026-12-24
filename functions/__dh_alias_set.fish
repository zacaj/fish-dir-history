function __dh_alias_set --argument-names dir name cmd
    __dh_ensure_dir (__dh_data_dir $dir); or return 1
    set -l file (__dh_data_dir $dir)/aliases
    set -l esc (string escape -- $cmd)
    set -l out
    set -l found 0
    if test -e $file
        while read -l line
            set -l parts (string split -m1 -- \t $line)
            if test (count $parts) -ge 1; and test "$parts[1]" = "$name"
                set -a out $name\t$esc
                set found 1
            else
                set -a out $line
            end
        end < $file
    end
    if test $found = 0
        set -a out $name\t$esc
    end
    printf '%s\n' $out > $file.tmp
    mv $file.tmp $file
end
