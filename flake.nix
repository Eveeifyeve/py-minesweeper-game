{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    systems.url = "github:nix-systems/default";
    git-hooks-nix.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    inputs@{
      flake-parts,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = [
        inputs.git-hooks-nix.flakeModule
      ];

      perSystem =
        {
          pkgs,
          config,
          ...
        }:
        {
          pre-commit = {
            check.enable = true;

            settings.hooks = {

              # Python Project
              ruff.enable = true;
              ruff-format.enable = true;

              uv-lock.enable = true;
              uv-export.enable = true; # Compatiblity check
              uv-check.enable = true;

              #trufflehog.enable = true; # Finding Leaked secrets!
            };
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
							(python3.withPackages(p: [
								p.django
								p.python-dotenv
							]))
              uv
              django-upgrade
            ];

            shellHook = ''
              ${config.pre-commit.installationScript}
            '';
          };
        };
    };
}
