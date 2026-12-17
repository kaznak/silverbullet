# The client bundle and version.json, from nixpkgs'
# pkgs/by-name/si/silverbullet/package.nix (its `frontend`), built from this
# checkout.
{
  buildNpmPackage,
  replaceVars,
  src,
  version,
}:

buildNpmPackage {
  pname = "silverbullet-frontend";
  inherit version src;

  npmDepsHash = "sha256-i/aMciCXgSTYEzKwz4iGQ4Y0SjINFuiFvqldm19tUik=";

  patches = [
    (replaceVars ./override-version.patch { inherit version; })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r client_bundle version.json $out/

    runHook postInstall
  '';
}
