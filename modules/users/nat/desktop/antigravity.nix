{ inputs, self, ... }: {
  # agy still uploads telemetry to play.googleapis.com with telemetry off
  den.aspects.nat.provides.desktop.nixos.networking.hosts = {
    "0.0.0.0" = [ "play.googleapis.com" ];
    "::" = [ "play.googleapis.com" ];
  };

  den.aspects.nat.provides.desktop.homeManager =
    { pkgs, ... }:
    let
      agy = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli;
    in
    {
      home.file.".gemini/config/plugins/ponytail".source =
        self.packages.${pkgs.stdenv.hostPlatform.system}.ponytail.antigravity;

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
      };
    };
}
