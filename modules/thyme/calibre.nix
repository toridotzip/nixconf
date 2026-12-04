{ ... }:

{
  services.calibre-server = {
    enable = true;
    libraries = [ "/mnt/extdisk/books/" ];
    port = 8080;
    user = "calibre-server";
    group = "calibre-server";
    extraFlags = [ ];
  };

  systemd.services.calibre-library-restart = {
    description = "calibre-server restart on library change";
    serviceConfig.Type = "oneshot";
    script = ''
      sleep 300
      systemctl restart calibre-server.service
    '';
  };

  systemd.paths.calibre-library-watch = {
    description = "calibre library folder watcher";
    wantedBy = [ "multi-user.target" ];
    pathConfig = {
      PathModified = "/mnt/extdisk/books/";
      Unit = "calibre-library-restart.service";
    };
  };
}
