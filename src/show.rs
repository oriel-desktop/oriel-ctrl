//! What oriel answers, put for people: lists of windows, workspaces,
//! outputs, layers and surfaces as tables, and anything else as indented
//! JSON.

use serde_json::Value;

/// Prints what a request came to. Nothing is printed for `null`, and a
/// string is printed as it is.
pub fn answer(value: &Value) {
    match value {
        Value::Null => {}
        Value::String(text) => println!("{text}"),
        value => println!("{}", pretty(value)),
    }
}

pub fn pretty(value: &Value) -> String {
    serde_json::to_string_pretty(value).unwrap_or_default()
}

pub fn windows(windows: &Value) {
    let rows = list(windows).map(|window| {
        let mut flags = Vec::new();
        for (key, flag) in [
            ("focused", "focused"),
            ("minimized", "minimized"),
            ("typing", "typing"),
        ] {
            if window[key] == true {
                flags.push(flag);
            }
        }
        vec![
            text(&window["id"]),
            text(&window["workspace"]),
            text(&window["output"]),
            text(&window["mode"]),
            rect(&window["rect"]),
            flags.join(","),
            text(&window["app"]),
            text(&window["title"]),
        ]
    });
    table(
        &[
            "ID", "WS", "OUTPUT", "MODE", "RECT", "STATE", "APP", "TITLE",
        ],
        rows,
    );
}

pub fn workspaces(workspaces: &Value) {
    let rows = list(workspaces).enumerate().map(|(index, workspace)| {
        vec![
            index.to_string(),
            text(&workspace["output"]),
            text(&workspace["windows"]),
            text(&workspace["front"]),
        ]
    });
    table(&["WS", "OUTPUT", "WINDOWS", "FRONT"], rows);
}

pub fn outputs(outputs: &Value) {
    let rows = list(&outputs["outputs"]).map(|output| {
        let pixels = &output["pixels"];
        let mut flags = Vec::new();
        if output["focused"] == true {
            flags.push("focused");
        }
        match (&output["hdr"]["enabled"], &output["hdr"]["available"]) {
            (Value::Bool(true), _) => flags.push("hdr"),
            (_, Value::Bool(true)) => flags.push("hdr-capable"),
            _ => {}
        }
        if output["tearing"] == true {
            flags.push("tearing");
        }
        let rotation = output["rotation"].as_u64().unwrap_or(0);
        let rotated = format!("rotated-{rotation}");
        if rotation != 0 {
            flags.push(&rotated);
        }
        vec![
            text(&output["name"]),
            rect(&output["rect"]),
            format!(
                "{}x{}@{}",
                text(&pixels[0]),
                text(&pixels[1]),
                text(&output["refresh"])
            ),
            text(&output["scale"]),
            text(&output["workspace"]),
            flags.join(","),
            text(&output["description"]),
        ]
    });
    table(
        &[
            "NAME",
            "RECT",
            "MODE",
            "SCALE",
            "WS",
            "STATE",
            "DESCRIPTION",
        ],
        rows,
    );
    if let Some(seconds) = outputs["trying"].as_u64() {
        println!("\ntrying settings: reverted in {seconds}s unless kept (oriel-ctrl output keep)");
    }
}

pub fn layers(layers: &Value) {
    let rows = list(layers).map(|layer| {
        vec![
            text(&layer["layer"]),
            text(&layer["namespace"]),
            text(&layer["output"]),
            rect(&layer["rect"]),
            if layer["mapped"] == true { "yes" } else { "no" }.to_string(),
            text(&layer["pid"]),
        ]
    });
    table(
        &["LAYER", "NAMESPACE", "OUTPUT", "RECT", "MAPPED", "PID"],
        rows,
    );
}

pub fn surfaces(surfaces: &Value) {
    let rows = list(surfaces).map(|surface| {
        let size = &surface["size"];
        let mut hint = Vec::new();
        for key in ["log", "show"] {
            if surface["hint"][key] == true {
                hint.push(key);
            }
        }
        vec![
            text(&surface["id"]),
            text(&surface["role"]),
            text(&surface["parent"]),
            text(&surface["window"]),
            text(&surface["layer"]),
            format!("{}x{}", text(&size[0]), text(&size[1])),
            rect(&surface["rect"]),
            hint.join(","),
            text(&surface["pid"]),
        ]
    });
    table(
        &[
            "ID", "ROLE", "PARENT", "WINDOW", "LAYER", "SIZE", "RECT", "HINT", "PID",
        ],
        rows,
    );
}

fn list(value: &Value) -> impl Iterator<Item = &Value> {
    value.as_array().into_iter().flatten()
}

/// A value in a cell: strings without quotes, `-` for what is not there.
fn text(value: &Value) -> String {
    match value {
        Value::Null => "-".into(),
        Value::String(text) => text.clone(),
        value => value.to_string(),
    }
}

/// `[x, y, width, height]` as `widthxheight+x+y`, the way X geometry is.
fn rect(value: &Value) -> String {
    match value.as_array().map(Vec::as_slice) {
        Some([x, y, width, height]) => format!("{width}x{height}+{x}+{y}"),
        _ => "-".into(),
    }
}

/// Columns as wide as what is in them, the last left as long as it is.
fn table(head: &[&str], rows: impl Iterator<Item = Vec<String>>) {
    let rows: Vec<Vec<String>> =
        std::iter::once(head.iter().map(|cell| cell.to_string()).collect())
            .chain(rows)
            .collect();
    let mut widths = vec![0; head.len()];
    for row in &rows {
        for (width, cell) in widths.iter_mut().zip(row) {
            *width = (*width).max(cell.chars().count());
        }
    }
    for row in &rows {
        let mut line = String::new();
        for (index, cell) in row.iter().enumerate() {
            if index + 1 == row.len() {
                line.push_str(cell);
            } else {
                let pad = widths[index] - cell.chars().count();
                line.push_str(cell);
                line.extend(std::iter::repeat_n(' ', pad + 2));
            }
        }
        println!("{}", line.trim_end());
    }
}
