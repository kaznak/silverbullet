# The server binary with the client bundle embedded, from nixpkgs'
# pkgs/by-name/si/silverbullet/package.nix. Called from pkgsStatic it is a
# static musl binary, like the one upstream puts in its Docker image
# (`make build-for-docker`), default features included.
{
  lib,
  stdenv,
  rustPlatform,
  frontend,
  src,
  version,
}:

rustPlatform.buildRustPackage {
  pname = "silverbullet";
  inherit version src;

  cargoHash = "sha256-gHQ6H0JFbryijqGSC3X0yMlSECPbbY6qQBFFpK7KXPk=";

  cargoBuildFlags = [
    "-p"
    "silverbullet"
  ];
  # The Rust side is unchanged from the upstream release this branch is on.
  doCheck = false;

  # .cargo/config.toml names Debian's musl-gcc for this target; nix's compiler
  # has another name, and the environment wins over the config's [env].
  env = lib.optionalAttrs stdenv.hostPlatform.isMusl {
    CC_x86_64_unknown_linux_musl = "${stdenv.cc.targetPrefix}cc";
    CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER = "${stdenv.cc.targetPrefix}cc";
  };

  preBuild = ''
    cp -r ${frontend}/client_bundle .
    cp ${frontend}/version.json .
  '';

  meta = {
    description = "SilverBullet with a Space tree setting that keeps a folder from expanding on click and on reveal";
    homepage = "https://github.com/kaznak/silverbullet";
    license = lib.licenses.mit;
    mainProgram = "silverbullet";
  };
}
