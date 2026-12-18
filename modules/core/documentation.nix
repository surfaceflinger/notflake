{
  den.aspects.core.nixos = {
    # package docs and the local nixos manual are rarely read; man pages stay
    documentation = {
      doc.enable = false;
      nixos.enable = false;
    };
  };
}
