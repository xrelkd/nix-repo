{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  darwin,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "agentbox";
  version = "0.1.0-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = finalAttrs.pname;
    rev = "47ef4aab5b30241204b1ee366a7a51559b5cb982";
    hash = "sha256-75LKc+DfqlNEwQ4yaACWf/gHX1NB1I8N71imyU75fTk=";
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
})
