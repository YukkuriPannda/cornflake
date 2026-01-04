{
  stdenvNoCC,
  lib,
  fetchzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rose-pine-hyprcursor";
  version = "0.3.2";

  src = fetchzip {
    url = "https://github.com/ndom91/rose-pine-hyprcursor/archive/refs/tags/v${finalAttrs.version}.tar.gz";
    hash = "sha256-ArUX5qlqAXUqcRqHz4QxXy3KgkfasTPA/Qwf6D2kV0U=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    target=$out/share/icons/${finalAttrs.pname}
    mkdir -p "$target"
    cp -r hyprcursors hyprcursors_uncompressed manifest.hl "$target"
    # include docs for reference
    cp README.md LICENSE "$target"/
    runHook postInstall
  '';

  meta = with lib; {
    description = "Rose Pine themed Hyprcursor set";
    homepage = "https://github.com/ndom91/rose-pine-hyprcursor";
    license = licenses.mit;
    platforms = platforms.linux;
  };
})
