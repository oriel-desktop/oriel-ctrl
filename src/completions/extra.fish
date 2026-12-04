
# What clap leaves out: the choices of arguments that are not options,
# and the windows, workspaces, outputs, keyboards and surfaces there are
# now, asked of oriel as the line is completed.

function __fish_oriel_ctrl_names --argument-names kind
    set -l cmd (commandline -opc)
    set -e cmd[1]
    set -l socket
    argparse -s (__fish_oriel_ctrl_global_optspecs) -- $cmd 2>/dev/null
    and set -q _flag_socket
    and set socket --socket $_flag_socket
    # argparse leaves argv as what it did not take, so the kind is
    # kept apart.
    oriel-ctrl $socket complete-names $kind 2>/dev/null
end

# Whether the subcommand is one of these and the word being completed is
# the nth that is not an option, counting oriel-ctrl.
function __fish_oriel_ctrl_at --argument-names n
    __fish_oriel_ctrl_using_subcommand $argv[2..]
    and __fish_is_nth_token $n
end

complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspace focus move-to close mode minimize screen idle switcher shortcut keys type key raw events cycle output keyboard pointer touch touchpad mouse theme effects edit-text surfaces damage-hint" -f

complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 2 workspace move-to" -a "(__fish_oriel_ctrl_names workspaces)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 2 focus close minimize" -a "(__fish_oriel_ctrl_names windows)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 3 move-to mode" -a "(__fish_oriel_ctrl_names windows)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 2 mode" -a "normal maximized fullscreen left-half right-half"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 2 screen switcher" -a "on off"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand events" -a "output window workspace workspaces output-focus focus window-closed output-removed output-settings layout caps-lock keyboards pointers layer layer-closed lock damage"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_at 2 damage-hint" -a "(__fish_oriel_ctrl_names surfaces)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand surfaces" -s w -l window -x -a "(__fish_oriel_ctrl_names windows)"

complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try focus remove; and __fish_is_nth_token 3" -a "(__fish_oriel_ctrl_names outputs)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s o -l output -x -a "(__fish_oriel_ctrl_names outputs)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set reset switch" -s d -l device -x -a "(__fish_oriel_ctrl_names keyboards)"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch; and __fish_is_nth_token 3" -a "next prev"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch" -s d -l device -x -a "current all"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button; and __fish_is_nth_token 3" -a "left right middle"
