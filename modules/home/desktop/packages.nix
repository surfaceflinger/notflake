{ pkgs, ... }: {
  home.packages = [
    pkgs.elisa
    pkgs.nomacs
  ];
}
