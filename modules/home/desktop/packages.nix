{ pkgs, ... }: {
  home.packages = [
    pkgs.kdePackages.elisa
    pkgs.nomacs
  ];
}
