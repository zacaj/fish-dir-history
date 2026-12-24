function __dh_root
    if not set -q __dh_root_cache
        if test -n "$XDG_DATA_HOME"
            set -g __dh_root_cache $XDG_DATA_HOME/fish-dir-history
        else
            set -g __dh_root_cache $HOME/.local/share/fish-dir-history
        end
    end
    echo $__dh_root_cache
end
