//! The connection to oriel's own socket: where it is, and asking over it.
//!
//! What is said is lines of JSON. A request is one line, with what it
//! asks for under `do`; its answer is one line, with what it comes to
//! under `ok` or what went wrong under `err`. After `subscribe` the
//! connection is also told what happens, a line for each thing.

use std::io::{self, BufRead, BufReader, Write};
use std::os::unix::net::UnixStream;
use std::path::PathBuf;

use serde_json::Value;

/// What went wrong: the socket could not be talked to, or oriel said no.
pub enum Error {
    Io(String),
    /// oriel's answer under `err`: a `code` for programs and a
    /// `message` for people.
    Refused {
        code: String,
        message: String,
    },
}

impl From<io::Error> for Error {
    fn from(error: io::Error) -> Self {
        Error::Io(error.to_string())
    }
}

/// Where the socket is: where it is said to be, then `ORIEL_SOCKET`,
/// which programs oriel starts are given, then where oriel puts it for
/// the display in `WAYLAND_DISPLAY`.
pub fn path(said: Option<PathBuf>) -> Result<PathBuf, Error> {
    if let Some(path) = said.or_else(|| std::env::var_os("ORIEL_SOCKET").map(PathBuf::from)) {
        return Ok(path);
    }
    let runtime = std::env::var_os("XDG_RUNTIME_DIR");
    let display = std::env::var("WAYLAND_DISPLAY");
    match (runtime, display) {
        (Some(runtime), Ok(display)) if !display.contains('/') => Ok(PathBuf::from(runtime)
            .join("oriel")
            .join(format!("{display}.sock"))),
        _ => Err(Error::Io(
            "no socket: ORIEL_SOCKET is not set, and neither are XDG_RUNTIME_DIR and WAYLAND_DISPLAY"
                .into(),
        )),
    }
}

pub struct Connection {
    reader: BufReader<UnixStream>,
    writer: UnixStream,
}

impl Connection {
    pub fn open(path: &std::path::Path) -> Result<Self, Error> {
        let stream = UnixStream::connect(path)
            .map_err(|error| Error::Io(format!("{}: {error}", path.display())))?;
        Ok(Self {
            reader: BufReader::new(stream.try_clone()?),
            writer: stream,
        })
    }

    /// Asks for something and waits for the answer, giving what is under
    /// `ok`.
    pub fn ask(&mut self, request: Value) -> Result<Value, Error> {
        self.send(request)?;
        loop {
            // What happens is told between answers once subscribed.
            if let Some(answer) = answer(self.line()?) {
                return answer;
            }
        }
    }

    /// Sends a request without waiting for its answer.
    pub fn send(&mut self, request: Value) -> Result<(), Error> {
        let mut line = request.to_string();
        line.push('\n');
        Ok(self.writer.write_all(line.as_bytes())?)
    }

    /// The next line oriel says, read as JSON.
    pub fn line(&mut self) -> Result<Value, Error> {
        let mut line = String::new();
        if self.reader.read_line(&mut line)? == 0 {
            return Err(Error::Io("oriel closed the connection".into()));
        }
        serde_json::from_str(&line)
            .map_err(|error| Error::Io(format!("oriel said what is not JSON: {error}")))
    }
}

/// What a line comes to if it is an answer, rather than something that
/// happened.
pub fn answer(mut line: Value) -> Option<Result<Value, Error>> {
    if line.get("event").is_some() {
        return None;
    }
    if let Some(ok) = line.get_mut("ok") {
        return Some(Ok(ok.take()));
    }
    let err = &line["err"];
    let text = |key: &str| err[key].as_str().unwrap_or_default().to_string();
    Some(Err(Error::Refused {
        code: text("code"),
        message: text("message"),
    }))
}
