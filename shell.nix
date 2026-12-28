{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  buildInputs = [
    pkgs.mdbook
    pkgs.hugo
  ] ++ pkgs.lib.optional (builtins.elem pkgs.stdenv.hostPlatform.system [ "x86_64-linux" "aarch64-linux" ]) (pkgs.callPackage ./nix/mdbook-llms.nix {});
}
