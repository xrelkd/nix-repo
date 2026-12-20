{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  darwin,
}:

rustPlatform.buildRustPackage rec {
  pname = "agentbox";
  version = "0.1.0-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = pname;
    rev = "48363ced5dd591bf659a62aa6f1309f9f5e0eb76";
    hash = "sha256-mlVjwu/hDDn76WzG9j5q5T5ndzVTsFxUh8+zRt6t4kE=";
  };

  cargoHash = "sha256-veEXajo4a0VkIz22tE+gQZFlEm1or+qtIwv706sJIDY=";

  nativeBuildInputs = [
    installShellFiles
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.apple_sdk.frameworks.Cocoa
    darwin.apple_sdk.frameworks.Security
    darwin.apple_sdk.frameworks.SystemConfiguration
  ];

  useNextest = true;

  postInstall = ''
    installShellCompletion --cmd agentbox \
      --bash <($out/bin/agentbox completions bash) \
      --fish <($out/bin/agentbox completions fish) \
      --zsh  <($out/bin/agentbox completions zsh)
  '';

  meta = with lib; {
    description = "Zero-image Podman AI sandboxes for isolated agent sessions";
    homepage = "https://github.com/xrelkd/agentbox";
    license = licenses.gpl3Only;
    platforms = platforms.linux ++ platforms.darwin;
    mainProgram = "agentbox";
  };
}
