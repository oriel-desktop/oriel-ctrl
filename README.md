# oriel-ctrl

oriel's own socket from the command line: what there is to know (windows,
workspaces, outputs, keyboards…), what there is to be done (focus, move,
close, try output settings, switch layouts…), and what happens,
each a subcommand. What each request does is in oriel's `src/ipc/`.

```sh
cargo build --release
target/release/oriel-ctrl --help
```

Completions for fish and bash are in `completions/`; `scripts/install.sh`
puts them where the shells look. Besides the subcommands and their
options, they offer the windows, workspaces, outputs, keyboards and surfaces there
are now, asked of oriel as the line is completed. They are made from the
command line with `oriel-ctrl completions fish` (or `bash`), and
`cargo test` fails when the files are older than that:

```sh
for sh in fish bash; do cargo run -q -- completions $sh > completions/oriel-ctrl.$sh; done
```

The socket is the one `-s` names; without it, `ORIEL_SOCKET`, which
programs oriel starts are given; without that,
`$XDG_RUNTIME_DIR/oriel/$WAYLAND_DISPLAY.sock`.

## Asking

```sh
oriel-ctrl windows                  # windows, workspaces, outputs, layers and surfaces as tables
oriel-ctrl -j windows               # what oriel answers, as one line of JSON
oriel-ctrl keyboards                # the rest as indented JSON
oriel-ctrl events                   # what happens, a line each, until interrupted
oriel-ctrl events window focus      # only these
oriel-ctrl surfaces -w 7            # only the surfaces of window 7
```

## Damage

Where a surface says it changed can be shown, for one surface by its
number in `surfaces`, or for every surface, those to come too, when none
is given: as `damage` events, or tinted on the screen for a moment.

```sh
oriel-ctrl damage-hint 12 --log on --show on
oriel-ctrl events damage            # where surface 12 changed, each commit
oriel-ctrl damage-hint --show on    # every surface tinted where it changes
oriel-ctrl damage-hint --log off --show off
```

## Doing

A window left out is the one that has the focus.

```sh
oriel-ctrl workspace 2
oriel-ctrl add-workspace           # or remove-workspace, the last one
oriel-ctrl focus 7
oriel-ctrl move-to 2 7 --stay       # without --stay, the screen follows it
oriel-ctrl mode left-half
oriel-ctrl close
oriel-ctrl idle 300                 # seconds before the screens go dark
oriel-ctrl inhibit -- make          # the screens neither lock nor go dark while it runs
oriel-ctrl bind-shortcut me:term Super+Return   # a line each time the key goes down or up
oriel-ctrl switcher on               # Alt+Tab opens the task switcher
oriel-ctrl overview                  # open the overview, or close it
oriel-ctrl live-wallpaper on         # the wallpaper moves: blur it again behind the cards, ten times a second
oriel-ctrl theme --light --accent '#2f7d6b'
oriel-ctrl effects -d 300 --open fade --menu zoom
oriel-ctrl pointer move 600 400 -d 300
oriel-ctrl shortcut ctrl+v
oriel-ctrl edit-text --commit 你好
oriel-ctrl raw '{"do": "hello"}'    # any request, as it is
```

## Settings

oriel takes output, keyboard, touchpad and mouse settings as a whole set,
what is left out going back to its default. oriel-ctrl asks for what is
set now and changes only what it is given, so one option can be changed by
itself; `--reset` starts from nothing instead. `auto` takes an option out,
leaving it to the device or the backend.

```sh
oriel-ctrl output try DP-1 --scale 1.5 --refresh 144   # reverted in 15 s…
oriel-ctrl output keep                                  # …unless kept
oriel-ctrl output try eDP-1 --rotation 90              # a monitor on its side
oriel-ctrl keyboard set -l us,ru -o grp:alt_shift_toggle
oriel-ctrl keyboard set -d 'Some Keyboard' -l de
oriel-ctrl keyboard switch next
oriel-ctrl touchpad                                     # what is set now
oriel-ctrl touchpad --tap off --speed -0.3 --accel flat
oriel-ctrl mouse --left-handed on
```

## Doing what the user does

For tests and scripts: input as though from a person, outputs that show
nothing, screenshots.

```sh
oriel-ctrl pointer click 300 200
oriel-ctrl touch down 300 200       # finger 0 unless -f says
oriel-ctrl touch move 400 200
oriel-ctrl touch up
oriel-ctrl key enter                # pressed and released; --down or --up for one
oriel-ctrl keys super+shift+s
oriel-ctrl type 'hello' --interval 60 --jitter 20
oriel-ctrl output add 1920 1080 --scale 1.25            # headless backend
oriel-ctrl screenshot shot.png      # png, jpg or ppm by the extension; a relative path is from here
oriel-ctrl screenshot -l -r 0,0,800,600 part.png   # part of the desktop, at its logical size
oriel-ctrl check-damage             # headless backend
```

A request oriel refuses prints its message and code on stderr and exits
with 1.
