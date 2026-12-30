{
  nixos.modules.base = {pkgs,...}:{
    boot.kernelPackages = pkgs.linuxPackages_latest;
  };
}
