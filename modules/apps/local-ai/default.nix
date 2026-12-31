{ self, ... }: {
  flake = {
    nixosModules.ai-host = {
      imports = with self.nixosModules; [
        firecrawl
        hermes
        ollama
      ];
    };

    nixosModules.ai-client = {
    };
  };
}
