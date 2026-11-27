{
  nixos.modules.base = {
    services.watt = {
      enable = true;
      extraFlags = [
        "-q" # log level warn
      ];
    };
  };
}
