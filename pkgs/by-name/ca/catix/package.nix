{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  darwin,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "catix";
  version = "0.1.9";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = "catix";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ck9btrdlXLmsG6rNO2ja3wh0AKrO/UFcJtuXDbjl/VQ=";
  };

  cargoHash = "sha256-tsp19Q2aqpylDeSo0BdzgrpPtPaQa4vNlwbB8Suslig=";

  nativeBuildInputs = [
    installShellFiles
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.apple_sdk.frameworks.Security
    darwin.apple_sdk.frameworks.SystemConfiguration
  ];

  useNextest = true;

  postInstall = ''
    installShellCompletion --cmd catix \
      --bash <($out/bin/catix completions bash) \
      --fish <($out/bin/catix completions fish) \
      --zsh  <($out/bin/catix completions zsh)
  '';

  meta = with lib; {
    description = "Nix binary cache proxy service";
    homepage = "https://github.com/xrelkd/catix";
    license = licenses.gpl3Only;
    platforms = platforms.linux ++ platforms.darwin;
    maintainers = with maintainers; [ xrelkd ];
    mainProgram = "catix";
  };
})
