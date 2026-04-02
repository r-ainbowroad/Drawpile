{
  description = "Drawpile";

  inputs.flake-compat.flake = false;
  inputs.flake-compat.url = "git+https://git.lix.systems/lix-project/flake-compat.git";
  inputs.flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";
  inputs.gitignore.inputs.nixpkgs.follows = "nixpkgs";
  inputs.gitignore.url = "github:hercules-ci/gitignore.nix";
  inputs.nix2container.inputs.nixpkgs.follows = "nixpkgs";
  inputs.nix2container.url = "github:nlewo/nix2container";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    inputs:
    let
      by-name = (import ./nix/.by-name.nix).root.outputs;
      module = by-name.modules.by-name.self.flake;
      moduleLocation = module._file;
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs moduleLocation; } (builtins.seq moduleLocation module);
}
