let
  mkDotsModule = import ../../../../../lib/mkDotsModule.nix;
  mkDockerService = import ../../../../../lib/mkDockerService.nix;

  defaults = {
    name = "reclaimerr";
    image = "ghcr.io/jessielw/reclaimerr@sha256:62f79bc14495daff5ddedbbe39a27ee4927fe1d19e1821fcf46ea8e6c687179f";
    ports = [ "8000:8000" ];
  };
in
mkDotsModule {
  optionPath = [
    "system"
    "services"
    "media"
    "reclaimerr"
  ];
  description = "Reclaimerr media cleanup (OCI container)";

  options =
    { lib, ... }:
    (mkDockerService.options { inherit lib defaults; })
    // {
      apiPort = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Port Reclaimerr's API and UI listen on inside the container.";
      };

      dataDir = lib.mkOption {
        type = lib.types.str;
        description = "Host directory for Reclaimerr's database and logs (mounted at `/app/data`).";
      };

      mediaDir = lib.mkOption {
        type = lib.types.str;
        description = "Host directory for the media library (mounted at `/media`).";
      };
    };

  toConfig =
    args: cfg:
    let
      inherit (args) lib;
    in
    lib.mkMerge [
      (mkDockerService.config {
        spec = cfg // {
          volumes = [
            "${cfg.dataDir}:/app/data"
            "${cfg.mediaDir}:/media"
          ]
          ++ cfg.volumes;
          environment = {
            DATA_DIR = "/app/data";
            API_HOST = "0.0.0.0";
            API_PORT = toString cfg.apiPort;
          }
          // cfg.environment;
        };
        inherit defaults;
      } args)

      {
        systemd.tmpfiles.rules = [
          "d '${cfg.dataDir}' 0755 root root -"
        ];
      }
    ];
}
