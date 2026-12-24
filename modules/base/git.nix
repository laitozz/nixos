{ sw, ... }: {
  sw.git = {
    homeManager = { pkgs, osConfig, ... }: {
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
            # FIX: probably has something to do with homeManager instead of nixos
            oauth_token  = osConfig.sops.secrets."github/access_token".path;
            users = {
              laitozz = { 
                oauth_token = osConfig.sops.secrets."github/access_token".path;
              };
            };
          };
        };
      };
    };
  };
}
