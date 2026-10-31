{
  stdenvNoCC,
  fetchurl,
  _7zz,
}:

stdenvNoCC.mkDerivation {
  pname = "otf-apple";
  version = "1.0";

  srcs = [
    (fetchurl {
      url = "https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg";
      sha256 = "sha256-sn/mYi8fqWpwfHPcpmZtQ5w1sxLVsdR+DimA5hjrSyg=";
    })
    (fetchurl {
      url = "https://devimages-cdn.apple.com/design/resources/download/SF-Mono.dmg";
      sha256 = "sha256-bUoLeOOqzQb5E/ZCzq0cfbSvNO1IhW1xcaLgtV2aeUU=";
    })
    (fetchurl {
      url = "https://devimages-cdn.apple.com/design/resources/download/SF-Compact.dmg";
      sha256 = "sha256-byQRcYdqhBdNS5m69Gm6+z+OJFTOoSPYULM/H7D3D18=";
    })
    (fetchurl {
      url = "https://devimages-cdn.apple.com/design/resources/download/NY.dmg";
      sha256 = "sha256-HC7ttFJswPMm+Lfql49aQzdWR2osjFYHJTdgjtuI+PQ=";
    })
  ];

  nativeBuildInputs = [ _7zz ];

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack

    mkdir extracted

    for dmg in $srcs; do
      dir="extracted/$(basename "$dmg")"
      mkdir -p "$dir"

      (
        cd "$dir"
        7zz x -y "$dmg"
        7zz x -y -tXar "$(find . -name '*.pkg' -print -quit)"
        7zz x -y -tgzip "$(find . -name Payload -print -quit)"
        7zz x -y Payload~
      )
    done

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    find extracted -name '*.ttf' -exec install -m444 -Dt $out/share/fonts/truetype {} \;
    find extracted -name '*.otf' -exec install -m444 -Dt $out/share/fonts/opentype {} \;

    runHook postInstall
  '';
}
