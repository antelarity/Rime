# Written by flake-file from flake-file.inputs; do not edit.
# The follows declared there, for with-inputs: pass this file as (or with) its overrides.
{
  dms.inputs.nixpkgs.follows = "nixpkgs";
  dux-calendar.inputs.nixpkgs.follows = "nixpkgs";
  dux-files.inputs.nixpkgs.follows = "nixpkgs";
  dux-search.inputs.nixpkgs.follows = "nixpkgs";
  home-manager.inputs.nixpkgs.follows = "nixpkgs";
  niri.inputs.nixpkgs.follows = "nixpkgs";
  proxy-suite.inputs.nixpkgs.follows = "nixpkgs";
  sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  stylix.inputs.nixpkgs.follows = "nixpkgs";
  zen-browser.inputs = {
    home-manager.follows = "home-manager";
    nixpkgs.follows = "nixpkgs";
  };
}
