{ pkgs }:

let
  inherit (pkgs) lib stdenv;
  version = "0.18.0";

  sources = {
    x86_64-linux = {
      asset = "gitunia-${version}-linux-x64.tar.gz";
      sha256 = "872a0f46548222d5840258c161c75359e2d1865e1b0606a3f8ed924d88196d31";
    };
    aarch64-linux = {
      asset = "gitunia-${version}-linux-arm64.tar.gz";
      sha256 = "70848995938568759674b1f6b5e7913969db5d7cfaed6e38dc83e3970d6f0c15";
    };
    aarch64-darwin = {
      asset = "gitunia-${version}-osx-arm64.tar.gz";
      sha256 = "3121b9f6077b6643a1cd98c0b16024be2d6e7badb210f7da36c9d18747debcb2";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
    or (throw "gitunia: unsupported platform ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "gitunia";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/Aleksanderis/Gitunia/releases/download/v${version}/${source.asset}";
    inherit (source) sha256;
  };

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    pkgs.makeWrapper
  ] ++ lib.optionals stdenv.hostPlatform.isLinux [
    pkgs.autoPatchelfHook
  ];

  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    (lib.getLib pkgs.openssl)
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 gitunia $out/bin/gitunia
    wrapProgram $out/bin/gitunia \
      --prefix PATH : ${lib.makeBinPath [ pkgs.git ]}
    runHook postInstall
  '';

  meta = with lib; {
    description = "Keyboard-first terminal Git client with a commit graph, branches, worktrees, and vim-style keys";
    homepage = "https://gitunia.github.io/";
    license = licenses.mit;
    mainProgram = "gitunia";
    platforms = builtins.attrNames sources;
  };
}
