//! oriel-ctrl: oriel's own socket from the command line.
//!
//! Each command is one request (or a few) over the compositor's socket,
//! `$XDG_RUNTIME_DIR/oriel/<display>.sock`; `IPC.md` and the compositor's
//! `src/ipc/` say what each does. Where the protocol wants a whole set of
//! settings (`try-output`, `set-keyboard`, `set-touchpad`, `set-mouse`),
//! the command asks for what is set now and changes only what it is
//! told, so that one option can be changed by itself.

mod show;
mod socket;

use std::path::{Path, PathBuf};
use std::process::ExitCode;

use clap::{Args, Parser, Subcommand, ValueEnum};
use serde_json::{Map, Value, json};

use socket::{Connection, Error};

#[derive(Parser)]
#[command(version, about = "Ask oriel what there is, and have it do things")]
struct Cli {
    /// The compositor's socket. Without it, ORIEL_SOCKET, or the one for
    /// WAYLAND_DISPLAY under XDG_RUNTIME_DIR.
    #[arg(short, long, global = true, value_name = "PATH")]
    socket: Option<PathBuf>,
    /// Print what oriel answers as it is, one line of JSON, instead of
    /// tables and indented JSON.
    #[arg(short, long, global = true)]
    json: bool,
    #[command(subcommand)]
    command: Command,
}

#[derive(Subcommand)]
enum Command {
    /// The protocol, the compositor's version and backend, and whether
    /// what is only for tests is allowed.
    Hello,
    /// Every window.
    Windows,
    /// Every workspace, in the one row the primary screen shows one of.
    Workspaces,
    /// Every output (screen), the first one first.
    Outputs,
    /// Every layer surface (bars, backgrounds…), from the back.
    Layers,
    /// Keyboard layouts and plugged-in keyboards.
    Keyboards,
    /// Touchpad and mouse settings, and the devices plugged in.
    Pointers,
    /// Whether the session is locked or the screen dark, and the idle time.
    Lock,
    /// Where the pointer is on the desktop.
    Cursor,
    /// Every surface, with what it is, the window or layer it belongs to,
    /// and what is shown of its damage.
    Surfaces {
        /// Only the surfaces of this window.
        #[arg(short, long)]
        window: Option<u64>,
    },
    /// Print what happens, a line of JSON each, until interrupted. The
    /// first lines are what there is now.
    #[command(visible_alias = "subscribe")]
    Events {
        /// Only these events (window, focus, workspace, output, layer, lock…).
        names: Vec<String>,
    },

    /// Show a workspace on the primary output, whichever has the focus.
    Workspace { workspace: usize },
    /// Put another workspace after the others.
    AddWorkspace,
    /// Take the last workspace away; its windows go to the one before it.
    RemoveWorkspace,
    /// Bring a window forward with its workspace and give it the focus.
    Focus { window: u64 },
    /// Give the focus to the window after the front one.
    Cycle {
        /// To the one at the back instead.
        #[arg(short, long)]
        backwards: bool,
    },
    /// Move a window (the focused one unless given) to a workspace.
    #[command(name = "move-to", visible_alias = "move-to-workspace")]
    MoveTo {
        workspace: usize,
        window: Option<u64>,
        /// Stay where we are instead of following the window.
        #[arg(long)]
        stay: bool,
    },
    /// Ask a window (the focused one unless given) to close.
    Close { window: Option<u64> },
    /// Put a window (the focused one unless given) in a mode.
    #[command(visible_alias = "set-mode")]
    Mode { mode: Mode, window: Option<u64> },
    /// Minimize a window (the focused one unless given).
    Minimize { window: Option<u64> },

    /// End the compositor, and the session with it.
    Quit,
    /// Turn the screens on or off.
    Screen { state: OnOff },
    /// Seconds without input before the screens go dark: 0 for never,
    /// otherwise 10 to 86400.
    Idle { seconds: u64 },
    /// Keep the screens from locking and going dark while a command runs,
    /// or until interrupted when none is given.
    Inhibit {
        /// Why, for whoever asks the compositor what keeps it awake.
        #[arg(short, long, default_value = "")]
        why: String,
        #[arg(trailing_var_arg = true, allow_hyphen_values = true)]
        command: Vec<String>,
    },
    /// Be told of a shortcut until interrupted: a line of JSON each time
    /// one of its keys goes down or comes up. The last program to ask for
    /// a name, or for a key, has it.
    BindShortcut {
        /// A program, a colon, a name.
        name: String,
        /// Keys as Super+Shift+s: the key by its xkb keysym name, the
        /// modifiers before it; or modifiers by themselves, as Super.
        #[arg(required = true)]
        keys: Vec<String>,
    },
    /// Have Alt+Tab open the task switcher, or leave it to the programs as
    /// it is when oriel starts.
    Switcher { state: OnOff },
    /// Say whether the wallpaper moves: what is behind the cards of a
    /// screen that turns or shows the overview is blurred once and stays
    /// so (off, as it is when oriel starts), or again ten times a second.
    LiveWallpaper { state: OnOff },
    /// Open or close the overview of the focused output, where its
    /// windows are laid out side by side; the other of the two when
    /// neither is given.
    Overview { state: Option<OnOff> },

    /// The colours of what oriel draws itself (title bars, menus,
    /// tooltips, the task switcher). Colours left out are the built-in
    /// dark or light theme's.
    Theme(Theme),
    /// The effects windows and menus come and go with. This is the
    /// whole set: what is left out goes back to its default.
    Effects(Effects),

    /// Outputs: trying settings, keeping or reverting them, focus.
    #[command(subcommand)]
    Output(OutputCommand),
    /// Keyboard layouts.
    #[command(subcommand)]
    Keyboard(KeyboardCommand),
    /// Settings for every touchpad; with none given, what they are now.
    Touchpad(Touchpad),
    /// Settings for every mouse (and trackball, trackpoint…); with none
    /// given, what they are now.
    Mouse(Mouse),
    /// Moving the pointer, its buttons and wheel.
    #[command(subcommand)]
    Pointer(PointerCommand),
    /// Fingers on a touch screen: put down, moved and lifted.
    #[command(subcommand)]
    Touch(TouchCommand),

    /// Have the focused window believe these keys were pressed together,
    /// as ctrl+v; keys are xkb keysym names, in any case.
    Shortcut { keys: String },
    /// Change the text field being typed in, as an input method does.
    EditText(EditText),

    /// Press and release a key, or only press or release it.
    Key {
        /// A name (esc, enter, a, f1…) or an evdev key code.
        key: String,
        #[command(flatten)]
        press: Press,
        /// The number of the keyboard it is pressed on.
        #[arg(short, long)]
        keyboard: Option<u32>,
    },
    /// Press keys in order and release them in reverse, as alt+tab.
    Keys { keys: String },
    /// Type text on a US layout, key by key, as a person would.
    Type {
        text: String,
        /// Milliseconds from one key to the next.
        #[arg(short, long, default_value_t = 80)]
        interval: u64,
        /// Up to how many milliseconds each key is early or late, at random.
        #[arg(long, default_value_t = 0)]
        jitter: u64,
    },
    /// Write what an output shows to a file, a PNG, JPEG or binary PPM
    /// by its extension.
    Screenshot {
        path: PathBuf,
        /// The output; the first one unless given, or the one the
        /// rectangle starts on.
        #[arg(short, long)]
        output: Option<String>,
        /// Only this part of the desktop, as X,Y,W,H in its logical
        /// pixels, as windows' rectangles are; it must lie on one output.
        #[arg(short, long, value_name = "X,Y,W,H", value_parser = rectangle)]
        rect: Option<[i64; 4]>,
        /// Scale it down to its size on the desktop, so that a pixel of
        /// it is a point the pointer can be sent to.
        #[arg(short, long)]
        logical: bool,
    },
    /// Compare what each output shows with drawing it afresh (headless
    /// backend).
    CheckDamage {
        /// Write both pictures next to this path.
        #[arg(long)]
        dump: Option<PathBuf>,
    },

    /// Show where a surface says it changed, or every surface (those to
    /// come too) when none is given: as damage events (--log), or tinted
    /// on the screen for a moment (--show). Prints what it gets now.
    DamageHint {
        surface: Option<u64>,
        #[arg(long)]
        log: Option<OnOff>,
        #[arg(long)]
        show: Option<OnOff>,
    },

    /// Send a request written in JSON as it is, as {"do": "hello"}.
    Raw { request: String },

    /// Print completions for a shell. The ones for fish and bash are in
    /// completions/ as well.
    #[command(hide = true)]
    Completions { shell: clap_complete::Shell },
    /// Print the windows, workspaces, outputs, keyboards or surfaces there are now,
    /// one a line with a description after a tab, for completions.
    #[command(hide = true)]
    CompleteNames { kind: Names },
}

#[derive(Clone, Copy, ValueEnum)]
enum Names {
    Windows,
    Workspaces,
    Outputs,
    Keyboards,
    Surfaces,
}

#[derive(Clone, Copy, ValueEnum)]
enum Mode {
    Normal,
    Maximized,
    Fullscreen,
    LeftHalf,
    RightHalf,
}

#[derive(Clone, Copy, ValueEnum)]
enum OnOff {
    On,
    Off,
}

/// Whether a key or a button is pressed, released, or both in turn.
#[derive(Args)]
#[group(multiple = false)]
struct Press {
    /// Only press it.
    #[arg(long)]
    down: bool,
    /// Only release it.
    #[arg(long)]
    up: bool,
}

impl Press {
    /// Whether it is pressed, for each request to be made.
    fn steps(&self) -> &'static [bool] {
        match (self.down, self.up) {
            (true, _) => &[true],
            (_, true) => &[false],
            _ => &[true, false],
        }
    }
}

#[derive(Args)]
struct Theme {
    /// Light text on dark.
    #[arg(long, required_unless_present = "light", conflicts_with = "light")]
    dark: bool,
    /// Dark text on light.
    #[arg(long)]
    light: bool,
    /// Behind the windows.
    #[arg(long, value_name = "#RRGGBB")]
    background: Option<String>,
    /// Menus, tooltips, the task switcher.
    #[arg(long, value_name = "#RRGGBB")]
    surface: Option<String>,
    #[arg(long, value_name = "#RRGGBB")]
    text: Option<String>,
    #[arg(long, value_name = "#RRGGBB")]
    text_dim: Option<String>,
    #[arg(long, value_name = "#RRGGBB")]
    text_faint: Option<String>,
    /// What is chosen or switched on.
    #[arg(long, value_name = "#RRGGBB")]
    accent: Option<String>,
    /// Text that can be clicked.
    #[arg(long, value_name = "#RRGGBB")]
    link: Option<String>,
    /// What cannot be undone.
    #[arg(long, value_name = "#RRGGBB")]
    danger: Option<String>,
    /// Title bar and border of the focused window.
    #[arg(long, value_name = "#RRGGBB")]
    frame: Option<String>,
    /// Title bars and borders of the others.
    #[arg(long, value_name = "#RRGGBB")]
    frame_inactive: Option<String>,
}

/// Effect names: jelly, zoom, fade, dissolve, slide-bottom, slide-top,
/// slide-left, slide-right, pop, flip, crt, drop, or none.
#[derive(Args)]
struct Effects {
    /// Milliseconds windows slide over as they move or resize, 0 to 5000;
    /// the other animations scale with it.
    #[arg(short, long, value_name = "MS")]
    duration: Option<u32>,
    #[arg(long, value_name = "EFFECT")]
    open: Option<String>,
    #[arg(long, value_name = "EFFECT")]
    close: Option<String>,
    #[arg(long, value_name = "EFFECT")]
    minimize: Option<String>,
    #[arg(long, value_name = "EFFECT")]
    restore: Option<String>,
    #[arg(long, value_name = "EFFECT")]
    menu: Option<String>,
}

#[derive(Subcommand)]
enum OutputCommand {
    /// Try settings on an output for 15 seconds; they go back by
    /// themselves unless kept. What is not given stays as it is.
    Try(TryOutput),
    /// Keep the settings being tried, writing them to the settings file.
    Keep,
    /// Give up the settings being tried.
    Revert,
    /// Give the focus to an output.
    Focus { output: String },
    /// Add an output that shows nothing, and print its name (headless
    /// backend).
    Add {
        width: i32,
        height: i32,
        #[arg(long)]
        scale: Option<f64>,
    },
    /// Remove an output added that way (headless backend).
    Remove { output: String },
}

#[derive(Args)]
struct TryOutput {
    output: String,
    /// Start from nothing decided, instead of from what is decided now.
    #[arg(long)]
    reset: bool,
    /// Scale, 1 to 8 (the closest that can be); "auto" for the backend's.
    #[arg(long, value_parser = number_or_auto)]
    scale: Option<Value>,
    /// Refresh rate in Hz (the closest at this size); "auto" for the
    /// monitor's preferred one.
    #[arg(long, value_parser = number_or_auto)]
    refresh: Option<Value>,
    /// How far the picture is turned clockwise, in degrees, for a
    /// monitor on its side or upside down.
    #[arg(long, value_name = "DEGREES", value_parser = ["0", "90", "180", "270"])]
    rotation: Option<String>,
    #[arg(long)]
    hdr: Option<OnOff>,
    /// How bright plain white is in HDR, in cd/m², 80 to 1000.
    #[arg(long, value_name = "NITS")]
    white: Option<u32>,
    /// Where its top left corner goes, as X,Y; "auto" to the right of
    /// the others.
    #[arg(long, value_name = "X,Y", value_parser = position)]
    position: Option<Value>,
    /// Make it the first output.
    #[arg(long)]
    primary: Option<OnOff>,
    /// Keep the settings at once instead of trying them. Nothing brings
    /// them back by itself if the monitor shows nothing.
    #[arg(long)]
    keep: bool,
}

#[derive(Subcommand)]
enum KeyboardCommand {
    /// Set the layouts of every keyboard, or of one. What is not given
    /// stays as it is; an empty value clears it.
    Set(SetKeyboard),
    /// Every keyboard back to the default layouts, or one back to what
    /// every keyboard has.
    Reset {
        /// The keyboard's device name.
        #[arg(short, long)]
        device: Option<String>,
    },
    /// Turn to another layout: next, prev, or its number from 0.
    Switch {
        to: String,
        /// current (the keyboard in use), all, or a device name.
        #[arg(short, long)]
        device: Option<String>,
    },
    /// Pretend a keyboard was plugged in.
    Add { id: u32, name: String },
    /// Pretend that keyboard was unplugged.
    Remove { id: u32 },
}

#[derive(Args)]
struct SetKeyboard {
    /// Only this keyboard, by device name.
    #[arg(short, long)]
    device: Option<String>,
    /// Start from nothing instead of from what is set now.
    #[arg(long)]
    reset: bool,
    #[arg(long)]
    rules: Option<String>,
    #[arg(long)]
    model: Option<String>,
    /// Layouts with commas between, as us,ru.
    #[arg(short, long)]
    layout: Option<String>,
    /// A variant for each layout, as ,phonetic.
    #[arg(short, long)]
    variant: Option<String>,
    /// xkb options with commas between, as grp:alt_shift_toggle.
    #[arg(short, long)]
    options: Option<String>,
}

#[derive(Clone, Copy, ValueEnum)]
enum Accel {
    Adaptive,
    Flat,
    /// The device's own.
    Auto,
}

#[derive(Clone, Copy, ValueEnum)]
enum Scrolling {
    TwoFinger,
    Edge,
    Auto,
}

#[derive(Clone, Copy, ValueEnum)]
enum Clicking {
    ButtonAreas,
    Clickfinger,
    Auto,
}

#[derive(Clone, Copy, ValueEnum)]
enum SendEvents {
    Enabled,
    Disabled,
    DisabledOnExternalMouse,
}

#[derive(Args)]
struct Touchpad {
    /// Start from the defaults instead of from what is set now.
    #[arg(long)]
    reset: bool,
    /// Tapping clicks: one finger left, two right, three middle.
    #[arg(long)]
    tap: Option<OnOff>,
    /// Tap and keep the finger down to drag.
    #[arg(long)]
    tap_drag: Option<OnOff>,
    /// Content follows the fingers, as on a phone.
    #[arg(long)]
    natural_scroll: Option<OnOff>,
    /// Pointer speed, -1 to 1.
    #[arg(long, allow_negative_numbers = true)]
    speed: Option<f64>,
    #[arg(long)]
    accel: Option<Accel>,
    /// Ignore the touchpad for a moment after typing.
    #[arg(long)]
    disable_while_typing: Option<OnOff>,
    #[arg(long)]
    scroll: Option<Scrolling>,
    /// Which button pressing the whole pad clicks.
    #[arg(long)]
    click: Option<Clicking>,
    #[arg(long)]
    send_events: Option<SendEvents>,
}

#[derive(Args)]
struct Mouse {
    /// Start from the defaults instead of from what is set now.
    #[arg(long)]
    reset: bool,
    /// Pointer speed, -1 to 1.
    #[arg(long, allow_negative_numbers = true)]
    speed: Option<f64>,
    #[arg(long)]
    accel: Option<Accel>,
    /// The wheel scrolls the other way.
    #[arg(long)]
    natural_scroll: Option<OnOff>,
    /// Swap the left and right buttons.
    #[arg(long)]
    left_handed: Option<OnOff>,
}

#[derive(Subcommand)]
enum PointerCommand {
    /// Put the pointer somewhere on the desktop, or take it there over a
    /// while, the way a hand would.
    Move {
        #[arg(allow_negative_numbers = true)]
        x: f64,
        #[arg(allow_negative_numbers = true)]
        y: f64,
        /// Milliseconds to take, up to a minute.
        #[arg(short, long, value_name = "MS")]
        duration: Option<u64>,
    },
    /// Press and release a button, or only press or release it.
    Button {
        #[arg(default_value = "left")]
        button: Button,
        #[command(flatten)]
        press: Press,
    },
    /// Move somewhere and click there.
    Click {
        #[arg(allow_negative_numbers = true)]
        x: f64,
        #[arg(allow_negative_numbers = true)]
        y: f64,
        #[arg(short, long, default_value = "left")]
        button: Button,
        /// Milliseconds the button is held down.
        #[arg(long, value_name = "MS", default_value_t = 80)]
        hold: u64,
    },
    /// Scroll by this many pixels.
    Scroll {
        #[arg(allow_negative_numbers = true)]
        dx: f64,
        #[arg(allow_negative_numbers = true)]
        dy: f64,
    },
}

#[derive(Subcommand)]
enum TouchCommand {
    /// Put a finger down somewhere on the desktop.
    Down {
        #[arg(allow_negative_numbers = true)]
        x: f64,
        #[arg(allow_negative_numbers = true)]
        y: f64,
        #[command(flatten)]
        finger: Finger,
    },
    /// Move a finger that is down to another place.
    Move {
        #[arg(allow_negative_numbers = true)]
        x: f64,
        #[arg(allow_negative_numbers = true)]
        y: f64,
        #[command(flatten)]
        finger: Finger,
    },
    /// Lift a finger.
    Up {
        #[command(flatten)]
        finger: Finger,
    },
}

/// Which finger it is, so that more than one can be down at once.
#[derive(Args)]
struct Finger {
    /// A number that tells this finger from the others.
    #[arg(short, long, default_value_t = 0)]
    finger: i32,
}

#[derive(Clone, Copy, ValueEnum)]
enum Button {
    Left,
    Right,
    Middle,
}

#[derive(Args)]
#[group(required = true, multiple = true)]
struct EditText {
    /// Bytes to delete before the cursor.
    #[arg(long, value_name = "BYTES")]
    delete_before: Option<u32>,
    /// Bytes to delete after the cursor.
    #[arg(long, value_name = "BYTES")]
    delete_after: Option<u32>,
    /// Text to put in for good.
    #[arg(short, long)]
    commit: Option<String>,
    /// Text being composed, with the cursor at its end; empty clears it.
    #[arg(short, long)]
    preedit: Option<String>,
}

fn main() -> ExitCode {
    let cli = Cli::parse();
    match run(cli) {
        Ok(()) => ExitCode::SUCCESS,
        Err(Error::Io(message)) => {
            eprintln!("oriel-ctrl: {message}");
            ExitCode::FAILURE
        }
        Err(Error::Refused { code, message }) => {
            eprintln!("oriel-ctrl: {message} ({code})");
            ExitCode::FAILURE
        }
    }
}

fn run(cli: Cli) -> Result<(), Error> {
    if let Command::Completions { shell } = cli.command {
        print!("{}", completions(shell));
        return Ok(());
    }
    let mut oriel = Connection::open(&socket::path(cli.socket)?)?;
    let json = cli.json;
    // How what is answered is put for people, where not as JSON.
    let mut shown: fn(&Value) = show::answer;
    // Only this part of the answer is shown.
    let mut part = None;
    let request = match cli.command {
        Command::Hello => json!({"do": "hello"}),
        Command::Windows => {
            shown = show::windows;
            json!({"do": "windows"})
        }
        Command::Workspaces => {
            shown = show::workspaces;
            json!({"do": "workspaces"})
        }
        Command::Outputs => {
            shown = show::outputs;
            json!({"do": "outputs"})
        }
        Command::Layers => {
            shown = show::layers;
            json!({"do": "layers"})
        }
        Command::Keyboards => json!({"do": "keyboards"}),
        Command::Pointers => json!({"do": "pointers"}),
        Command::Lock => json!({"do": "lock"}),
        Command::Cursor => json!({"do": "cursor"}),
        Command::Surfaces { window } => {
            shown = show::surfaces;
            with_window(json!({"do": "surfaces"}), window)
        }
        Command::Events { names } => return events(&mut oriel, &names),
        Command::Inhibit { why, command } => return inhibit(&mut oriel, why, &command),
        Command::BindShortcut { name, keys } => return bind_shortcut(&mut oriel, &name, &keys),

        Command::Workspace { workspace } => json!({"do": "workspace", "workspace": workspace}),
        Command::AddWorkspace => json!({"do": "add-workspace"}),
        Command::RemoveWorkspace => json!({"do": "remove-workspace"}),
        Command::Focus { window } => json!({"do": "focus-window", "window": window}),
        Command::Cycle { backwards } => json!({"do": "cycle", "backwards": backwards}),
        Command::MoveTo {
            workspace,
            window,
            stay,
        } => with_window(
            json!({"do": "move-to-workspace", "workspace": workspace, "follow": !stay}),
            window,
        ),
        Command::Close { window } => with_window(json!({"do": "close"}), window),
        Command::Mode { mode, window } => {
            with_window(json!({"do": "set-mode", "mode": name(mode)}), window)
        }
        Command::Minimize { window } => with_window(json!({"do": "minimize"}), window),

        Command::Quit => json!({"do": "quit"}),
        Command::Screen { state } => json!({"do": "screen", "on": on(state)}),
        Command::Idle { seconds } => json!({"do": "idle", "seconds": seconds}),
        Command::Switcher { state } => json!({"do": "switcher", "on": on(state)}),
        Command::LiveWallpaper { state } => json!({"do": "live-wallpaper", "on": on(state)}),
        Command::Overview { state } => json!({"do": "overview", "on": state.map(on)}),
        Command::Theme(theme) => json!({"do": "theme", "theme": theme.json()}),
        Command::Effects(effects) => json!({"do": "effects", "effects": effects.json()}),

        Command::Output(command) => output(&mut oriel, command)?,
        Command::Keyboard(command) => keyboard(&mut oriel, command)?,
        Command::Touchpad(touchpad) => match touchpad.changes() {
            None => {
                part = Some("touchpad");
                json!({"do": "pointers"})
            }
            Some(changes) => {
                let now = settings(&mut oriel, touchpad.reset, "pointers", "touchpad")?;
                json!({"do": "set-touchpad", "touchpad": merge(now, changes)})
            }
        },
        Command::Mouse(mouse) => match mouse.changes() {
            None => {
                part = Some("mouse");
                json!({"do": "pointers"})
            }
            Some(changes) => {
                let now = settings(&mut oriel, mouse.reset, "pointers", "mouse")?;
                json!({"do": "set-mouse", "mouse": merge(now, changes)})
            }
        },
        Command::Pointer(command) => {
            match command {
                PointerCommand::Button { button, press } => {
                    for pressed in press.steps() {
                        oriel.ask(json!({"do": "pointer-button", "button": name(button), "pressed": pressed}))?;
                    }
                    return Ok(());
                }
                command => pointer(command),
            }
        }
        Command::Touch(command) => touch(command),

        Command::Shortcut { keys } => json!({"do": "send-shortcut", "keys": keys}),
        Command::EditText(edit) => {
            let mut request = json!({"do": "edit-text"});
            if edit.delete_before.is_some() || edit.delete_after.is_some() {
                request["delete"] = json!([
                    edit.delete_before.unwrap_or(0),
                    edit.delete_after.unwrap_or(0)
                ]);
            }
            put(&mut request, "commit", edit.commit);
            put(&mut request, "preedit", edit.preedit);
            request
        }

        Command::Key {
            key,
            press,
            keyboard,
        } => {
            for pressed in press.steps() {
                let mut request = json!({"do": "key", "key": key, "pressed": pressed});
                put(&mut request, "keyboard", keyboard);
                oriel.ask(request)?;
            }
            return Ok(());
        }
        Command::Keys { keys } => json!({"do": "keys", "keys": keys}),
        Command::Type {
            text,
            interval,
            jitter,
        } => {
            json!({"do": "type", "text": text, "interval": interval, "jitter": jitter})
        }
        Command::Screenshot {
            path,
            output,
            rect,
            logical,
        } => return screenshot(&mut oriel, &path, output, rect, logical),
        Command::CheckDamage { dump } => {
            let mut request = json!({"do": "check-damage"});
            if let Some(dump) = dump {
                request["dump"] = absolute(&dump)?.into();
            }
            request
        }

        Command::DamageHint { surface, log, show } => {
            let mut request = json!({"do": "damage-hint"});
            put(&mut request, "surface", surface);
            put(&mut request, "log", log.map(on));
            put(&mut request, "show", show.map(on));
            request
        }

        Command::Raw { request } => serde_json::from_str(&request)
            .map_err(|error| Error::Io(format!("the request is not JSON: {error}")))?,
        Command::Completions { .. } => unreachable!("printed before connecting"),
        Command::CompleteNames { kind } => return names(&mut oriel, kind),
    };
    let mut answer = oriel.ask(request)?;
    if let Some(part) = part {
        answer = answer[part].take();
    }
    match json {
        true if !answer.is_null() => println!("{answer}"),
        true => {}
        false => shown(&answer),
    }
    Ok(())
}

/// What has a shell complete what is typed after `oriel-ctrl`: what clap
/// makes of the command line, with what it leaves out after it.
fn completions(shell: clap_complete::Shell) -> String {
    use clap::CommandFactory;
    use clap_complete::Shell;
    let mut out = Vec::new();
    clap_complete::generate(shell, &mut Cli::command(), "oriel-ctrl", &mut out);
    let made = String::from_utf8(out).expect("completions are text");
    // clap_complete 4.6 offers hidden subcommands all the same; these two
    // are for the completions themselves.
    let made = made
        .replace(" completions complete-names", "")
        .lines()
        .filter(|line| {
            !line.contains(r#"-a "completions""#) && !line.contains(r#"-a "complete-names""#)
        })
        .map(|line| format!("{line}\n"))
        .collect::<String>();
    match shell {
        // It also names the cases for subcommands of a program with a
        // hyphen in its name differently from what it looks for, so that
        // nothing after the first word would be completed.
        Shell::Bash => {
            made.replace("oriel__subcmd__ctrl", "oriel__ctrl")
                + include_str!("completions/extra.bash")
        }
        Shell::Fish => made + include_str!("completions/extra.fish"),
        _ => made,
    }
}

/// The windows, workspaces, outputs, keyboards or surfaces there are now, a line
/// each: what is typed, a tab, and what it is.
fn names(oriel: &mut Connection, kind: Names) -> Result<(), Error> {
    let (request, list) = match kind {
        Names::Windows => ("windows", ""),
        Names::Workspaces => ("workspaces", ""),
        Names::Outputs => ("outputs", "outputs"),
        Names::Keyboards => ("keyboards", "devices"),
        Names::Surfaces => ("surfaces", ""),
    };
    let answer = oriel.ask(json!({"do": request}))?;
    let items = match list {
        "" => &answer,
        list => &answer[list],
    };
    let text = |value: &Value| {
        value
            .as_str()
            .unwrap_or_default()
            .replace(['\t', '\n'], " ")
    };
    for (index, item) in items.as_array().into_iter().flatten().enumerate() {
        match kind {
            Names::Windows => {
                println!(
                    "{}\t{}: {}",
                    item["id"],
                    text(&item["app"]),
                    text(&item["title"])
                )
            }
            Names::Workspaces => match item["output"].as_str() {
                Some(output) => println!("{index}\ton {output}, {} windows", item["windows"]),
                None => println!("{index}\t{} windows", item["windows"]),
            },
            Names::Outputs => println!("{}\t{}", text(&item["name"]), text(&item["description"])),
            Names::Keyboards => println!("{}\tkeyboard", text(&item["name"])),
            Names::Surfaces => match (item["window"].as_u64(), item["layer"].as_str()) {
                (Some(window), _) => {
                    println!("{}\t{} of window {window}", item["id"], text(&item["role"]))
                }
                (_, Some(layer)) => println!(
                    "{}\t{} {}",
                    item["id"],
                    text(&item["role"]),
                    text(&Value::from(layer))
                ),
                _ => println!("{}\t{}", item["id"], text(&item["role"])),
            },
        }
    }
    Ok(())
}

fn events(oriel: &mut Connection, names: &[String]) -> Result<(), Error> {
    oriel.send(json!({"do": "subscribe"}))?;
    loop {
        let event = oriel.line()?;
        // What there is when subscribing may be told before the answer.
        if let Some(answer) = socket::answer(event.clone()) {
            answer?;
            continue;
        }
        let name = event["event"].as_str().unwrap_or_default();
        if names.is_empty() || names.iter().any(|wanted| wanted == name) {
            // What reads them may have had enough, as `head` does.
            use std::io::Write;
            if writeln!(std::io::stdout(), "{event}").is_err() {
                return Ok(());
            }
        }
    }
}

/// Asks for a shortcut and says when its keys go down and come up, for
/// as long as the connection is there.
fn bind_shortcut(oriel: &mut Connection, name: &str, keys: &[String]) -> Result<(), Error> {
    oriel.send(json!({"do": "bind-shortcut", "shortcut": name, "keys": keys}))?;
    loop {
        let event = oriel.line()?;
        // Asking for one listens to what happens, which is told first.
        if let Some(answer) = socket::answer(event.clone()) {
            answer?;
            continue;
        }
        if event["event"] == "shortcut" {
            use std::io::Write;
            if writeln!(std::io::stdout(), "{event}").is_err() {
                return Ok(());
            }
        }
    }
}

/// Keeps the screens awake for as long as the connection is there: while
/// the command runs, or until this is interrupted.
fn inhibit(oriel: &mut Connection, why: String, command: &[String]) -> Result<(), Error> {
    let who = command.first().map_or("oriel-ctrl", String::as_str);
    oriel.ask(json!({"do": "inhibit", "who": who, "why": why}))?;
    let Some((program, args)) = command.split_first() else {
        // Until oriel is gone.
        loop {
            oriel.line()?;
        }
    };
    let status = std::process::Command::new(program)
        .args(args)
        .status()
        .map_err(|error| Error::Io(format!("{program}: {error}")))?;
    match status.success() {
        true => Ok(()),
        false => Err(Error::Io(format!("{program}: {status}"))),
    }
}

fn output(oriel: &mut Connection, command: OutputCommand) -> Result<Value, Error> {
    Ok(match command {
        OutputCommand::Try(settings) => {
            let mut now = Value::Object(Map::new());
            if !settings.reset {
                let outputs = oriel.ask(json!({"do": "outputs"}))?;
                let found = outputs["outputs"]
                    .as_array()
                    .into_iter()
                    .flatten()
                    .find(|output| output["name"] == settings.output.as_str());
                match found {
                    Some(output) => now = output["decided"].clone(),
                    None => {
                        return Err(Error::Refused {
                            code: "not-found".into(),
                            message: format!("there is no output {}", settings.output),
                        });
                    }
                }
            }
            let mut changes = json!({});
            put(&mut changes, "scale", settings.scale);
            put(&mut changes, "refresh", settings.refresh);
            // The settings file leaves out a rotation of nought.
            let rotation = settings.rotation.as_deref().map(|degrees| match degrees {
                "0" => Value::Null,
                degrees => json!(degrees.parse::<u16>().expect("one of the values clap allows")),
            });
            put(&mut changes, "rotation", rotation);
            put(&mut changes, "position", settings.position);
            put(&mut changes, "primary", settings.primary.map(on));
            let mut hdr = json!({});
            put(&mut hdr, "enabled", settings.hdr.map(on));
            put(&mut hdr, "white", settings.white);
            if hdr != json!({}) {
                changes["hdr"] = hdr;
            }
            let request = json!({"do": "try-output", "output": settings.output, "settings": merge(now, changes)});
            if !settings.keep {
                return Ok(request);
            }
            oriel.ask(request)?;
            json!({"do": "keep-outputs"})
        }
        OutputCommand::Keep => json!({"do": "keep-outputs"}),
        OutputCommand::Revert => json!({"do": "revert-outputs"}),
        OutputCommand::Focus { output } => json!({"do": "focus-output", "output": output}),
        OutputCommand::Add {
            width,
            height,
            scale,
        } => {
            let mut request = json!({"do": "output-add", "width": width, "height": height});
            put(&mut request, "scale", scale);
            request
        }
        OutputCommand::Remove { output } => json!({"do": "output-remove", "output": output}),
    })
}

fn keyboard(oriel: &mut Connection, command: KeyboardCommand) -> Result<Value, Error> {
    Ok(match command {
        KeyboardCommand::Set(set) => {
            let mut now = json!({});
            if !set.reset {
                let keyboards = oriel.ask(json!({"do": "keyboards"}))?;
                // A keyboard without layouts of its own starts from what
                // every keyboard has.
                now = set
                    .device
                    .as_ref()
                    .and_then(|device| keyboards["own"].get(device))
                    .unwrap_or(&keyboards["all"])
                    .clone();
            }
            let mut changes = json!({});
            put(&mut changes, "rules", set.rules);
            put(&mut changes, "model", set.model);
            put(&mut changes, "layout", set.layout);
            put(&mut changes, "variant", set.variant);
            put(&mut changes, "options", set.options);
            let mut request = json!({"do": "set-keyboard", "layouts": merge(now, changes)});
            put(&mut request, "keyboard", set.device);
            request
        }
        KeyboardCommand::Reset { device } => {
            let mut request = json!({"do": "set-keyboard", "layouts": null});
            put(&mut request, "keyboard", device);
            request
        }
        KeyboardCommand::Switch { to, device } => {
            let to = match to.parse::<u32>() {
                Ok(number) => json!(number),
                Err(_) => json!(to),
            };
            let mut request = json!({"do": "switch-layout", "to": to});
            put(&mut request, "keyboard", device);
            request
        }
        KeyboardCommand::Add { id, name } => json!({"do": "keyboard-add", "id": id, "name": name}),
        KeyboardCommand::Remove { id } => json!({"do": "keyboard-remove", "id": id}),
    })
}

fn pointer(command: PointerCommand) -> Value {
    match command {
        PointerCommand::Move { x, y, duration } => {
            let mut request = json!({"do": "pointer-move", "x": x, "y": y});
            put(&mut request, "duration", duration);
            request
        }
        PointerCommand::Click { x, y, button, hold } => {
            json!({"do": "click", "x": x, "y": y, "button": name(button), "hold": hold})
        }
        PointerCommand::Scroll { dx, dy } => json!({"do": "scroll", "dx": dx, "dy": dy}),
        PointerCommand::Button { .. } => unreachable!("pressed in turn by the caller"),
    }
}

fn touch(command: TouchCommand) -> Value {
    match command {
        TouchCommand::Down { x, y, finger } => {
            json!({"do": "touch-down", "finger": finger.finger, "x": x, "y": y})
        }
        TouchCommand::Move { x, y, finger } => {
            json!({"do": "touch-motion", "finger": finger.finger, "x": x, "y": y})
        }
        TouchCommand::Up { finger } => json!({"do": "touch-up", "finger": finger.finger}),
    }
}

/// What is set now under `key` of what `query` answers, or nothing to
/// start from the defaults.
fn settings(oriel: &mut Connection, reset: bool, query: &str, key: &str) -> Result<Value, Error> {
    match reset {
        true => Ok(json!({})),
        false => Ok(oriel.ask(json!({"do": query}))?[key].take()),
    }
}

impl Theme {
    fn json(self) -> Value {
        let mut theme = json!({"dark": self.dark});
        put(&mut theme, "background", self.background);
        put(&mut theme, "surface", self.surface);
        put(&mut theme, "text", self.text);
        put(&mut theme, "textDim", self.text_dim);
        put(&mut theme, "textFaint", self.text_faint);
        put(&mut theme, "accent", self.accent);
        put(&mut theme, "link", self.link);
        put(&mut theme, "danger", self.danger);
        put(&mut theme, "frame", self.frame);
        put(&mut theme, "frameInactive", self.frame_inactive);
        theme
    }
}

impl Effects {
    fn json(self) -> Value {
        let mut effects = json!({});
        put(&mut effects, "durationMs", self.duration);
        put(&mut effects, "open", self.open);
        put(&mut effects, "close", self.close);
        put(&mut effects, "minimize", self.minimize);
        put(&mut effects, "restore", self.restore);
        put(&mut effects, "menu", self.menu);
        effects
    }
}

impl Touchpad {
    /// What is to change, or nothing when nothing is.
    fn changes(&self) -> Option<Value> {
        let mut changes = json!({});
        put(&mut changes, "tap", self.tap.map(on));
        put(&mut changes, "tap_drag", self.tap_drag.map(on));
        put(&mut changes, "natural_scroll", self.natural_scroll.map(on));
        put(&mut changes, "speed", self.speed);
        put(&mut changes, "accel", self.accel.map(auto));
        put(
            &mut changes,
            "disable_while_typing",
            self.disable_while_typing.map(on),
        );
        put(&mut changes, "scroll", self.scroll.map(auto));
        put(&mut changes, "click", self.click.map(auto));
        put(&mut changes, "send_events", self.send_events.map(name));
        (changes != json!({}) || self.reset).then_some(changes)
    }
}

impl Mouse {
    fn changes(&self) -> Option<Value> {
        let mut changes = json!({});
        put(&mut changes, "speed", self.speed);
        put(&mut changes, "accel", self.accel.map(auto));
        put(&mut changes, "natural_scroll", self.natural_scroll.map(on));
        put(&mut changes, "left_handed", self.left_handed.map(on));
        (changes != json!({}) || self.reset).then_some(changes)
    }
}

/// `request` with the window it is about, where one is given; oriel
/// takes the focused one otherwise.
fn with_window(mut request: Value, window: Option<u64>) -> Value {
    put(&mut request, "window", window);
    request
}

/// Puts a value under `key` when there is one. Among changes, `null`
/// means that what is set is to go: `merge` takes it out.
fn put(object: &mut Value, key: &str, value: Option<impl Into<Value>>) {
    if let Some(value) = value {
        object[key] = value.into();
    }
}

/// What is set now with the changes on top, one level down into objects;
/// a change of `null` takes the setting out.
fn merge(mut now: Value, changes: Value) -> Value {
    if !now.is_object() {
        now = json!({});
    }
    let Value::Object(changes) = changes else {
        return now;
    };
    let object = now.as_object_mut().expect("made an object above");
    for (key, change) in changes {
        match (object.get_mut(&key), change) {
            (_, Value::Null) => {
                object.remove(&key);
            }
            (Some(Value::Object(there)), Value::Object(change)) => there.extend(change),
            (_, change) => {
                object.insert(key, change);
            }
        }
    }
    now
}

/// The name oriel has for a choice, which is the one on the command line.
fn name(value: impl ValueEnum) -> String {
    value
        .to_possible_value()
        .expect("no choice is hidden")
        .get_name()
        .to_string()
}

fn on(value: OnOff) -> bool {
    matches!(value, OnOff::On)
}

/// A choice by name, or `null` for `auto`, which leaves it to the device.
fn auto(value: impl ValueEnum) -> Value {
    match name(value).as_str() {
        "auto" => Value::Null,
        name => name.into(),
    }
}

/// Has oriel write what an output shows, as a binary PPM of the raw
/// pixels; any other format, a part of it, or the picture scaled down to
/// the output's logical size, is made here from one written beside the
/// file, which is then taken away.
fn screenshot(
    oriel: &mut Connection,
    path: &Path,
    output: Option<String>,
    rect: Option<[i64; 4]>,
    logical: bool,
) -> Result<(), Error> {
    let failed = |error: image::ImageError| Error::Io(format!("{}: {error}", path.display()));
    let format = image::ImageFormat::from_path(path).map_err(failed)?;
    if !format.writing_enabled() {
        let name = format.extensions_str()[0];
        return Err(Error::Io(format!(
            "{}: cannot write {name}; write png, jpg or ppm",
            path.display()
        )));
    }
    // Where the output is on the desktop, when the picture is cut or
    // scaled by it: the one named, or else the one the rectangle starts
    // on, or else the first.
    let (output, place) = match (rect, logical) {
        (None, false) => (output, None),
        _ => {
            let outputs = oriel.ask(json!({"do": "outputs"}))?;
            let place_of = |each: &Value| -> [i64; 4] {
                std::array::from_fn(|i| each["rect"][i].as_i64().unwrap_or(0))
            };
            let found = outputs["outputs"]
                .as_array()
                .into_iter()
                .flatten()
                .find(|each| {
                    let [ox, oy, ow, oh] = place_of(each);
                    match (&output, rect) {
                        (Some(name), _) => each["name"] == *name,
                        (None, Some([x, y, ..])) => {
                            ox <= x && x < ox + ow && oy <= y && y < oy + oh
                        }
                        (None, None) => true,
                    }
                });
            let found = found.ok_or_else(|| Error::Refused {
                code: "not-found".into(),
                message: match (&output, rect) {
                    (None, Some([x, y, ..])) => format!("there is no output at {x},{y}"),
                    _ => "there is no such output".into(),
                },
            })?;
            let name = found["name"].as_str().unwrap_or_default().to_string();
            let [ox, oy, ow, oh] = place_of(found);
            if let Some([x, y, w, h]) = rect
                && (x < ox || y < oy || x + w > ox + ow || y + h > oy + oh)
            {
                return Err(Error::Io(format!("{x},{y},{w},{h} is not all on {name}")));
            }
            (Some(name), Some([ox, oy, ow, oh]))
        }
    };
    let raw = match (format, place) {
        (image::ImageFormat::Pnm, None) => path.to_path_buf(),
        _ => path.with_extension(format!("{}.ppm", std::process::id())),
    };
    let mut request = json!({"do": "screenshot", "path": absolute(&raw)?});
    put(&mut request, "output", output);
    let asked = oriel.ask(request);
    if raw == path {
        return asked.map(drop);
    }
    let encoded = asked.and_then(|_| {
        let mut image = image::open(&raw).map_err(failed)?;
        if let Some([ox, oy, ow, oh]) = place {
            let [x, y, w, h] = rect.unwrap_or([ox, oy, ow, oh]);
            if rect.is_some() {
                // From the desktop's logical pixels to the picture's.
                let scale = image.width() as f64 / ow as f64;
                let at = |n: i64| (n as f64 * scale).round() as u32;
                let (left, top) = (at(x - ox), at(y - oy));
                let (right, bottom) = (at(x - ox + w), at(y - oy + h));
                image = image.crop_imm(left, top, right - left, bottom - top);
            }
            if logical {
                let filter = image::imageops::FilterType::Triangle;
                image = image.resize_exact(w as u32, h as u32, filter);
            }
        }
        match format {
            // What image writes by itself for PNM is a PAM; this keeps
            // it the binary PPM oriel writes.
            image::ImageFormat::Pnm => {
                use image::codecs::pnm::{PnmEncoder, PnmSubtype, SampleEncoding};
                let file = std::fs::File::create(path)?;
                let subtype = PnmSubtype::Pixmap(SampleEncoding::Binary);
                let encoder = PnmEncoder::new(std::io::BufWriter::new(file)).with_subtype(subtype);
                image.to_rgb8().write_with_encoder(encoder).map_err(failed)
            }
            _ => image.save_with_format(path, format).map_err(failed),
        }
    });
    let _ = std::fs::remove_file(&raw);
    encoded
}

/// A rectangle as X,Y,W,H, with some width and height.
fn rectangle(text: &str) -> Result<[i64; 4], String> {
    let numbers: Vec<i64> = text
        .split(',')
        .map(|each| each.trim().parse())
        .collect::<Result<_, _>>()
        .map_err(|_| format!("`{text}` is not X,Y,W,H"))?;
    match numbers[..] {
        [x, y, w, h] if w > 0 && h > 0 => Ok([x, y, w, h]),
        [_, _, _, _] => Err("the width and height must be more than 0".into()),
        _ => Err(format!("`{text}` is not X,Y,W,H")),
    }
}

/// oriel writes files from its own working directory, so a path is
/// made whole here.
fn absolute(path: &Path) -> Result<String, Error> {
    Ok(std::path::absolute(path)?.to_string_lossy().into_owned())
}

fn number_or_auto(text: &str) -> Result<Value, String> {
    if text == "auto" {
        return Ok(Value::Null);
    }
    let number: f64 = text
        .parse()
        .map_err(|_| format!("`{text}` is neither a number nor auto"))?;
    Ok(match text.parse::<u64>() {
        Ok(whole) => json!(whole),
        Err(_) => json!(number),
    })
}

fn position(text: &str) -> Result<Value, String> {
    if text == "auto" {
        return Ok(Value::Null);
    }
    let numbers = numbers(text, 2)?;
    Ok(json!([numbers[0] as i32, numbers[1] as i32]))
}

/// So many numbers with commas between.
fn numbers(text: &str, count: usize) -> Result<Vec<f64>, String> {
    let numbers: Vec<f64> = text
        .split(',')
        .map(|part| part.trim().parse::<f64>())
        .collect::<Result<_, _>>()
        .map_err(|_| format!("`{text}` is not {count} numbers with commas between"))?;
    match numbers.len() == count {
        true => Ok(numbers),
        false => Err(format!(
            "`{text}` is not {count} numbers with commas between"
        )),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn arguments_hang_together() {
        use clap::CommandFactory;
        Cli::command().debug_assert();
    }

    /// Regenerate with `cargo run -- completions fish > completions/oriel-ctrl.fish`
    /// (and bash) when this fails.
    #[test]
    fn completions_are_up_to_date() {
        use clap_complete::Shell;
        let here = env!("CARGO_MANIFEST_DIR");
        for (shell, file) in [
            (Shell::Fish, "oriel-ctrl.fish"),
            (Shell::Bash, "oriel-ctrl.bash"),
        ] {
            let kept = std::fs::read_to_string(format!("{here}/completions/{file}")).unwrap();
            assert!(
                kept == completions(shell),
                "completions/{file} is out of date"
            );
        }
    }

    #[test]
    fn changes_go_on_top_of_what_is_set() {
        let now = json!({"scale": 2, "hdr": {"enabled": true, "white": 203}, "position": [0, 0]});
        let changes = json!({"scale": null, "hdr": {"white": 300}, "refresh": 144});
        assert_eq!(
            merge(now, changes),
            json!({"hdr": {"enabled": true, "white": 300}, "position": [0, 0], "refresh": 144})
        );
    }
}
