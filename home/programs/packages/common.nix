{ pkgs, ... }: with pkgs; [
  ###### System ######
  coreutils
  curl
  findutils
  killall
  htop

  ###### Utilities ######
  master.antigravity-cli
  master.claude-code
  bc
  croc
  (import ./ctx.nix { inherit pkgs; })
  diskbloom
  doggo
  dos2unix
  dust
  duf
  fresh-editor
  fx
  (import ./gitunia.nix { inherit pkgs; })
  git-filter-repo
  grc
  httpie
  jq
  lsof
  nix-inspect
  procs
  sd
  tlrc
  tree
  unzip
  wakatime-cli
  wget
  zip
  xcp

  ###### LSP for Fresh Editor ######
  bash-language-server
]
