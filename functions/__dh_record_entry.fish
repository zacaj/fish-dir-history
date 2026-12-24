function __dh_record_entry --argument-names dir cmd pin_override --description "record or bump a command entry for dir; pass 1 as 3rd arg to force-pin"
    test -n "$cmd"; or return 0
    __dh_ensure_dir (__dh_data_dir $dir); or return 1
    set -l file (__dh_data_dir $dir)/entries
    set -l now (date +%s)
    set -l escaped (string escape -- $cmd)
    set -l found 0
    set -l out
    if test -e $file
        while read -l line
            set -l parts (string split -m4 -- \t $line)
            if test (count $parts) -lt 5
                continue
            end
            if test "$parts[5]" = "$escaped"
                set -l pinned $parts[1]
                test -n "$pin_override"; and set pinned $pin_override
                set -l freq (math $parts[2] + 1)
                set -a out $pinned\t$freq\t$now\t$parts[4]\t$escaped
                set found 1
            else
                set -a out $line
            end
        end < $file
    end
    if test $found = 0
        set -l pinned 0
        test -n "$pin_override"; and set pinned $pin_override
        set -a out $pinned\t1\t$now\tcmd\t$escaped
    end
    printf '%s\n' $out > $file.tmp
    mv $file.tmp $file
    __dh_evict $dir
end
