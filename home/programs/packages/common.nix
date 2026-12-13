{ pkgs, ... }: with pkgs; [
  ###### System ######
  coreutils
  curl
  findutils
  killall
  htop

  ###### Utilities ######
  antigravity-cli
  claude-code
  bc
  croc
  (import ./ctx.nix { inherit pkgs; })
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
  wget
  zip
  xcp

  ###### LSP for Fresh Editor ######
  bash-language-server
]
