{
  description = "Minecraft Horizon launcher wrapper";
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system}.default = import ./default.nix {
        inherit pkgs;
      };
      apps.${system} = {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/horizon-launcher";
        };
        update = {
          type = "app";
          program = "${pkgs.writeShellApplication {
            name = "update-horizon-launcher";
            runtimeInputs = with pkgs; [
              curl
              nix-update
            ];
            text = ''
              # GitLab has the source; the download page tracks published launcher binaries.
              download_page=$(curl --fail --silent --show-error --location https://playhorizon.dev/download)
              linux_download='href="https://github.com/horizon-rust/horizon/releases/download/launcher%40([0-9][0-9A-Za-z.+-]*)/horizon-launcher-linux-x86_64\.tar\.gz"'
              if [[ ! $download_page =~ $linux_download ]]; then
                echo "Could not find the Linux launcher on Horizon's download page." >&2
                exit 1
              fi
              exec nix-update --flake default --version "''${BASH_REMATCH[1]}" "$@"
            '';
            }}/bin/update-horizon-launcher";
        };
      };
    };
}
