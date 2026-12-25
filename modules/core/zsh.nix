{
  den.aspects.core.nixos =
    { lib, pkgs, ... }:
    let
      lsColors = pkgs.runCommand "ls-colors-ansi" { } ''
        ${lib.getExe pkgs.vivid} generate ansi > $out
      '';
    in
    {
      users.defaultUserShell = pkgs.zsh;

      programs.zsh = {
        enable = true;
        enableLsColors = false;
        histFile = "$HOME/.config/zsh/history";
        histSize = 999999999;
        syntaxHighlighting.enable = true;
        vteIntegration = true;
        setOptions = [
          "autocd"
          "extended_history"
          "globdots"
          "hist_expire_dups_first"
          "hist_ignore_all_dups"
          "hist_ignore_space"
          "hist_reduce_blanks"
          "interactive_comments"
          "prompt_subst"
          "share_history"
        ];
        shellAliases = with pkgs; {
          cat = "${lib.getExe bat} -Pp";
          dig = lib.getExe doggo;
          ifconfig = "${lib.getExe' iproute2 "ip"} -brief address show";
          killall = "${lib.getExe' procps "pkill"} -x";
          lsof = lib.getExe' util-linux "lsfd";
          ls = "ls --color=auto --group-directories-first --classify=auto";
          lsscsi = "${lib.getExe' util-linux "lsblk"} -S";
          lsusb = "${lib.getExe cyme} --lsusb";
          nslookup = lib.getExe doggo;
          pstree = "${lib.getExe procs} --tree";
          scpi = "${lib.getExe' openssh "scp"} -o IdentitiesOnly=yes";
          sshi = "${lib.getExe' openssh "ssh"} -o IdentitiesOnly=yes";
          traceroute = "trip -m pretty";
          traceroute6 = "trip -6 -m pretty";
          tree = lib.getExe tre-command;
          whois = lib.getExe rdap;
        };
        interactiveShellInit = ''
          ps() {
            case "$*" in
              ""|aux|-ef|-e|-A) ${lib.getExe pkgs.procs} ;;
              *) command ps "$@" ;;
            esac
          }

          netstat() {
            if (( $# == 0 )); then
              ${lib.getExe' pkgs.iproute2 "ss"} -tulpn
            else
              ${lib.getExe' pkgs.iproute2 "ss"} "$@"
            fi
          }
        '';
        shellInit = ''
          # home-manager exports its session variables through ~/.profile, not /etc/profile
          [[ -r "$HOME/.profile" ]] && . "$HOME/.profile"

          [[ -e "$HOME/.config/zsh/history" ]] || {
              mkdir -p "$HOME/.config/zsh" && touch "$HOME/.config/zsh/history"
          }
          zsh-newuser-install () {}
          export LS_COLORS=$(<${lsColors})
        '';
        promptInit = ''
          if [[ -t 0 && -t 1 ]]; then
              stty stop undef # no ctrl-s freeze
              preexec() { print -n '\e[5 q'; } # beam cursor
              preexec
          fi

          zstyle ':completion:*' menu select
          zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}

          autoload -Uz vcs_info
          zstyle ':vcs_info:git:*' check-for-changes true
          zstyle ':vcs_info:git:*' stagedstr '%F{yellow}+%f'
          zstyle ':vcs_info:git:*' unstagedstr '%F{red}*%f'
          zstyle ':vcs_info:git:*' formats '%F{green}🌸 %b%c%u%F{green}%f '

          precmd() { vcs_info; }

          () {
              local userhost_color prompt_symbol
              if [[ $UID -eq 0 ]]; then
                  userhost_color='%F{red}'; prompt_symbol='😾'
              else
                  userhost_color='%F{magenta}'; prompt_symbol='✨'
              fi

              case $TERM in
              xterm*)
                  PS1="''${userhost_color}%n@%m %f[%F{cyan}%~%f] \''${vcs_info_msg_0_}%(?..%F{red}✗ %?%f )''${prompt_symbol} " ;;
              *)
                  PS1="''${userhost_color}%n@%m %f[%F{cyan}%~%f] %(?..[%?] )%# " ;;
              esac
          }
        '';
      };
    };
}
