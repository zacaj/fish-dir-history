function __dh_pwd_handler --on-variable PWD
    if status --is-interactive
        __dh_unload_aliases
        __dh_load_aliases (pwd -P)
    end
end
