function __dh_evict --argument-names dir
    set -l file (__dh_data_dir $dir)/entries
    test -e $file; or return 0
    set -l size (__dh_read_config $dir size)
    set -l exempt
    set -l nonexempt
    while read -l line
        set -l parts (string split -m4 -- \t $line)
        test (count $parts) -lt 5; and continue
        if test "$parts[1]" = 1 -o "$parts[4]" = alias
            set -a exempt $line
        else
            set -a nonexempt $line
        end
    end < $file
    if test (count $nonexempt) -gt $size
        # keep the newest recent_pct% of size, fill the rest with the most-used
        set -l recent_n (math -s0 "round($size * $(__dh_read_config $dir recent_pct) / 100)")
        set -l by_time (printf '%s\n' $nonexempt | sort -t \t -k3,3nr)
        set -l kept
        test $recent_n -gt 0; and set kept $by_time[1..$recent_n]
        set -l rest_n (math $size - $recent_n)
        if test $rest_n -gt 0
            set -l by_freq (printf '%s\n' $by_time[(math $recent_n + 1)..-1] | sort -t \t -k2,2nr -k3,3nr)
            set -a kept $by_freq[1..$rest_n]
        end
        set nonexempt $kept
    end
    set -l all $exempt $nonexempt
    test (count $all) -gt 0; and printf '%s\n' $all > $file.tmp; or touch $file.tmp
    mv $file.tmp $file
end
