{ inputs, pkgs, ... }:
let
  agy = inputs.llm-agents.result.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli;

  ponytailSrc = inputs.ponytail.result;
  ponytailMeta = builtins.fromJSON (builtins.readFile "${ponytailSrc}/gemini-extension.json");
  # agy ignores root AGENTS.md in plugins and skips skills symlinked outside the plugin root
  ponytailPlugin =
    let
      manifest = pkgs.writeText "ponytail-plugin.json" (
        builtins.toJSON { inherit (ponytailMeta) name version description; }
      );
    in
    pkgs.runCommandLocal "ponytail-plugin-${ponytailMeta.version}" { } ''
      mkdir -p $out/rules
      cp ${manifest} $out/plugin.json
      cp ${ponytailSrc}/AGENTS.md $out/rules/AGENTS.md
      cp -r ${ponytailSrc}/skills $out/skills
      chmod -R u+w $out/skills
      rm -f $out/skills/plugin.json
    '';
in
{
  home.file.".gemini/config/plugins/ponytail".source = ponytailPlugin;

  programs.antigravity-cli = {
    enable = true;

    # nix owns the version, and the CLI's self-update would write into the store
    package = pkgs.symlinkJoin {
      name = "antigravity-cli-${agy.version}";
      paths = [ agy ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/agy \
          --set AGY_CLI_DISABLE_AUTO_UPDATE true \
          --set ANTIGRAVITY_SENTRY_SAMPLE_RATE 0
      '';
      inherit (agy) meta;
    };

    # /model, permission grants and MCP sign-ins are saved here by the CLI
    mutableSettings = true;

    settings = {
      "$schema" = "https://antigravity.google/schemas/v1/settings.json";
      agentMode = "accept-edits";
      toolPermission = "request-review";
      artifactReviewPolicy = "always-proceed";
      altScreenMode = "always";
      colorScheme = "terminal";
      notifications = true;
      useG1Credits = false;
      showTips = false;
      showFeedbackSurvey = false;
    };

    permissions = {
      allow = [
        "read_file(*)"
        "write_file(/tmp/opencode)"
      ]
      ++ map (s: "mcp(${s})") [
        "context7/*"
        "github/*"
        "opentofu/*"
        "chrome-devtools/*"
        "kagi/*"
        "probook/*"
        "qt-docs/*"
        "cppreference/search_cppreference"
        "cppreference/get_cppreference_page"
      ]
      ++ map (h: "read_url(${h})") [
        "github.com"
        "raw.githubusercontent.com"
        "nixos.org"
        "search.nixos.org"
        "wiki.nixos.org"
        "nix.dev"
        "nix-community.github.io"
      ];
      deny = [
        "command(git push)"
        "read_file(.env)"
      ];
    };
  };
}
