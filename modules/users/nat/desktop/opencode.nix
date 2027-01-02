{ inputs, self, ... }: {
  den.aspects.nat.provides.desktop.homeManager =
    { lib, pkgs, ... }:
    let
      model = "opencode-go/deepseek-v4.1-flash";
    in
    {
      programs.opencode = {
        enable = true;

        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2;

        mutableSettings = true;

        # stylix supplies a v1-only theme selector alongside the theme file
        tui = lib.mkForce { };

        cli = {
          theme = {
            name = "stylix";
            mode = "system";
          };
          attention = {
            notifications = true;
            sound = false;
          };
        };

        settings = {
          inherit model;
          update = "disable";
          share = "disabled";
          agents.title.model = model;

          formatter = {
            nixfmt = {
              command = [
                (lib.getExe pkgs.nixfmt)
                "$FILE"
              ];
              extensions = [ ".nix" ];
            };
            opentofu = {
              command = [
                (lib.getExe' pkgs.opentofu "tofu")
                "fmt"
                "$FILE"
              ];
              extensions = [
                ".tf"
                ".tfvars"
                ".tofu"
              ];
            };
            ruff = {
              command = [
                (lib.getExe pkgs.ruff)
                "format"
                "$FILE"
              ];
              extensions = [
                ".py"
                ".pyi"
              ];
            };
            prettier = {
              command = [
                (lib.getExe pkgs.prettier)
                "--write"
                "$FILE"
              ];
              extensions = [
                ".js"
                ".jsx"
                ".ts"
                ".tsx"
                ".mjs"
                ".cjs"
                ".mts"
                ".cts"
                ".json"
                ".jsonc"
                ".css"
              ];
            };
          };

          watcher.ignore = [
            ".git/**"
            "node_modules/**"
            "result/**"
            ".terraform/**"
          ];

          plugins = [
            "${self.packages.${pkgs.stdenv.hostPlatform.system}.ponytail}/.opencode/plugins"
            "jew-guard@0.12.1"
            "opencode-models-discovery@2.6.0"
          ];
        };
      };

      xdg.configFile."jew-guard/config.json".text = builtins.toJSON {
        endpoint = "openrouter";
        url = "https://openrouter.ai/api/alpha/decisions";
        keyProvider = "openrouter";
        model = "~perplexity/pplx-decider-latest";
      };
    };
}
