{
  description = "kirinoha-novel-blog";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    inputs:
    inputs.flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = inputs.nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default =
          with pkgs;
          mkShell {
            buildInputs = [
              zola
            ];
          };

        # for scripts/smoke-test.sh
        devShells.smoke-test =
          with pkgs;
          mkShell {
            buildInputs = [
              zola
              agent-browser
              static-web-server
              curl
            ];
          };
      }
    );
}
