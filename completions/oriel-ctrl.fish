# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_oriel_ctrl_global_optspecs
    string join \n s/socket= j/json h/help V/version
end

function __fish_oriel_ctrl_needs_command
    # Figure out if the current invocation already has a command.
    set -l cmd (commandline -opc)
    set -e cmd[1]
    argparse -s (__fish_oriel_ctrl_global_optspecs) -- $cmd 2>/dev/null
    or return
    if set -q argv[1]
        # Also print the command, so this can be used to figure out what it is.
        echo $argv[1]
        return 1
    end
    return 0
end

function __fish_oriel_ctrl_using_subcommand
    set -l cmd (__fish_oriel_ctrl_needs_command)
    test -z "$cmd"
    and return 1
    contains -- $cmd[1] $argv
end

complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -s V -l version -d 'Print version'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "hello" -d 'The protocol, the compositor\'s version and backend, and whether what is only for tests is allowed'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "windows" -d 'Every window'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "workspaces" -d 'Every workspace, in the one row the primary screen shows one of'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "outputs" -d 'Every output (screen), the first one first'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "layers" -d 'Every layer surface (bars, backgrounds…), from the back'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "keyboards" -d 'Keyboard layouts and plugged-in keyboards'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "pointers" -d 'Touchpad and mouse settings, and the devices plugged in'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "lock" -d 'Whether the session is locked or the screen dark, and the idle time'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "cursor" -d 'Where the pointer is on the desktop'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "surfaces" -d 'Every surface, with what it is, the window or layer it belongs to, and what is shown of its damage'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "events" -d 'Print what happens, a line of JSON each, until interrupted. The first lines are what there is now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "subscribe" -d 'Print what happens, a line of JSON each, until interrupted. The first lines are what there is now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "workspace" -d 'Show a workspace on the primary output, whichever has the focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "add-workspace" -d 'Put another workspace after the others'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "remove-workspace" -d 'Take the last workspace away; its windows go to the one before it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "focus" -d 'Bring a window forward with its workspace and give it the focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "cycle" -d 'Give the focus to the window after the front one'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "move-to" -d 'Move a window (the focused one unless given) to a workspace'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "move-to-workspace" -d 'Move a window (the focused one unless given) to a workspace'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "close" -d 'Ask a window (the focused one unless given) to close'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "mode" -d 'Put a window (the focused one unless given) in a mode'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "set-mode" -d 'Put a window (the focused one unless given) in a mode'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "minimize" -d 'Minimize a window (the focused one unless given)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "quit" -d 'End the compositor, and the session with it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "screen" -d 'Turn the screens on or off'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "idle" -d 'Seconds without input before the screens go dark: 0 for never, otherwise 10 to 86400'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "inhibit" -d 'Keep the screens from locking and going dark while a command runs, or until interrupted when none is given'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "bind-shortcut" -d 'Be told of a shortcut until interrupted: a line of JSON each time one of its keys goes down or comes up. The last program to ask for a name, or for a key, has it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "switcher" -d 'Have Alt+Tab open the task switcher, or leave it to the programs as it is when oriel starts'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "live-wallpaper" -d 'Say whether the wallpaper moves: what is behind the cards of a screen that turns or shows the overview is blurred once and stays so (off, as it is when oriel starts), or again ten times a second'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "overview" -d 'Open or close the overview of the focused output, where its windows are laid out side by side; the other of the two when neither is given'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "theme" -d 'The colours of what oriel draws itself (title bars, menus, tooltips, the task switcher). Colours left out are the built-in dark or light theme\'s'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "effects" -d 'The effects windows and menus come and go with. This is the whole set: what is left out goes back to its default'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "output" -d 'Outputs: trying settings, keeping or reverting them, focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "keyboard" -d 'Keyboard layouts'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "touchpad" -d 'Settings for every touchpad; with none given, what they are now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "mouse" -d 'Settings for every mouse (and trackball, trackpoint…); with none given, what they are now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "pointer" -d 'Moving the pointer, its buttons and wheel'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "touch" -d 'Fingers on a touch screen: put down, moved and lifted'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "shortcut" -d 'Have the focused window believe these keys were pressed together, as ctrl+v; keys are xkb keysym names, in any case'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "edit-text" -d 'Change the text field being typed in, as an input method does'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "key" -d 'Press and release a key, or only press or release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "keys" -d 'Press keys in order and release them in reverse, as alt+tab'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "type" -d 'Type text on a US layout, key by key, as a person would'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "screenshot" -d 'Write what an output shows to a file, a PNG, JPEG or binary PPM by its extension'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "check-damage" -d 'Compare what each output shows with drawing it afresh (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "damage-hint" -d 'Show where a surface says it changed, or every surface (those to come too) when none is given: as damage events (--log), or tinted on the screen for a moment (--show). Prints what it gets now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "raw" -d 'Send a request written in JSON as it is, as {"do": "hello"}'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_needs_command" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand hello" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand hello" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand hello" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand windows" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand windows" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand windows" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspaces" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspaces" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspaces" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand outputs" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand outputs" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand outputs" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand layers" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand layers" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand layers" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboards" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboards" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboards" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointers" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointers" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointers" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand lock" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand lock" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand lock" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cursor" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cursor" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cursor" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand surfaces" -s w -l window -d 'Only the surfaces of this window' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand surfaces" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand surfaces" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand surfaces" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand events" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand events" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand events" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand subscribe" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand subscribe" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand subscribe" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspace" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspace" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand workspace" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand add-workspace" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand add-workspace" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand add-workspace" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand remove-workspace" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand remove-workspace" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand remove-workspace" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand focus" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand focus" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand focus" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cycle" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cycle" -s b -l backwards -d 'To the one at the back instead'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cycle" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand cycle" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to" -l stay -d 'Stay where we are instead of following the window'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to-workspace" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to-workspace" -l stay -d 'Stay where we are instead of following the window'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to-workspace" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand move-to-workspace" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand close" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand close" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand close" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mode" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mode" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mode" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand set-mode" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand set-mode" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand set-mode" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand minimize" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand minimize" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand minimize" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand quit" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand quit" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand quit" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screen" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screen" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screen" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand idle" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand idle" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand idle" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand inhibit" -s w -l why -d 'Why, for whoever asks the compositor what keeps it awake' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand inhibit" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand inhibit" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand inhibit" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand bind-shortcut" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand bind-shortcut" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand bind-shortcut" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand switcher" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand switcher" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand switcher" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand live-wallpaper" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand live-wallpaper" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand live-wallpaper" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand overview" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand overview" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand overview" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l background -d 'Behind the windows' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l surface -d 'Menus, tooltips, the task switcher' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l text -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l text-dim -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l text-faint -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l accent -d 'What is chosen or switched on' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l link -d 'Text that can be clicked' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l danger -d 'What cannot be undone' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l frame -d 'Title bar and border of the focused window' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l frame-inactive -d 'Title bars and borders of the others' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l dark -d 'Light text on dark'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -l light -d 'Dark text on light'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand theme" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -s d -l duration -d 'Milliseconds windows slide over as they move or resize, 0 to 5000; the other animations scale with it' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -l open -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -l close -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -l minimize -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -l restore -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -l menu -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand effects" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "try" -d 'Try settings on an output for 15 seconds; they go back by themselves unless kept. What is not given stays as it is'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "keep" -d 'Keep the settings being tried, writing them to the settings file'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "revert" -d 'Give up the settings being tried'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "focus" -d 'Give the focus to an output'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "add" -d 'Add an output that shows nothing, and print its name (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "remove" -d 'Remove an output added that way (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and not __fish_seen_subcommand_from try keep revert focus add remove help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l scale -d 'Scale, 1 to 8 (the closest that can be); "auto" for the backend\'s' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l refresh -d 'Refresh rate in Hz (the closest at this size); "auto" for the monitor\'s preferred one' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l rotation -d 'How far the picture is turned clockwise, in degrees, for a monitor on its side or upside down' -r -f -a "0\t''
90\t''
180\t''
270\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l hdr -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l white -d 'How bright plain white is in HDR, in cd/m², 80 to 1000' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l position -d 'Where its top left corner goes, as X,Y; "auto" to the right of the others' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l primary -d 'Make it the first output' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l reset -d 'Start from nothing decided, instead of from what is decided now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -l keep -d 'Keep the settings at once instead of trying them. Nothing brings them back by itself if the monitor shows nothing'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from try" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from keep" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from keep" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from keep" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from revert" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from revert" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from revert" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from focus" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from focus" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from focus" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from add" -l scale -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from add" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from add" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from remove" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from remove" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from remove" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "try" -d 'Try settings on an output for 15 seconds; they go back by themselves unless kept. What is not given stays as it is'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "keep" -d 'Keep the settings being tried, writing them to the settings file'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "revert" -d 'Give up the settings being tried'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "focus" -d 'Give the focus to an output'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "add" -d 'Add an output that shows nothing, and print its name (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "remove" -d 'Remove an output added that way (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand output; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "set" -d 'Set the layouts of every keyboard, or of one. What is not given stays as it is; an empty value clears it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "reset" -d 'Every keyboard back to the default layouts, or one back to what every keyboard has'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "switch" -d 'Turn to another layout: next, prev, or its number from 0'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "add" -d 'Pretend a keyboard was plugged in'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "remove" -d 'Pretend that keyboard was unplugged'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and not __fish_seen_subcommand_from set reset switch add remove help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s d -l device -d 'Only this keyboard, by device name' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -l rules -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -l model -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s l -l layout -d 'Layouts with commas between, as us,ru' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s v -l variant -d 'A variant for each layout, as ,phonetic' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s o -l options -d 'xkb options with commas between, as grp:alt_shift_toggle' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -l reset -d 'Start from nothing instead of from what is set now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from set" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from reset" -s d -l device -d 'The keyboard\'s device name' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from reset" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from reset" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from reset" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch" -s d -l device -d 'current (the keyboard in use), all, or a device name' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from switch" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from add" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from add" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from add" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from remove" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from remove" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from remove" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "set" -d 'Set the layouts of every keyboard, or of one. What is not given stays as it is; an empty value clears it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "reset" -d 'Every keyboard back to the default layouts, or one back to what every keyboard has'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "switch" -d 'Turn to another layout: next, prev, or its number from 0'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "add" -d 'Pretend a keyboard was plugged in'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "remove" -d 'Pretend that keyboard was unplugged'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keyboard; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l tap -d 'Tapping clicks: one finger left, two right, three middle' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l tap-drag -d 'Tap and keep the finger down to drag' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l natural-scroll -d 'Content follows the fingers, as on a phone' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l speed -d 'Pointer speed, -1 to 1' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l accel -r -f -a "adaptive\t''
flat\t''
auto\t'The device\'s own'"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l disable-while-typing -d 'Ignore the touchpad for a moment after typing' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l scroll -r -f -a "two-finger\t''
edge\t''
auto\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l click -d 'Which button pressing the whole pad clicks' -r -f -a "button-areas\t''
clickfinger\t''
auto\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l send-events -r -f -a "enabled\t''
disabled\t''
disabled-on-external-mouse\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -l reset -d 'Start from the defaults instead of from what is set now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touchpad" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -l speed -d 'Pointer speed, -1 to 1' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -l accel -r -f -a "adaptive\t''
flat\t''
auto\t'The device\'s own'"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -l natural-scroll -d 'The wheel scrolls the other way' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -l left-handed -d 'Swap the left and right buttons' -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -l reset -d 'Start from the defaults instead of from what is set now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand mouse" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -f -a "move" -d 'Put the pointer somewhere on the desktop, or take it there over a while, the way a hand would'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -f -a "button" -d 'Press and release a button, or only press or release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -f -a "click" -d 'Move somewhere and click there'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -f -a "scroll" -d 'Scroll by this many pixels'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and not __fish_seen_subcommand_from move button click scroll help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from move" -s d -l duration -d 'Milliseconds to take, up to a minute' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from move" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from move" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from move" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button" -l down -d 'Only press it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button" -l up -d 'Only release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from button" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from click" -s b -l button -r -f -a "left\t''
right\t''
middle\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from click" -l hold -d 'Milliseconds the button is held down' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from click" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from click" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from click" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from scroll" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from scroll" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from scroll" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from help" -f -a "move" -d 'Put the pointer somewhere on the desktop, or take it there over a while, the way a hand would'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from help" -f -a "button" -d 'Press and release a button, or only press or release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from help" -f -a "click" -d 'Move somewhere and click there'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from help" -f -a "scroll" -d 'Scroll by this many pixels'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand pointer; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -f -a "down" -d 'Put a finger down somewhere on the desktop'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -f -a "move" -d 'Move a finger that is down to another place'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -f -a "up" -d 'Lift a finger'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and not __fish_seen_subcommand_from down move up help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from down" -s f -l finger -d 'A number that tells this finger from the others' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from down" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from down" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from down" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from move" -s f -l finger -d 'A number that tells this finger from the others' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from move" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from move" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from move" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from up" -s f -l finger -d 'A number that tells this finger from the others' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from up" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from up" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from up" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from help" -f -a "down" -d 'Put a finger down somewhere on the desktop'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from help" -f -a "move" -d 'Move a finger that is down to another place'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from help" -f -a "up" -d 'Lift a finger'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand touch; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand shortcut" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand shortcut" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand shortcut" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -l delete-before -d 'Bytes to delete before the cursor' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -l delete-after -d 'Bytes to delete after the cursor' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -s c -l commit -d 'Text to put in for good' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -s p -l preedit -d 'Text being composed, with the cursor at its end; empty clears it' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand edit-text" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -s k -l keyboard -d 'The number of the keyboard it is pressed on' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -l down -d 'Only press it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -l up -d 'Only release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand key" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keys" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keys" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand keys" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand type" -s i -l interval -d 'Milliseconds from one key to the next' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand type" -l jitter -d 'Up to how many milliseconds each key is early or late, at random' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand type" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand type" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand type" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s o -l output -d 'The output; the first one unless given, or the one the rectangle starts on' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s r -l rect -d 'Only this part of the desktop, as X,Y,W,H in its logical pixels, as windows\' rectangles are; it must lie on one output' -r
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s l -l logical -d 'Scale it down to its size on the desktop, so that a pixel of it is a point the pointer can be sent to'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand screenshot" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand check-damage" -l dump -d 'Write both pictures next to this path' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand check-damage" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand check-damage" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand check-damage" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand damage-hint" -l log -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand damage-hint" -l show -r -f -a "on\t''
off\t''"
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand damage-hint" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand damage-hint" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand damage-hint" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand raw" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand raw" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand raw" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand completions" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand completions" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand completions" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand complete-names" -s s -l socket -d 'The compositor\'s socket. Without it, ORIEL_SOCKET, or the one for WAYLAND_DISPLAY under XDG_RUNTIME_DIR' -r -F
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand complete-names" -s j -l json -d 'Print what oriel answers as it is, one line of JSON, instead of tables and indented JSON'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand complete-names" -s h -l help -d 'Print help'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "hello" -d 'The protocol, the compositor\'s version and backend, and whether what is only for tests is allowed'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "windows" -d 'Every window'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "workspaces" -d 'Every workspace, in the one row the primary screen shows one of'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "outputs" -d 'Every output (screen), the first one first'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "layers" -d 'Every layer surface (bars, backgrounds…), from the back'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "keyboards" -d 'Keyboard layouts and plugged-in keyboards'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "pointers" -d 'Touchpad and mouse settings, and the devices plugged in'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "lock" -d 'Whether the session is locked or the screen dark, and the idle time'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "cursor" -d 'Where the pointer is on the desktop'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "surfaces" -d 'Every surface, with what it is, the window or layer it belongs to, and what is shown of its damage'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "events" -d 'Print what happens, a line of JSON each, until interrupted. The first lines are what there is now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "workspace" -d 'Show a workspace on the primary output, whichever has the focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "add-workspace" -d 'Put another workspace after the others'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "remove-workspace" -d 'Take the last workspace away; its windows go to the one before it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "focus" -d 'Bring a window forward with its workspace and give it the focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "cycle" -d 'Give the focus to the window after the front one'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "move-to" -d 'Move a window (the focused one unless given) to a workspace'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "close" -d 'Ask a window (the focused one unless given) to close'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "mode" -d 'Put a window (the focused one unless given) in a mode'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "minimize" -d 'Minimize a window (the focused one unless given)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "quit" -d 'End the compositor, and the session with it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "screen" -d 'Turn the screens on or off'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "idle" -d 'Seconds without input before the screens go dark: 0 for never, otherwise 10 to 86400'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "inhibit" -d 'Keep the screens from locking and going dark while a command runs, or until interrupted when none is given'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "bind-shortcut" -d 'Be told of a shortcut until interrupted: a line of JSON each time one of its keys goes down or comes up. The last program to ask for a name, or for a key, has it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "switcher" -d 'Have Alt+Tab open the task switcher, or leave it to the programs as it is when oriel starts'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "live-wallpaper" -d 'Say whether the wallpaper moves: what is behind the cards of a screen that turns or shows the overview is blurred once and stays so (off, as it is when oriel starts), or again ten times a second'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "overview" -d 'Open or close the overview of the focused output, where its windows are laid out side by side; the other of the two when neither is given'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "theme" -d 'The colours of what oriel draws itself (title bars, menus, tooltips, the task switcher). Colours left out are the built-in dark or light theme\'s'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "effects" -d 'The effects windows and menus come and go with. This is the whole set: what is left out goes back to its default'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "output" -d 'Outputs: trying settings, keeping or reverting them, focus'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "keyboard" -d 'Keyboard layouts'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "touchpad" -d 'Settings for every touchpad; with none given, what they are now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "mouse" -d 'Settings for every mouse (and trackball, trackpoint…); with none given, what they are now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "pointer" -d 'Moving the pointer, its buttons and wheel'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "touch" -d 'Fingers on a touch screen: put down, moved and lifted'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "shortcut" -d 'Have the focused window believe these keys were pressed together, as ctrl+v; keys are xkb keysym names, in any case'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "edit-text" -d 'Change the text field being typed in, as an input method does'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "key" -d 'Press and release a key, or only press or release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "keys" -d 'Press keys in order and release them in reverse, as alt+tab'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "type" -d 'Type text on a US layout, key by key, as a person would'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "screenshot" -d 'Write what an output shows to a file, a PNG, JPEG or binary PPM by its extension'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "check-damage" -d 'Compare what each output shows with drawing it afresh (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "damage-hint" -d 'Show where a surface says it changed, or every surface (those to come too) when none is given: as damage events (--log), or tinted on the screen for a moment (--show). Prints what it gets now'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "raw" -d 'Send a request written in JSON as it is, as {"do": "hello"}'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and not __fish_seen_subcommand_from hello windows workspaces outputs layers keyboards pointers lock cursor surfaces events workspace add-workspace remove-workspace focus cycle move-to close mode minimize quit screen idle inhibit bind-shortcut switcher live-wallpaper overview theme effects output keyboard touchpad mouse pointer touch shortcut edit-text key keys type screenshot check-damage damage-hint raw help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "try" -d 'Try settings on an output for 15 seconds; they go back by themselves unless kept. What is not given stays as it is'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "keep" -d 'Keep the settings being tried, writing them to the settings file'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "revert" -d 'Give up the settings being tried'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "focus" -d 'Give the focus to an output'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "add" -d 'Add an output that shows nothing, and print its name (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from output" -f -a "remove" -d 'Remove an output added that way (headless backend)'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from keyboard" -f -a "set" -d 'Set the layouts of every keyboard, or of one. What is not given stays as it is; an empty value clears it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from keyboard" -f -a "reset" -d 'Every keyboard back to the default layouts, or one back to what every keyboard has'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from keyboard" -f -a "switch" -d 'Turn to another layout: next, prev, or its number from 0'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from keyboard" -f -a "add" -d 'Pretend a keyboard was plugged in'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from keyboard" -f -a "remove" -d 'Pretend that keyboard was unplugged'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from pointer" -f -a "move" -d 'Put the pointer somewhere on the desktop, or take it there over a while, the way a hand would'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from pointer" -f -a "button" -d 'Press and release a button, or only press or release it'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from pointer" -f -a "click" -d 'Move somewhere and click there'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from pointer" -f -a "scroll" -d 'Scroll by this many pixels'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from touch" -f -a "down" -d 'Put a finger down somewhere on the desktop'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from touch" -f -a "move" -d 'Move a finger that is down to another place'
complete -c oriel-ctrl -n "__fish_oriel_ctrl_using_subcommand help; and __fish_seen_subcommand_from touch" -f -a "up" -d 'Lift a finger'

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
