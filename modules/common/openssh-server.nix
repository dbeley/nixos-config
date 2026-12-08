{ pkgs, user, ... }:
{
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    settings.PermitRootLogin = "no";
  };

  users.users.${user}.openssh.authorizedKeys.keyFiles = [
    (pkgs.fetchurl {
      url = "https://github.com/dbeley.keys";
      sha256 = "3OvzDtW8/41x6AXqRb76JqPor3h9O0PNjoA+IVSu3sI=";
    })
  ];
}
