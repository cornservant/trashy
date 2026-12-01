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

  cargoHash = "sha256-GkDISLm53CYrq6Y+l4QWikEUlxGgD9+k1VkHpIZVlWw=";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd trashy \
      --bash <($out/bin/trashy completions bash) \
      --fish <($out/bin/trashy completions fish) \
      --zsh <($out/bin/trashy completions zsh) \
      --nushell <($out/bin/trashy completions nushell) \

    installManPage --name trashy.1 <($out/bin/trashy manpage)
  '';

  meta = with lib; {
    description = "Simple, fast, and featureful alternative to rm and trash-cli";
    homepage = "https://github.com/cornservant/trashy";
    license = licenses.OR [
      licenses.asl20
      licenses.mit
    ];
    mainProgram = "trashy";
    platforms = lib.platforms.linux;
  };
}
