{ self, inputs, ... }: {
  flake = {
    nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
      modules = with self.nixosModules; [
        laptopConfiguration
        laptopHardware
        laptop-access

        nvidiaDrivers
        nvidiaPrime

        niriProfile
        niriLaptop

        ai-client
        battery
        backlight
        luks-fido2
        mangohud
        steam
        yubikey
        docker

        foldingathome
      ];
    };
  };
}
