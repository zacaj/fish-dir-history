function __dh_unload_aliases
    if set -q __dh_loaded_aliases
        for name in $__dh_loaded_aliases
            functions -e $name 2>/dev/null
        end
    end
    set -e __dh_loaded_aliases
end
