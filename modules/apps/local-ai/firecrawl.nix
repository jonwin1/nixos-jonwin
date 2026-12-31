{ inputs, ... }: {
  flake.nixosModules.firecrawl =
    { config, pkgs, ... }:
    let
      home = config.users.users.${config.my.username}.home;
      src = inputs.firecrawl;

      firecrawl = pkgs.rustPlatform.buildRustPackage {
        pname = "firecrawl-local";
        version = (builtins.fromTOML (builtins.readFile "${src}/apps/local/Cargo.toml")).package.version;

        # Keep the monorepo intact: apps/local depends on apps/api/native.
        inherit src;
        cargoRoot = "apps/local";
        buildAndTestSubdir = "apps/local";
        cargoLock.lockFile = "${src}/apps/local/Cargo.lock";

        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [
          pkgs.aws-lc
          pkgs.zstd
        ];

        # reqwest loads system CA roots even for loopback-only tests.
        nativeCheckInputs = [ pkgs.cacert ];
      };

      fonts = pkgs.makeFontsConf {
        fontDirectories = [ pkgs.dejavu_fonts ];
      };

      # Chromium chroots inside its own user namespace. Permit that syscall
      # without giving the container CAP_SYS_CHROOT or disabling the sandbox.
      seccomp = pkgs.runCommand "firecrawl-seccomp.json" { } ''
        ${pkgs.jq}/bin/jq -c '
          [.syscalls[] | select(.names == ["chroot"])] as $rules
          | if ($rules | length) != 2 then error("Review Podman chroot policy") else
              .syscalls |= map(if .names == ["chroot"] then
                select(.action == "SCMP_ACT_ALLOW") | del(.includes.caps)
              else . end)
            end
        ' ${config.virtualisation.podman.package.src}/vendor/go.podman.io/common/pkg/seccomp/seccomp.json > "$out"
      '';

      image = pkgs.dockerTools.buildLayeredImage {
        name = "localhost/firecrawl-local";
        contents = [
          pkgs.dockerTools.caCertificates
          pkgs.dockerTools.fakeNss
        ];
        config = {
          User = "65534:65534";
          Entrypoint = [ "${firecrawl}/bin/firecrawl-local" ];
          Cmd = [
            "serve"
            "--host"
            "0.0.0.0"
          ];
          Env = [
            "HOME=/tmp"
            "FONTCONFIG_FILE=${fonts}"
            "FIRECRAWL_CHROME_PATH=${pkgs.chromium}/bin/chromium"
          ];
        };
      };
    in
    {
      # Generate the local bearer token once, as the Podman user, outside the Nix store.
      systemd.services.podman-firecrawl.preStart = ''
        umask 077
        dir="$HOME/.config/firecrawl"
        mkdir -p "$dir"
        if [[ ! -e "$dir/env" ]]; then
          token=$(${pkgs.openssl}/bin/openssl rand -hex 32)
          printf 'FIRECRAWL_LOCAL_TOKEN=%s\n' "$token" > "$dir/env"
        fi
      '';

      virtualisation.oci-containers = {
        backend = "podman";
        containers.firecrawl = {
          image = "${image.imageName}:${image.imageTag}";
          imageFile = image;
          pull = "never";
          podman.user = config.my.username;
          ports = [ "127.0.0.1:3002:3002" ];

          # A non-loopback bind inside the container requires FIRECRAWL_LOCAL_TOKEN.
          environmentFiles = [ "${home}/.config/firecrawl/env" ];
          environment.FIRECRAWL_CLOUD = "off";
          capabilities.ALL = false;
          extraOptions = [
            "--read-only"
            "--security-opt=no-new-privileges"
            "--security-opt=seccomp=${seccomp}"
            "--http-proxy=false"
            "--shm-size=256m"
          ];
        };
      };
    };
}
