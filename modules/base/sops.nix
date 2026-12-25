{ inputs, ... }: {
  flake-file.inputs = {
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  sw.sops.nixos = { pkgs, config, ... }: {
    imports = [
      inputs.sops-nix.nixosModules.sops
    ];
    environment.systemPackages = with pkgs; [
      ssh-to-age
      sops
      age
    ];
    sops.defaultSopsFile = ../../secrets/common.yaml;
    sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ]; # Be sure that this matches ~/.config/sops/age/keys.txt
    sops.age.keyFile = "/var/lib/sops-nix/key.txt";
    sops.age.generateKey = true;

    sops.secrets = let
      forUsers = {
        group = "users";
        mode = "0440";
      };
    in
    {
      "wireguard/home_router/private_key" = { };
      "searx" = { };
      "github/access_token" = forUsers;
    };
  };
}
# NOTE: use osConfig in home-manager modules. Eg. git.nix.

# TODO: make this a script

# To add new device:
# 1. $ nix-shell -p ssh-to-age --run 'ssh-keyscan YOURDOMAINHERE | ssh-to-age'
# 2. Add output to .sops.yaml as new key
# 3. $ sops updatekeys secrets/*
# 4. Ensure that /var/lib/sops-nix/key.txt matches public key, else run:
#   - $ ssh-to-age -private-key -i /etc/ssh/ssh_host_ed25519_key > /var/lib/sops-nix/key.txt
