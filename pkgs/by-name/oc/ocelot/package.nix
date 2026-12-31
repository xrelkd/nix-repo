{
  lib,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ocelot";
  version = "0.5.7";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = finalAttrs.pname;
    rev = "v${finalAttrs.version}";
    hash = "sha256-4KXYJextj8Fcp+Mhcz5K4WNrtGOqVU7O2uDKMIhS614=";
  };

  cargoHash = "sha256-oz50cf+N/7dP/wGqD0u+Y8nXgrAWNMLIx0qxLLYobXs=";

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installShellCompletion --cmd ocelot \
      --bash <($out/bin/ocelot completions bash) \
      --fish <($out/bin/ocelot completions fish) \
      --zsh  <($out/bin/ocelot completions zsh)
  '';

  meta = with lib; {
    description = "Process supervisor and init system written in Rust";
    homepage = "https://github.com/xrelkd/ocelot";
    license = licenses.gpl3Only;
    platforms = platforms.linux;
    maintainers = with maintainers; [ xrelkd ];
    mainProgram = "ocelot";
  };
})
