{ ... }:

{
  services.navidrome = {
    enable = true;
    settings = {
      MusicFolder = "/mnt/extdisk/music/";
      Port = 4533;
      Address = "0.0.0.0";
      EnableInsightsCollector = false;
    };
    openFirewall = true;
  };
}
