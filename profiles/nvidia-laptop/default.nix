{
  host,
  ...
}: let
  inherit (import ../../hosts/${host}/variables.nix) intelID nvidiaID;
in {
  imports = [
    ../../hosts/${host}
    ../../modules/drivers
    ../../modules/core
  ];

  drivers.nvidia.enable = true;
  drivers.nvidia-prime = {
    enable = true;
    intelBusID = intelID;
    nvidiaBusID = nvidiaID;
  };
  drivers.intel.enable = true;
  drivers.amdgpu.enable = false;
}
