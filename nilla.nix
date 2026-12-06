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

          rawInputs =
            [
              "agenix"
              "catppuccin-telegram"
              "cunny"
              "dragon-media-backend"
              "elisa"
              "miku-cursor"
              "nixos-hardware"
              "oxygen-icons"
              "ponytail"
              "qt-agent-skills"
              "srvos"
              "xcursor2svg"
              "xdg-desktop-portal-luminous"
            ]
            |> map (name: {
              inherit name;
              value.loader = "raw";
            })
            |> builtins.listToAttrs;

          # these vendor home-manager alongside nixpkgs
          nixpkgsAndHomeManager.settings.inputs = {
            nixpkgs = config.inputs.nixpkgs-flake.result;
            home-manager = config.inputs.home-manager.result;
          };

          # nilla projects override nixpkgs via module extension instead of flake inputs
          forceOurNixpkgs.settings.extend.modules = [
            { config.inputs.nixpkgs.src = config.inputs.nixpkgs.src |> lib.modules.overrides.force; }
          ];
        in
        rawInputs
        // nixpkgsOverrides
        // {
          nixpkgs.settings = {
            configuration.allowUnfree = true;
            overlays = [ config.overlays.default ];
          };

          # flake loader needed to pass nixpkgs into flake input overrides
          nixpkgs-flake = {
            src = pins.nixpkgs;
            loader = "flake";
          };

          dont-track-me = nixpkgsAndHomeManager;
          schizofox = nixpkgsAndHomeManager;

          nilla-cli = forceOurNixpkgs;
          nilla-utils = forceOurNixpkgs;
        };

      generators.overlays.default.args = { inherit (config) inputs; };
      generators.packages.settings.args = { inherit (config) inputs; };

      generators.project.folder = ./.;
      generators.nixos.args = {
        homeModules = config.modules.home;
      };
    };
  }
)
