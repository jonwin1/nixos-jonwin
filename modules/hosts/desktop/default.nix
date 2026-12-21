{ self, inputs, ... }: {
  flake = {
    nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
      modules = with self.nixosModules; [
        desktopConfiguration
        desktopHardware
        desktop-access

        niriProfile
        niriDesktop

        ai-host
        ai-client
        docker
        foldingathome
        luks-fido2
        mangohud
        nvidiaDrivers
        steam
        yubikey
      ];
    };
  };
}
