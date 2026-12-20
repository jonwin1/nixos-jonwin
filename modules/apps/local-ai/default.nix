{ self, ... }: {
  flake = {
    nixosModules.local-ai = {
      imports = with self.nixosModules; [
        ollama
      ];
    };
  };
}
