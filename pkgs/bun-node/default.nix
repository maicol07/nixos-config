{
  lib,
  stdenvNoCC,
  bash,
  bun,
  coreutils,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "bun-node";
  version = "2.0.0";
  inherit src;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"

    # Stage a writable bin directory containing a symlink to bun so install.sh
    # can validate the Bun version and generate the shims.
    work_bin="$TMPDIR/bun-node-bin"
    mkdir -p "$work_bin"
    ln -s "${lib.getExe bun}" "$work_bin/bun"

    PATH="$work_bin:$PATH" bash "$src/install.sh" --quiet

    # Install managed shims and helpers (skip update/uninstall since Nix manages lifecycle).
    cp "$work_bin/bun-node-shim" "$out/bin/bun-node-shim"
    cp "$work_bin/bun-node-prefix" "$out/bin/bun-node-prefix"
    cp "$work_bin/bun-node" "$out/bin/bun-node"
    chmod 755 "$out/bin/bun-node-shim" "$out/bin/bun-node-prefix" "$out/bin/bun-node"

    for name in node npm npx yarn; do
      ln -s bun-node-shim "$out/bin/$name"
    done

    # Point _BUN and _SHIM_BIN_DIR to immutable store paths, fix bun-node-prefix
    # lookup, and guard _real_command against recursing through profile symlinks.
    substituteInPlace "$out/bin/bun-node-shim" \
      --replace-fail "_BUN=$work_bin/bun" "_BUN=${lib.getExe bun}" \
      --replace-fail "_SHIM_BIN_DIR=$work_bin" "_SHIM_BIN_DIR=$out/bin" \
      --replace-fail '"''${_BUN%/*}/bun-node-prefix"' "\"$out/bin/bun-node-prefix\"" \
      --replace-fail '[[ "''${dir%/}" == "''${_SHIM_BIN_DIR%/}" ]] && continue' \
        '[[ "''${dir%/}" == "''${_SHIM_BIN_DIR%/}" ]] && continue; [[ -e "$dir/$name" && "$(${coreutils}/bin/readlink -f -- "$dir/$name" 2>/dev/null || true)" == "$_SHIM_BIN_DIR/bun-node-shim" ]] && continue'

    substituteInPlace "$out/bin/bun-node" \
      --replace-fail "_BIN_DIR=$work_bin" "_BIN_DIR=$out/bin"

    # Rewrite shebangs to Nix store interpreters so shims work in minimal PATH environments.
    substituteInPlace "$out/bin/bun-node-shim" "$out/bin/bun-node" \
      --replace-fail '#!/usr/bin/env bash' '#!${lib.getExe bash}'
    substituteInPlace "$out/bin/bun-node-prefix" \
      --replace-fail '#!/usr/bin/env bun' '#!${lib.getExe bun}'

    runHook postInstall
  '';

  meta = {
    description = "Transparent node, npm, npx, and yarn compatibility shims backed by Bun";
    homepage = "https://github.com/bethropolis/bun-node";
    license = lib.licenses.mit;
    platforms = bun.meta.platforms;
  };
}
