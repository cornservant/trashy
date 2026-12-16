use std::fmt;

use nanocolor::Colorize;

pub fn err_display(s: impl fmt::Display) {
    eprintln!("{} {s}", "error:".red().bold());
}
