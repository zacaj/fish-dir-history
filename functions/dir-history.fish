function dir-history --description "manage per-directory command history and aliases"
    set -l cmd $argv[1]
    set -l rest $argv[2..-1]
    switch "$cmd"
        case size
            __dh_cli_size $rest
        case include-subdirs
            __dh_cli_include_subdirs $rest
        case list
            __dh_cli_list $rest
        case alias
            __dh_cli_alias $rest
        case save
            __dh_cli_save $rest
        case reload
            __dh_unload_aliases
            __dh_load_aliases (pwd -P)
            echo "dir-history: reloaded"
        case status
            __dh_cli_status
        case '' -h --help
            __dh_cli_help
        case '*'
            echo "dir-history: unknown subcommand '$cmd'" >&2
            __dh_cli_help >&2
            return 1
    end
end

function __dh_cli_help
    echo "usage: dir-history <subcommand> [args]"
    echo "  size [N]                     get/set this directory's entry cap"
    echo "  include-subdirs [true|false] get/set whether descendants aggregate here"
    echo "  list [--dir PATH] [--all]    show recorded/pinned entries"
    echo "  alias <name> <command...>    create/update a directory-scoped alias"
    echo "  alias --remove <name>        remove an alias"
    echo "  alias --list                 list this directory's aliases"
    echo "  save [command...]            pin a command (defaults to the previous one)"
    echo "  reload                       re-read config/aliases for the current directory"
    echo "  status                       show resolved config and data paths"
end

function __dh_cli_size --argument-names value
    set -l here (pwd -P)
    if test -n "$value"
        if not string match -qr '^\d+$' -- $value
            echo "dir-history: size must be a non-negative integer" >&2
            return 1
        end
        __dh_write_config $here size $value
        __dh_evict $here
    end
    echo (__dh_read_config $here size)
end

function __dh_cli_include_subdirs --argument-names value
    set -l here (pwd -P)
    if test -n "$value"
        if test "$value" != true; and test "$value" != false
            echo "dir-history: include-subdirs must be 'true' or 'false'" >&2
            return 1
        end
        __dh_write_config $here include_subdirs $value
    end
    echo (__dh_read_config $here include_subdirs)
end

function __dh_cli_save
    set -l here (pwd -P)
    if test (count $argv) -gt 0
        __dh_record_entry $here (string join ' ' -- $argv) 1
        echo "dir-history: pinned"
        return 0
    end
    set -l prior (history search --max 2)
    if test (count $prior) -lt 2
        echo "dir-history: no previous command to pin" >&2
        return 1
    end
    __dh_record_entry $here $prior[2] 1
    echo "dir-history: pinned '$prior[2]'"
end

function __dh_cli_status
    set -l here (pwd -P)
    set -l ef (__dh_data_dir $here)/entries
    set -l ac (__dh_data_dir $here)/aliases
    set -l entry_count 0
    set -l alias_count 0
    test -e $ef; and set entry_count (count (cat $ef))
    test -e $ac; and set alias_count (count (cat $ac))
    echo "directory:        $here"
    echo "data dir:         "(__dh_data_dir $here)
    echo "size:             "(__dh_read_config $here size)
    echo "include-subdirs:  "(__dh_read_config $here include_subdirs)
    echo "entries:          $entry_count"
    echo "aliases:          $alias_count"
end

function __dh_cli_list
    set -l dir (pwd -P)
    set -l show_all 0
    set -l i 1
    while test $i -le (count $argv)
        switch $argv[$i]
            case --dir
                set i (math $i + 1)
                set dir (realpath -- $argv[$i] 2>/dev/null; or echo $argv[$i])
            case --all
                set show_all 1
        end
        set i (math $i + 1)
    end
    __dh_cli_list_one $dir
    if test $show_all = 1
        for anc in (__dh_ancestors $dir)
            test -e (__dh_data_dir $anc)/config; or continue
            if test (__dh_read_config $anc include_subdirs) = true
                echo
                echo "-- aggregated from $anc --"
                __dh_cli_list_one $anc
            end
        end
    end
end

function __dh_cli_list_one --argument-names dir
    set -l file (__dh_data_dir $dir)/entries
    if not test -e $file
        echo "(no entries for $dir)"
        return
    end
    set -l lines
    while read -l line
        set -a lines $line
    end < $file
    set -l sorted (printf '%s\n' $lines | sort -t \t -k1,1nr -k2,2nr -k3,3nr)
    for line in $sorted
        set -l parts (string split -m4 -- \t $line)
        test (count $parts) -lt 5; and continue
        set -l pin " "
        test "$parts[1]" = 1; and set pin "*"
        set -l cmd (string unescape -- $parts[5])
        printf "%s  freq=%-4s  %s  %s\n" $pin $parts[2] (date -d @$parts[3] '+%Y-%m-%d %H:%M') $cmd
    end
end

function __dh_cli_alias
    set -l here (pwd -P)
    if test (count $argv) -eq 0
        echo "usage: dir-history alias <name> <command...> | --remove <name> | --list" >&2
        return 1
    end
    switch $argv[1]
        case --list
            set -l f (__dh_data_dir $here)/aliases
            if test -e $f
                while read -l line
                    set -l parts (string split -m1 -- \t $line)
                    test (count $parts) -lt 2; and continue
                    printf "%s -> %s\n" $parts[1] (string unescape -- $parts[2])
                end < $f
            end
            return 0
        case --remove
            set -l name $argv[2]
            if test -z "$name"
                echo "dir-history: alias --remove needs a name" >&2
                return 1
            end
            __dh_alias_remove $here $name
        case '*'
            set -l name $argv[1]
            set -l cmdargs $argv[2..-1]
            if test (count $cmdargs) -eq 0
                echo "dir-history: alias needs a command" >&2
                return 1
            end
            if type -q $name; and not contains -- $name $__dh_loaded_aliases
                echo "dir-history: alias '$name' would shadow an existing command, not saving" >&2
                return 1
            end
            __dh_alias_set $here $name (string join ' ' -- $cmdargs)
    end
    __dh_unload_aliases
    __dh_load_aliases (pwd -P)
end
