{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ionicons";
  version = "6.0.1";

  src = fetchFromGitHub {
    owner = "ionic-team";
    repo = "ionicons";
    rev = "v${finalAttrs.version}";
    hash = "sha256-UooZ+rnq7mxCzYQby2y7cOe/Clk8ir5ETOH3N2cPg8s=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 docs/fonts/ionicons.ttf $out/share/fonts/truetype/ionicons.ttf
    runHook postInstall
  '';

  meta = with lib; {
    homepage = "https://ionicons.com";
    description = "Font from the Ionic mobile framework";
    license = licenses.mit;
    platforms = platforms.all;
  };
})
