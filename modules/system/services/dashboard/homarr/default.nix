let
  mkDotsModule = import ../../../../../lib/mkDotsModule.nix;
  mkDockerService = import ../../../../../lib/mkDockerService.nix;

  defaults = {
    name = "homarr";
    image = "ghcr.io/homarr-labs/homarr:latest";
    ports = [ "127.0.0.1:7575:7575" ];
    volumes = [ "/var/lib/homarr:/appdata" ];
    openFirewall = false;
    settings.secretEncryptionKeyFile = "/appdata/secret";
  };
in
mkDotsModule {
  optionPath = [
    "system"
    "services"
    "dashboard"
    "homarr"
  ];
  description = "Homarr dashboard (OCI container)";

  options =
    { lib, ... }:
    mkDockerService.options { inherit lib defaults; };

  toConfig =
    args: cfg:
    let
      inherit (args) lib pkgs;
    in
    lib.mkMerge [
      (mkDockerService.config {
        spec = cfg;
        inherit defaults;
      } args)
      {
        systemd.services."${cfg.backend}-${cfg.name}".preStart = ''
          ${pkgs.coreutils}/bin/install -d -m 0755 /var/lib/homarr
          if [ ! -s /var/lib/homarr/secret ]; then
            ${pkgs.openssl}/bin/openssl rand -hex 32 > /var/lib/homarr/secret
          fi
          chmod 600 /var/lib/homarr/secret
        '';
      }
    ];
}
