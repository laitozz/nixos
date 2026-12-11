{ hw, ... }: {
  hw.grub.nixos = { pkgs, ... }: {
    boot.loader = {
      systemd-boot.enable = false;
      timeout = 5;
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        device = "nodev";
        useOSProber = true;
        efiSupport = true;
        fontSize = 32;
        extraEntries = ''
          menuentry "Power Off" {
            halt
          }
          menuentry "UEFI Firmware Settings" {
            fwsetup
          }
        '';
        theme = pkgs.sleek-grub-theme.override { withStyle = "dark"; };
      };
    };
  };
}
