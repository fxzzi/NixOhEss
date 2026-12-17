{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf concatStringsSep;
  cfg = config.cfg.hardware.nvidia;
in
{
  options.cfg.hardware.nvidia.enable = mkEnableOption "nvidia";

  config = mkIf cfg.enable {
    nixpkgs.config.cudaSupport = true; # enable cuda support in packages which need it
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      nvidia = {
        open = true;
        powerManagement.enable = true;
        nvidiaSettings = false; # useless on wayland still
        branch = "bleeding_edge"; # newest of latest and beta
        # NOTE: if a new nvidia driver isn't in nixpkgs yet, use below
        package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
          version = "621.73.04";
          url = "https://developer.nvidia.com/downloads/assets/gameworks/downloads/secure/Vulkan_Beta_Drivers/NVIDIA-Linux-x86_64-621.73.04.run";
          sha256_64bit = "sha256-yfRVd5Oqh25vrM1PkwgeLA9IXLCBrDcIeC4lZx6ODk0=";
          openSha256 = "sha256-sUZ09o6WxoZEsotp1Zda+pzkpFD1TdfcQ9j+jUQCJmU=";
          usePersistenced = false;
          useSettings = false;
          patchesOpen = [
            # the ClankerPatches™
            # <https://github.com/gulafaran/open-gpu-kernel-modules/tree/patches>
            inputs.clankerpatches
            # nvkms: add an option to use the lowest LFC multiplier
            (pkgs.fetchpatch {
              url = "https://github.com/gulafaran/open-gpu-kernel-modules/pull/8.patch";
              hash = "sha256-h7W3Ug5thLG7HtUfwEFqafrfbLQjv4hTtjDatZHlII8=";
            })
          ];
        };
        moduleParams = {
          nvidia = {
            NVreg_RegistryDwords = concatStringsSep ";" [
              # reduces the time spent in the interrupt top half for low-latency display interrupts
              # by deferring work.
              "RmEnableAggressiveVblank=1"
            ];
          };
          # by default, when VRR is active, memclk will be maxed out. This isn't great for
          # power consumption on idle. disable that behaviour and let memclk downclock.
          nvidia-modeset = {
            disable_vrr_memclk_switch = 1;
            # use lowest multiplier for VRR
            # stay at 1x until the frame rate fals below the VRR minimum
            vrr_lfc_lowest_multiplier = 1;
          };
        };
      };
    };
    cfg.programs.proton.environmentVariables = {
      # upgrade DLSS DLL's automatically for the latest models
      PROTON_DLSS_UPGRADE = 1;
      # despite the name, it doesn't always use latest. it uses the "recommended" model for your GPU.
      # for example on my 3070 it will use preset K.
      DXVK_NVAPI_DRS_NGX_DLSS_SR_OVERRIDE_RENDER_PRESET_SELECTION = "render_preset_latest";

      PROTON_VKD3D_DESCRIPTOR_HEAP = 1;
    };

    environment = {
      sessionVariables = {
        # increase max size to xGB
        __GL_SHADER_DISK_CACHE_SIZE = 24 * 1024 * 1024 * 1024;
        # clean up ~
        __GL_SHADER_DISK_CACHE_PATH = "$HOME/.cache/nv";

        # avoid creation of $HOME/.nv dir
        CUDA_CACHE_PATH = "$HOME/.cache/nv";
        # stop forcing high GPU clocks when CUDA is in use
        CUDA_DISABLE_PERF_BOOST = 1;
      };
      etc = {
        "nvidia/nvidia-application-profiles-rc.d/50-vram-alloc-fixes.json".text =
          let
            # these apps use vram too freely due to a driver bug.
            # work around it with the "No VidMem Reuse" profile.
            apps = [
              "Hyprland"
              "hyprpaper"
              "Discord"
              "librewolf"
              "stremio"
              "mpv"
              "obs"
              "steam"
            ];
            # the rules aren't regex, so also add a wrapped variant
            # of each program to the list.
            names = lib.concatMap (n: [
              n
              ".${n}-wrapped"
            ]) apps;
          in
          builtins.toJSON {
            rules = [
              {
                pattern = {
                  op = "or";
                  sub = map (matches: {
                    feature = "procname";
                    inherit matches;
                  }) names;
                };
                profile = "No VidMem Reuse";
              }
            ];
          };
        "nvidia/nvidia-application-profiles-rc.d/51-dont-nerf-cuda-perf.json".text = builtins.toJSON {
          rules = [
            {
              # empty pattern means to apply to all procs.
              pattern = [ ];
              # don't lock to a lower (p2) perf state when cuda is in use.
              profile = "CudaNoStablePerfLimit";
            }
          ];
        };
      };
    };
    # early load / early kms
    boot.initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_uvm"
      "nvidia_drm"
    ];
  };
}
