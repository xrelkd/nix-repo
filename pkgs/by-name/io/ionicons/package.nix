{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ionicons";
  version = "8.1.1";

  src = fetchFromGitHub {
    owner = "ionic-team";
    repo = "ionicons";
    rev = "v${finalAttrs.version}";
    hash = "sha256-EiEhup4MUNXh/uEJ0CRNiKM4hOwObjp8iek6KNRDdzk=";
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
