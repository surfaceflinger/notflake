{ config, ... }: {
  # Ly's session wrapper sources /etc/profile and ~/.profile; niri-session then
  # imports that environment into the user manager
  home.file.".profile".text = ''
    . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
  '';
}
