function __dh_ensure_dir --argument-names dir
    if not set -q __dh_dirs_ensured
        set -g __dh_dirs_ensured
    end
    if not contains -- $dir $__dh_dirs_ensured
        if test (string length -- $dir) -gt 3800
            echo "dir-history: path too deep, skipping ($dir)" >&2
            return 1
        end
        test -d $dir; or mkdir -p $dir
        set -g __dh_dirs_ensured $__dh_dirs_ensured $dir
    end
end
