function __dh_ancestors --argument-names path
    set -l cur $path
    while test $cur != /
        set cur (path dirname -- $cur)
        echo $cur
        if test $cur = /
            break
        end
    end
end
