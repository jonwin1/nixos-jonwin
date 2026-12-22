{
  flake.nixosModules = {
    desktop-access = { config, pkgs, ... }: {
      users.users.${config.my.username}.openssh.authorizedKeys.keys = [
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIApcUQTJiOf5od7LzS0enuSE020LiUD6Jc5IEGJPGLzRAAAABHNzaDo="
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAICg48p/5Blcj4KuNdNqd/NpVCUWZ8inbqDmHa1ja3j5zAAAABHNzaDo="
      ];

      services.openssh = {
        enable = true;
        openFirewall = false;
        listenAddresses = [ { addr = "127.0.0.1"; port = 22; } ];
        settings = {
          AllowUsers = [ config.my.username ];
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PubkeyAcceptedAlgorithms = "sk-ssh-ed25519@openssh.com";
          AllowAgentForwarding = true;
          AllowTcpForwarding = false;
        };
      };

      systemd.services.cloudflared-desktop = {
        description = "Cloudflare Tunnel for the desktop";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          DynamicUser = true;
          LoadCredential = "token:/var/lib/cloudflared-desktop/token";
          ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      security.pam = {
        rssh = {
          enable = true;
          settings.cue = true;
        };

        services.sudo.rssh = true;
      };
    };

    laptop-access = { config, pkgs, ... }: {
      programs.ssh = {
        startAgent = true;
        hosts.desktop = {
          order = 100;
          HostName = "desktop.jonwin.se";
          User = config.my.username;
          IdentityFile = "~/.ssh/id_ed25519_sk";
          IdentitiesOnly = true;
          AddKeysToAgent = true;
          ForwardAgent = true;
          ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
        };
      };
    };
  };
}
