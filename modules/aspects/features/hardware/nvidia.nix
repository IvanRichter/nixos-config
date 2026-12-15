{ den, ... }:

{
  den.aspects.nvidia.nixos =
    { ... }:

    {
      nix.settings = {
        substituters = [ "https://cache.nixos-cuda.org" ];
        trusted-public-keys = [
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };

      # Enable the NVIDIA driver
      services.xserver.videoDrivers = [ "nvidia" ];

      # Userspace and open kernel module
      hardware.nvidia = {
        branch = "bleeding_edge";
        modesetting.enable = true;
        open = true;
        powerManagement.enable = true;
        videoAcceleration = true;
      };

      # Load the NVIDIA display modules early for the Wayland compositor
      boot.kernelModules = [
        "nvidia"
        "nvidia_modeset"
        "nvidia_drm"
      ];

      environment.sessionVariables.__GLX_VENDOR_LIBRARY_NAME = "nvidia";

      # Kernel switches for DRM and suspend
      boot.kernelParams = [
        "mem_sleep_default=deep"
      ];
    };
}
