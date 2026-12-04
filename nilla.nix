let
  pins = import ./npins;

  nilla = import pins.nilla;
in
nilla.create (
  { config, lib }: {
    includes = [ "${pins.nilla-utils}/modules" ];

    config = {
      generators.inputs.pins = pins;
      inputs =
        let
          # these flake inputs just need their own nixpkgs input swapped for ours
          nixpkgsOverrides =
            [
              "autoaspm"
              "copyparty"
              "home-manager"
              "kagi-cli"
              "llm-agents"
              "niri"
              "niri-flake"
              "nix-index-database"
              "nix-mineral"
              "nixos-core"
              "phantomstyle"
              "qshell"
              "rtremotesf"
              "stylix"
              "tgexpiry"
              "xkomhotshot"
            ]
            |> map (name: {
              inherit name;
              value.settings.inputs.nixpkgs = config.inputs.nixpkgs-flake.result;
            })
            |> builtins.listToAttrs;

          # these are nilla projects rather than flakes, so their nixpkgs input
          # is overridden by extending them with a module instead; the src is
          # already set by their own nilla.nix, so force our value
          forceOurNixpkgs.settings.extend.modules = [
            { config.inputs.nixpkgs.src = config.inputs.nixpkgs.src |> lib.modules.overrides.force; }
          ];
        in
        {
          nixpkgs.settings = {
            configuration.allowUnfree = true;
            overlays = [ config.overlays.default ];
          };

          # we need nixpkgs loaded as a flake to use it for overriding nixpkgs inputs
          nixpkgs-flake = {
            src = pins.nixpkgs;
            loader = "flake";
          };

          # these inputs offer only nixos modules so
          # we can just import relevant default.nix files
          agenix.loader = "raw";
          nixos-hardware.loader = "raw";
          srvos.loader = "raw";

          # these are plain source trees
          cunny.loader = "raw";
          xcursor2svg.loader = "raw";
          miku-cursor.loader = "raw";
          catppuccin-telegram.loader = "raw";
          oxygen-icons.loader = "raw";
          qt-agent-skills.loader = "raw";

          # these also vendor their own copy of home-manager, on top of nixpkgs
          dont-track-me.settings.inputs = {
            nixpkgs = config.inputs.nixpkgs-flake.result;
            home-manager = config.inputs.home-manager.result;
          };
          schizofox.settings.inputs = {
            nixpkgs = config.inputs.nixpkgs-flake.result;
            home-manager = config.inputs.home-manager.result;
          };

          nilla-cli = forceOurNixpkgs;
          nilla-utils = forceOurNixpkgs;
        }
        // nixpkgsOverrides;

      generators.overlays.default.args = { inherit (config) inputs; };
      generators.packages.settings.args = { inherit (config) inputs; };

      generators.project.folder = ./.;
      generators.nixos.args = {
        homeModules = config.modules.home;
      };
    };
  }
)
