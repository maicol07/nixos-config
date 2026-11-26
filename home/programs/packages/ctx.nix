{ pkgs }:

pkgs.buildGoModule {
  pname = "ctx";
  version = "0.1.20";

  src = pkgs.fetchFromGitHub {
    owner = "vlebo";
    repo = "ctx";
    rev = "8f962bd7b1e0e9be624d5f32896660a275b7fb63";
    hash = "sha256-9nhWierCN178XXvFfLcoFGdD7d6cmJz0eCdX5C8BKoY=";
  };

  vendorHash = "sha256-BPiT+UL74j31g5ftjVpJt0P4lTfdlPViTloKKjMZvcM=";
  subPackages = [ "cmd/ctx" ];

  meta = with pkgs.lib; {
    description = "Multi-environment context switcher for DevOps";
    homepage = "https://github.com/vlebo/ctx";
    mainProgram = "ctx";
  };
}
