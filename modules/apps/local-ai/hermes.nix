{ self, ... }: {
  flake.nixosModules.hermes = { config, pkgs, lib, ... }:
  let
    home = config.users.users.${config.my.username}.home;
  in
  {
    users.users.${config.my.username}.linger = true;

    virtualisation.oci-containers.containers.hermes = {
      image = "docker.io/nousresearch/hermes-agent:latest";
      pull = "newer";

      podman.user = config.my.username;
      user = "0:0";

      volumes = [
        "${home}/.hermes:/opt/data"
        "${home}/Projects:/opt/data/projects:rw"
      ];

      extraOptions = [
        "--network=host"
        # Hermes's live diagnostics otherwise send the local key to the public API.
        "--add-host=api.firecrawl.dev:127.0.0.1"
        "--userns=keep-id:uid=10000,gid=10000"
      ];

      cmd = [ "gateway" "run" ];
    };

    systemd.services.podman-hermes = {
      restartTriggers = [
        (builtins.hashFile "sha256" "${self.outPath}/flake.lock")
      ];

      # Create the bind source as the Podman user. Refuse a link to another tree.
      preStart = ''
        projects=${lib.escapeShellArg "${home}/Projects"}
        if [[ -L "$projects" ]]; then
          echo "Hermes requires a directory at $projects, not a symbolic link." >&2
          exit 1
        fi
        mkdir -p -- "$projects"
      '';
    };

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "hermes" ''
        set -eu
        projects=${lib.escapeShellArg "${home}/Projects"}
        here=$(pwd -P)
        args=(-i)
        if [[ -t 0 && -t 1 ]]; then args+=(-t); fi
        if [[ "$here" == "$projects" || "$here" == "$projects/"* ]]; then
          args+=(--workdir "/opt/data/projects''${here#"$projects"}")
        fi
        exec ${pkgs.podman}/bin/podman exec "''${args[@]}" hermes hermes "$@"
      '')
    ];
  };
}
