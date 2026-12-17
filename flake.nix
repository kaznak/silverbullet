{
  description = "SilverBullet (kaznak fork) and a container image of it";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      version = "3.0.1-manual-expand";

      silverbullet = pkgs.callPackage ./nix/package.nix {
        inherit version;
        src = pkgs.lib.cleanSource ./.;
      };

      # Same layout as the upstream image: the data folder at /data, port 3000,
      # git and ssh for Git sync. Runs as the owner of the data folder
      # (1000:100) directly instead of switching users in an entrypoint; ssh
      # needs a passwd entry for that uid.
      passwd = pkgs.writeTextDir "etc/passwd" ''
        root:x:0:0:root:/root:/bin/sh
        silverbullet:x:1000:100:silverbullet:/home/silverbullet:/bin/sh
        nobody:x:65534:65534:nobody:/var/empty:/bin/sh
      '';
      group = pkgs.writeTextDir "etc/group" ''
        root:x:0:
        users:x:100:
        nobody:x:65534:
      '';

      image = pkgs.dockerTools.buildLayeredImage {
        name = "silverbullet";
        # One image on its own, so there is nothing to share layers with
        maxLayers = 8;
        # The commit the image was built from, so a deploy names exactly what runs.
        tag = "${version}-${self.shortRev or "dirty"}";
        contents = [
          silverbullet
          passwd
          group
          pkgs.bash
          pkgs.coreutils
          # Git sync needs only plain git over ssh: no perl, python or docs
          pkgs.gitMinimal
          pkgs.openssh
          pkgs.cacert
          pkgs.tini
        ];
        extraCommands = ''
          mkdir -p data tmp home/silverbullet
          chmod 1777 tmp
        '';
        fakeRootCommands = ''
          chown 1000:100 home/silverbullet
        '';
        config = {
          User = "1000:100";
          Entrypoint = [
            "/bin/tini"
            "--"
          ];
          Cmd = [ "/bin/silverbullet" ];
          Env = [
            "SB_HOSTNAME=0.0.0.0"
            "SB_PORT=3000"
            "SB_FOLDER=/data"
            "SB_INSTALL_KIND=docker"
            "HOME=/home/silverbullet"
            "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
          ];
          ExposedPorts."3000/tcp" = { };
          WorkingDir = "/data";
        };
      };
    in
    {
      packages.${system} = {
        inherit silverbullet image;
        default = silverbullet;
      };
    };
}
