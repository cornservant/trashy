use std::{ffi::OsStr, io};

use crate::app;
use anyhow::Result;
use clap::{
    builder::{PossibleValue, TypedValueParser},
    error::{ContextKind, ContextValue, ErrorKind},
    Command, CommandFactory, Error, Parser, ValueEnum,
};
use clap_complete::Generator;
use clap_complete_nushell::Nushell;

#[derive(Clone, Copy, Debug)]
pub enum Shell {
    BuiltIn(clap_complete::Shell),
    Nushell,
}

#[derive(Clone)]
struct ShellValueParser;

impl TypedValueParser for ShellValueParser {
    type Value = Shell;

    fn parse_ref(
        &self,
        cmd: &Command,
        arg: Option<&clap::Arg>,
        value: &OsStr,
    ) -> Result<Self::Value, Error> {
        let s = value.to_str().ok_or_else(|| {
            let mut err = Error::new(ErrorKind::InvalidUtf8).with_cmd(cmd);
            if let Some(arg) = arg {
                err.insert(ContextKind::InvalidArg, ContextValue::String(arg.to_string()));
            }
            err
        })?;

        if s.eq_ignore_ascii_case("nushell") || s.eq_ignore_ascii_case("nu") {
            return Ok(Shell::Nushell);
        }

        if let Ok(builtin) = clap_complete::Shell::from_str(s, true) {
            return Ok(Shell::BuiltIn(builtin));
        }

        let mut err = Error::new(ErrorKind::InvalidValue).with_cmd(cmd);
        if let Some(arg) = arg {
            err.insert(ContextKind::InvalidArg, ContextValue::String(arg.to_string()));
        }
        err.insert(ContextKind::InvalidValue, ContextValue::String(s.to_owned()));
        err.insert(
            ContextKind::ValidValue,
            ContextValue::Strings(Self::possible_shell_names(self)),
        );
        Err(err)
    }

    fn possible_values(&self) -> Option<Box<dyn Iterator<Item = PossibleValue> + '_>> {
        Some(Box::new(
            clap_complete::Shell::value_variants()
                .iter()
                .filter_map(|v| v.to_possible_value())
                .chain(std::iter::once(PossibleValue::new("nushell").aliases(["nu"]))),
        ))
    }
}

impl ShellValueParser {
    fn possible_shell_names(&self) -> Vec<String> {
        self.possible_values().into_iter().flatten().map(|pv| pv.get_name().to_owned()).collect()
    }
}

#[derive(Debug, Parser)]
pub struct Args {
    /// shell to generate completions for
    #[arg(value_parser = ShellValueParser)]
    pub shell: Shell,
}

impl Generator for Shell {
    fn file_name(&self, name: &str) -> String {
        match self {
            Shell::BuiltIn(shell) => shell.file_name(name),
            Shell::Nushell => Nushell.file_name(name),
        }
    }

    fn generate(&self, cmd: &Command, buf: &mut dyn io::prelude::Write) {
        match self {
            Shell::BuiltIn(shell) => shell.generate(cmd, buf),
            Shell::Nushell => Nushell.generate(cmd, buf),
        }
    }
}

impl Args {
    pub fn run(&self) -> Result<()> {
        clap_complete::generate(self.shell, &mut app::Args::command(), "trashy", &mut io::stdout());
        Ok(())
    }
}
