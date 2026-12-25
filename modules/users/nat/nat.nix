{
  den,
  root,
  self,
  ...
}:
{
  den.aspects.nat = {
    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.desktop) den.aspects.nat.desktop)
    ];

    nixos =
      { config, lib, ... }:
      let
        nat = config.users.users.nat;
      in
      {
        users.users.nat.extraGroups =
          lib.optional config.virtualisation.libvirtd.enable "libvirtd"
          ++ lib.optional config.networking.networkmanager.enable "networkmanager";

        # the user manager also runs tmpfiles on login and system switches
        systemd.tmpfiles.rules = [ "D! ${nat.home}/Downloads 0700 ${nat.name} ${nat.group} - -" ];
      };

    user = { pkgs, ... }: {
      uid = 1111;
      hashedPassword = "$6$lR2ORA5b3eQUIqWN$W0RFJ7/5jWfajKZl2CfSwp5/BmUIzuS5OnRvksaUWmN575fubdRMybKDAFKKDnh67k6z39qjNlMLiI/drslNv1";
      extraGroups = [
        "audio"
        "dialout"
        "wheel"
      ];
      openssh.authorizedKeys.keyFiles = [ (root + "/keys/nat.ssh.keys") ];
      packages =
        with pkgs;
        [
          ragenix
          rustscan
        ]
        ++ [ self.packages.${pkgs.stdenv.hostPlatform.system}.swift-backup ];
    };

    homeManager.programs.git = {
      signing = {
        format = "ssh";
        key = "~/.ssh/id_ed25519";
        signByDefault = true;
      };
      settings = {
        url."git@github.com:".insteadOf = "https://github.com/";
        user = {
          email = "nat@nekopon.pl";
          name = "nat";
        };
      };
    };
  };
}
