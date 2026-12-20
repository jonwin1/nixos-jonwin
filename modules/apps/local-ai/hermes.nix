{ self, ... }: {
  flake.nixosModules.hermes = { config, pkgs, ... }: {
    imports = with self.nixosModules; [
      docker
    ];

    virtualisation.oci-containers = {
      backend = "docker";

      # To update:
      #   docker pull nousresearch/hermes-agent:latest
      #   sudo systemctl restart docker-hermes
      containers.hermes = {
        image = "nousresearch/hermes-agent:latest";
        autoStart = true;

        volumes = [ "/home/${config.my.username}/.hermes:/opt/data" ];

        extraOptions = [ "--network=host" ];

        cmd = [
          "sleep"
          "infinity"
        ];
        # Replace with this later:
        # cmd = [
        #   "gateway"
        #   "run"
        # ];
      };
    };

    environment.systemPackages = [
      (pkgs.writeShellScriptBin "hermes" ''
        exec ${pkgs.docker}/bin/docker exec -it hermes hermes "$@"
      '')
    ];
  };
}
