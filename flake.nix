{
  description = "SilverBullet (kaznak fork) and a container image of it";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      version = "3.0.1-manual-expand";
      src = pkgs.lib.cleanSource ./.;

      frontend = pkgs.callPackage ./nix/frontend.nix { inherit src version; };
      silverbullet = pkgs.pkgsStatic.callPackage ./nix/server.nix {
        inherit src version frontend;
      };

      # The upstream image this branch is on, pinned by digest: alpine with
      # git, curl, bash, tini and openssh-client, its entrypoint and its
      # healthcheck.
      upstream = pkgs.dockerTools.pullImage {
        imageName = "ghcr.io/silverbulletmd/silverbullet";
        imageDigest = "sha256:e047adef63fadd9110e3433ac439cfe5477eea6f972bd1ab2cc908684c5ddfa9";
        finalImageTag = "3.0.1-slim";
        hash = "sha256-agH+5wefno5PYqR/Qt5ZSb/4OzVXRC1FaJcKiNkP8Pc=";
        os = "linux";
        arch = "amd64";
      };

      # The upstream image with only /silverbullet replaced, the way upstream's
      # Dockerfile puts the binary in.
      image = pkgs.dockerTools.buildImage {
        name = "silverbullet";
        # The commit the image was built from, so a deploy names exactly what runs.
        tag = "${version}-${self.shortRev or "dirty"}";
        fromImage = upstream;
        copyToRoot = pkgs.runCommand "silverbullet-root" { } ''
          mkdir -p $out
          cp ${silverbullet}/bin/silverbullet $out/silverbullet
          chmod 755 $out/silverbullet
        '';
        # No config of its own: buildImage keeps the upstream image's entrypoint,
        # environment and healthcheck.
      };
    in
    {
      packages.${system} = {
        inherit silverbullet frontend image;
        default = silverbullet;
      };
    };
}
