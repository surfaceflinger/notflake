{
  den,
  lib,
  root,
  self,
  ...
}:
let
  authorizedKeys =
    root + "/keys/nat.ssh.keys"
    |> builtins.readFile
    |> lib.trim
    |> lib.strings.splitString "\n";
in
{
  den.aspects.nat = {
    includes = [
      den.batteries.define-user
      den.batteries.host-aspects
    ];

    user = { pkgs, ... }: {
      uid = 1111;
      hashedPassword = "$6$lR2ORA5b3eQUIqWN$W0RFJ7/5jWfajKZl2CfSwp5/BmUIzuS5OnRvksaUWmN575fubdRMybKDAFKKDnh67k6z39qjNlMLiI/drslNv1";
      extraGroups = [
        "audio"
        "dialout"
        "libvirtd"
        "networkmanager"
        "wheel"
      ];
      openssh.authorizedKeys.keys = authorizedKeys;
      packages =
        with pkgs;
        [
          ragenix
          rustscan
        ]
        ++ [ self.packages.${pkgs.stdenv.hostPlatform.system}.swift-backup ];
    };

    homeManager = {
      programs.git.settings.user = {
        email = "nat@nekopon.pl";
        name = "nat";
      };

      systemd.user.tmpfiles.rules = [ "D %h/Downloads 0700 - - -" ];
    };
  };
}
