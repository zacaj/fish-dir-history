set -l __dh_subcommands size include-subdirs list alias save reload status

complete -c dir-history -f
complete -c dir-history -n "not __fish_seen_subcommand_from $__dh_subcommands" -a "$__dh_subcommands"
complete -c dir-history -n "__fish_seen_subcommand_from include-subdirs" -a "true false"
complete -c dir-history -n "__fish_seen_subcommand_from alias" -a "--remove --list"
