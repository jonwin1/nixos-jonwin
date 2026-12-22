{ self, ... }: {
  flake = {
    nixosModules.ai-host = {
      imports = with self.nixosModules; [
        hermes
        ollama
      ];
    };

    nixosModules.ai-client = {
    };
  };
}
