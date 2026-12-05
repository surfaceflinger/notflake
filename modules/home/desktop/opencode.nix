{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # v2 permissions are ordered; last matching rule wins
  mkRule = effect: action: resource: { inherit action resource effect; };
  allow = mkRule "allow";
  ask = mkRule "ask";
  deny = mkRule "deny";

  model = "opencode-go/deepseek-v4.1-flash";
in
{
  programs.opencode = {
    enable = true;

    package =
      inputs.llm-agents.result.packages.${pkgs.stdenv.hostPlatform.system}.opencode2.overrideAttrs
        (old: {
          postInstall = (old.postInstall or "") + ''
            ln -s opencode2 $out/bin/opencode
          '';
        });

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

      permissions = [
        (ask "*" "*")
        (allow "external_directory" "/nix/store/*")
        (allow "external_directory" "/tmp/opencode/*")

        # jew-guard skips read-only tools, so allow them here or every read prompts
        (allow "read" "*")
        (deny "read" "*.env")
        (deny "read" "*.env.*")
        (allow "read" "*.env.example")
      ]
      ++ map (tool: allow tool "*") [
        "glob"
        "grep"
        "skill"
        "subagent"
        "question"
        "jew_workspace"
        "jew_model"
        "jew_yolo"
      ]
      ++ [
        # jew-guard judges edits, so its "allow" can skip the prompt
        (allow "edit" "*")
        (ask "edit" "*.env")
        (ask "edit" "*.env.*")
        (ask "edit" "*.git/*")

        # kagi replaces built-in search
        (deny "websearch" "*")
      ]
      # mcp actions are <server>_<tool>; opencode_* is a plugin namespace and stays ask
      ++ map (tool: allow tool "*") [
        "context7_*"
        "github_*"
        "opentofu_*"
        "chrome-devtools_*"
        "kagi_*"
        "probook_*"
        "qt-docs_*"
        "cppreference_search_cppreference"
        "cppreference_get_cppreference_page"
      ]
      ++ [
        # jew-guard judges webfetch; unknown hosts stay ask even when jew-guard allows
        (ask "webfetch" "*")
      ]
      ++ map (host: allow "webfetch" "https://${host}/*") [
        "github.com"
        "raw.githubusercontent.com"
        "nixos.org"
        "search.nixos.org"
        "wiki.nixos.org"
        "nix.dev"
        "nix-community.github.io"
        "opencode.ai"
      ]
      ++ [ (deny "shell" "git push*") ];

      plugins = [
        "${inputs.ponytail.result}/.opencode/plugins"
        "jew-guard@0.12.1"
      ];
    };
  };

  xdg.configFile."jew-guard/config.json".text = builtins.toJSON {
    endpoint = "openrouter";
    url = "https://openrouter.ai/api/alpha/decisions";
    keyProvider = "openrouter";
    model = "~perplexity/pplx-decider-latest";
  };
}
