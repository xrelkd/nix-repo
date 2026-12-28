{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libxkbcommon,
  wayland,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wdotool";
  version = "0.5.3";

  src = fetchFromGitHub {
    owner = "cushycush";
    repo = "wdotool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kmEMkkU5cy2AqEzbpm4Dp+FzguzldzWqD5KSr7uskLE=";
  };

  cargoHash = "sha256-0sifatYl+aGX+on2mXlMJg7/zKjpORNV3pEv9ZcdZZI=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libxkbcommon
    wayland
  ];

  meta = with lib; {
    description = "xdotool-compatible input automation for Wayland";
    homepage = "https://github.com/cushycush/wdotool";
    changelog = "https://github.com/cushycush/wdotool/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with licenses; [
      mit
      asl20
    ];
    platforms = platforms.linux;
    maintainers = with maintainers; [ xrelkd ];
    mainProgram = "wdotool";
  };
})
