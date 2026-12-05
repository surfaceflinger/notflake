let
  host-skogsduva = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAFC2wynlCNvuMdeXAGp0ce1gds3SXJgy/7cRINFK1bR";
  host-jattelik = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPbKC5x6WVnOklmnbu/7jIkKtBBhutIdwmF7tweA6i14";
  user-nat-blahaj = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIACA/8h6byidHxDaO0kMWHdKYYpPwRW1nrVPOZr90YiW";

  jattelik = [
    host-jattelik
    user-nat-blahaj
  ];
  skogsduva = [
    host-skogsduva
    user-nat-blahaj
  ];
in
{
  "xkomhotshot.age".publicKeys = skogsduva;
  "googlebackup.age".publicKeys = jattelik;
  "vaultwarden.age".publicKeys = jattelik;
  "wastebin.age".publicKeys = jattelik;
  "litestream-jattelik.age".publicKeys = jattelik;
  "caddy-desec-jattelik.age".publicKeys = jattelik;
  "caddy-desec-skogsduva.age".publicKeys = skogsduva;
  "copyparty-azsurv.age".publicKeys = jattelik;
}
