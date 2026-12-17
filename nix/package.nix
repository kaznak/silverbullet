# The SilverBullet server with this fork's client, adapted from nixpkgs'
# pkgs/by-name/si/silverbullet/package.nix: built from this checkout instead of
# a release tarball, and without the headless-Chrome runtime (like the upstream
# "-slim" image).
{
  lib,
  buildNpmPackage,
  rustPlatform,
  replaceVars,
  versionCheckHook,
  src,
  version,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "silverbullet";
  inherit version src;

  cargoHash = "sha256-gHQ6H0JFbryijqGSC3X0yMlSECPbbY6qQBFFpK7KXPk=";

  cargoBuildFlags = [
    "-p"
    "silverbullet"
  ];
  buildNoDefaultFeatures = true;
  # The Rust side is unchanged from the upstream release this branch is on.
  doCheck = false;

  frontend = buildNpmPackage {
    pname = "silverbullet-frontend";
    inherit (finalAttrs) version src;

    npmDepsHash = "sha256-i/aMciCXgSTYEzKwz4iGQ4Y0SjINFuiFvqldm19tUik=";

    patches = [
      (replaceVars ./override-version.patch { inherit (finalAttrs) version; })
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r client_bundle version.json $out/

      runHook postInstall
    '';
  };

  preBuild = ''
    cp -r ${finalAttrs.frontend}/client_bundle .
    cp ${finalAttrs.frontend}/version.json .
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  meta = {
    description = "SilverBullet with a Space tree attribute that keeps a folder from expanding on click and on reveal";
    homepage = "https://github.com/kaznak/silverbullet";
    license = lib.licenses.mit;
    mainProgram = "silverbullet";
  };
})
