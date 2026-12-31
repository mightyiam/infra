{lib, ...}: {
  nixos.modules.base = {
    services.kmscon = {
      enable = true;
      config = {
        mouse = true;
        font-size = lib.mkForce 0;
      };
    };
  };
}
