{ self, ... }: {
  flake = {
    nixosModules.ssh = { config, ... }: {
      home-manager.users.${config.my.username}.imports = [
        self.homeModules.ssh
      ];
    };

    homeModules.ssh =
      { pkgs, ... }:
      let
        pi = {
          User = "jonwin";
          IdentityFile = "~/.ssh/id_ed25519_sk";
          IdentitiesOnly = true;
        };
      in
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;

          settings = {
            pi = pi // {
              HostName = "192.168.50.17";
            };

            pi-remote = pi // {
              HostName = "ssh.jonwin.se";
              ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
            };
          };
        };
      };
  };
}
