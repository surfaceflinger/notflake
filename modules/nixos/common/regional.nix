_: {
  console = {
    keyMap = "pl";
    font = "LatArCyrHeb-16";
  };

  # the kernel picks Terminus 16x32 from 1080p up; stay 8x16 from early boot,
  # console.font only lands after switch-root
  boot.kernelParams = [ "fbcon=font:VGA8x16" ];

  i18n =
    let
      defaultLocale = "en_US.UTF-8";
      pl = "pl_PL.UTF-8";
    in
    {
      inherit defaultLocale;
      extraLocaleSettings = {
        LANG = defaultLocale;
        LC_COLLATE = defaultLocale;
        LC_CTYPE = defaultLocale;
        LC_MESSAGES = defaultLocale;

        LC_ADDRESS = pl;
        LC_IDENTIFICATION = pl;
        LC_MEASUREMENT = pl;
        LC_MONETARY = pl;
        LC_NAME = pl;
        LC_NUMERIC = pl;
        LC_PAPER = pl;
        LC_TELEPHONE = pl;
        LC_TIME = "en_DK.UTF-8";
      };
    };
}
