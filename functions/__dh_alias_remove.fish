function __dh_alias_remove --argument-names dir name
    set -l file (__dh_data_dir $dir)/aliases
    test -e $file; or return 0
    set -l out
    while read -l line
        set -l parts (string split -m1 -- \t $line)
        if test (count $parts) -ge 1; and test "$parts[1]" = "$name"
            continue
        end
        set -a out $line
    end < $file
    test (count $out) -gt 0; and printf '%s\n' $out > $file.tmp; or touch $file.tmp
    mv $file.tmp $file
end
