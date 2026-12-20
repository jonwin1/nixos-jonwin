{ self, ... }: {
  flake.nixosModules.hermes = { config, pkgs, ... }: {
    users.users.${config.my.username}.linger = true;

    virtualisation.oci-containers.containers.hermes = {
      image = "docker.io/nousresearch/hermes-agent:latest";
      pull = "newer";

      podman.user = config.my.username;
      user = "0:0";

      volumes = [
        "/home/${config.my.username}/.hermes:/opt/data"
      ];

      extraOptions = [
        "--network=host"
        "--userns=keep-id:uid=10000,gid=10000"
      ];

      cmd = [
        "sleep"
        "infinity"
      ];
      # Enable later:
      # cmd = [ "gateway" "run" ];
    };

    systemd.services.podman-hermes.restartTriggers = [
      (builtins.hashFile "sha256" "${self.outPath}/flake.lock")
    ];

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "hermes" ''
        exec ${pkgs.podman}/bin/podman exec -it hermes hermes "$@"
      '')
    ];
  };
}
