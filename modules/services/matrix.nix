{ pkgs, ... }: {
  sw.matrix.nixos = { pkgs, ... }: {
    services.matrix-conduit = {
      enable = true;
      settings.global = {
      allow_registration = true;
      # You will need this token when creating your first account.
      registration_token = "3gas";
      server_name = "test";
      port = 8000;
      address = "::1";
      database_backend = "rocksdb";
      };
    };
  };
}
