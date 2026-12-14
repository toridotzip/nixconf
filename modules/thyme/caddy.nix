{ ... }:

{
  services.caddy = {
    enable = true;
    virtualHosts = {
      ":9010" = {
        listenAddresses = [ "100.102.19.110" ];
        extraConfig = ''
          @upload {
            method GET HEAD
            path_regexp ^/uploads/[0-9a-f]{16}(/[^/]*)?$
          }

          handle @upload {
            reverse_proxy 127.0.0.1:9000 {
              @image {
                header Content-Type image/png*
                header Content-Type image/jpeg*
                header Content-Type image/gif*
                header Content-Type image/webp*
                header Content-Type video/mp4*
              }
              handle_response @image {
                header X-Content-Type-Options nosniff
                copy_response
              }
              handle_response {
                respond 404
              }
            }
          }

          handle {
            respond 404
          }
        '';
      };
    };
  };

  networking.firewall = {
    interfaces = {
      "tailscale0" = {
        allowedTCPPorts = [ 9010 ];
      };
    };
  };

  # Restart Caddy on failure, f.e. if tailscale ip doesn't exist yet
  systemd.services.caddy.serviceConfig = { Restart = "on-failure"; RestartSec = "5s"; };
}
