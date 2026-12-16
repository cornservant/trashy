{
  rustPlatform,
  stdenv,
  lib,
  installShellFiles,
}:
rustPlatform.buildRustPackage {
  pname = "trashy";
  version = "2.1.0";

  src = lib.fileset.toSource {
    root = ./..;
    fileset = lib.fileset.unions [
      ../src
      ../Cargo.toml
      ../Cargo.lock
    ];
  };

  nativeBuildInputs = [ installShellFiles ];

  cargoHash = "sha256-T4JvuBbrcqiV6SZvJZ0bjbAmmOHgdyCL9IZDy+IqWGg=";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd trash \
      --bash <($out/bin/trash completions bash) \
      --fish <($out/bin/trash completions fish) \
      --zsh <($out/bin/trash completions zsh) \
      --nushell <($out/bin/trash completions nushell) \

    installManPage --name trashy.1 <($out/bin/trashy manpage)
  '';

  meta = with lib; {
    description = "Simple, fast, and featureful alternative to rm and trash-cli";
    homepage = "https://github.com/cornservant/trashy";
    license = licenses.OR [
      licenses.asl20
      licenses.mit
    ];
    mainProgram = "trash";
    platforms = lib.platforms.linux;
  };
}
