{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  ffmpeg,
  curl,
  darwin,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tunelo";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = finalAttrs.pname;
    rev = "v${finalAttrs.version}";
    hash = "sha256-UbgTnlS7POteMrBNr4TdRCaKoP4cQbjw7MJPldMiQVY=";
  };

  cargoHash = "sha256-vcWyPHiCAPhXr7SPq5FuNKg+4+TET6s23+WK+5KhxwU=";

  nativeBuildInputs = [
    installShellFiles
    ffmpeg
    curl
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.apple_sdk.frameworks.Security
  ];

  postInstall = ''
    for cmd in tunelo-server tunelo-checker; do
      installShellCompletion --cmd $cmd \
        --bash <($out/bin/$cmd completions bash) \
        --fish <($out/bin/$cmd completions fish) \
        --zsh  <($out/bin/$cmd completions zsh)
    done
  '';

  meta = with lib; {
    description = "Proxy server that supports SOCKS4a, SOCKS5 and HTTP tunnel";
    homepage = "https://github.com/xrelkd/tunelo";
    license = with licenses; [
      mit
      asl20
    ];
    maintainers = with maintainers; [ xrelkd ];
    mainProgram = "tunelo-server";
    platforms = platforms.linux ++ platforms.darwin;
  };
})
