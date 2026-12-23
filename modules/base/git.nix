{ sw, ... }: {
  sw.git = {
    homeManager = { pkgs, config, ... }: {
      programs.git = {
        enable = true;
        settings = {
          user.name = "Oiva Laitinen";
          user.email = "oiva.laitinen2@gmail.com";
          pull.rebase = "true";
        };
      };
      programs.gh = {
        enable = true;
        hosts = {
          "github.com" = {
            user         = "laitozz";
            git_protocol = "https";
            oauth_token  = config.sops.secrets."github/access_token";
            users = {
              laitozz = { 
                oauth_token = config.sops.secrets."github/access_token";
              };
            };
        };
        };
      };
    };
  };
}
