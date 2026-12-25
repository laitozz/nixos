{ sw, ... }: {
  sw.git = {
    homeManager = { pkgs, config, osConfig, ... }: {
      programs.git = {
        enable = true;
        settings = {
          user.name = "Oiva Laitinen";
          user.email = "oiva.laitinen2@gmail.com";
          pull.rebase = "true";
        };
      };
      programs.gh.enable = true;

      # Let home-manager own the file in $HOME and point it at the
      # sops-rendered copy in /run/secrets/rendered. sops-nix creates the
      # rendered file as root, so `owner` must be set on the template below.
      xdg.configFile."gh/hosts.yml".source =
        config.lib.file.mkOutOfStoreSymlink osConfig.sops.templates."gh-hosts.yml".path;
    };
    nixos = { config, ... }: {
      sops.templates."gh-hosts.yml" = {
        owner = config.users.users.lait.name;
        mode = "0400";
        content = ''
          github.com:
            git_protocol: https
            user: laitozz
            users:
              laitozz:
                oauth_token: ${config.sops.placeholder."github/access_token"}
        '';
      };
    };
  };
}
