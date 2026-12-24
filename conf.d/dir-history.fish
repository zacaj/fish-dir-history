set -q dir_history_default_size; or set -U dir_history_default_size 50
# % of size reserved for most-recent entries; the rest keeps most-used
set -q dir_history_default_recent_pct; or set -U dir_history_default_recent_pct 30
set -q dir_history_default_include_subdirs; or set -U dir_history_default_include_subdirs false
set -q dir_history_hotkey; or set -U dir_history_hotkey \es

if status --is-interactive
    # force-autoload event-handler functions so their --on-event/--on-variable
    # registration takes effect at startup, not just on first manual call
    functions -q __dh_preexec

    bind up __dh_up_or_search
    bind -M insert up __dh_up_or_search
    bind down __dh_down_or_search
    bind -M insert down __dh_down_or_search

    bind $dir_history_hotkey __dh_hotkey_save
    bind -M insert $dir_history_hotkey __dh_hotkey_save

    __dh_pwd_handler
end
