{ ... }:

{
  services.navidrome = {
    enable = true;
    settings = {
      MusicFolder = "/mnt/extdisk/music/";
      EnableInsightsCollector = false;
    };
  };
}
