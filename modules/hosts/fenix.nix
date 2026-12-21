{ sw, hw, ... }: {
  # host aspect
  den.aspects.fenix = {

    # Which software modules to use
    provides.to-users.includes = [
      sw.templates._.full
      sw.templates._.extra
      sw.templates._.server
    ];

    # Included hardware modules
    includes = [
      hw.wifi
      hw.bluetooth
      hw.power
      hw.grub
      hw.qmk
      hw.keyd
      hw.asus
    ];

    # Hardware config 
    nixos = { config, lib, pkgs, modulesPath, ... }: {
      
      # TODO: do this automatically for each host (with den.ctx?)
      environment.sessionVariables.NH_FLAKE = "$HOME/dotfiles/nixos#fenix";

      imports =
        [ (modulesPath + "/installer/scan/not-detected.nix")
        ];

      boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "usb_storage" "sd_mod" ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      boot.resumeDevice = "/dev/disk/by-partlabel/swap";

      fileSystems."/" =
        { device = "/dev/disk/by-partlabel/nixos";
          fsType = "ext4";
        };

      fileSystems."/boot" =
        { device = "/dev/disk/by-partlabel/boot";
          fsType = "vfat";
          options = [ "fmask=0077" "dmask=0077" ];
        };

      swapDevices =
        [ { device = "/dev/disk/by-partlabel/swap"; }
        ];

      # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
      # (the default) this is the recommended approach. When using systemd-networkd it's
      # still possible to use this option, but it's recommended to use it in conjunction
      # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
      networking.useDHCP = lib.mkDefault true;
      # networking.interfaces.enp2s0.useDHCP = lib.mkDefault true;
      # networking.interfaces.wlp3s0.useDHCP = lib.mkDefault true;

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    };
  };
}
