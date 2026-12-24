function __dh_build_candidates --argument-names query
    set -l here (pwd -P)
    set -l qlen (string length -- $query)
    set -l dir_cands
    set -l file (__dh_data_dir $here)/entries
    if test -e $file
        set -l lines
        while read -l line
            set -a lines $line
        end < $file
        set -l sorted
        if test $qlen -eq 0
            set sorted (printf '%s\n' $lines | sort -t \t -k3,3nr)
        else
            set sorted (printf '%s\n' $lines | sort -t \t -k1,1nr -k2,2nr -k3,3nr)
        end
        for line in $sorted
            set -l parts (string split -m4 -- \t $line)
            test (count $parts) -lt 5; and continue
            set -l cmd (string unescape -- $parts[5])
            if test $qlen -eq 0; or string match -q -- "*$query*" $cmd
                set -a dir_cands $cmd
            end
        end
    end
    set -l session_cands
    for cmd in $__dh_session_hist
        if test $qlen -eq 0; or string match -q -- "*$query*" $cmd
            set -a session_cands $cmd
        end
    end
    set -l hist_cands
    if test $qlen -gt 0
        set hist_cands (history search --contains -- $query)
    else
        set hist_cands (history)
    end
    set -l seen
    set -l out
    for cmd in $session_cands $dir_cands $hist_cands
        if not contains -- $cmd $seen
            set -a seen $cmd
            set -a out $cmd
            if test (count $out) -ge 200
                break
            end
        end
    end
    test (count $out) -gt 0; and printf '%s\n' $out
end
