# Longshot: a static recompilation of a supported console game, built on your PC
# from your own copy. https://git.magicbean.dev/MagicBeanDev/Longshot
#
# This packages the official self-contained Linux release of `longshot-builder`
# (the program players start: it builds the game and then plays it).
#
# Why the prebuilt release, and why an FHS environment:
#
#   * Upstream ships `longshot-builder` as one self-contained executable with the
#     sources, prebuilt objects and build tools appended to the ELF. Rebuilding it
#     from source in the Nix sandbox would mean reproducing upstream's `tools.lock`
#     downloads (LLVM, a glibc sysroot, FFmpeg, SDL, glslang, shaderc, ...), which
#     is impractical and fragile.
#   * The appended pack must stay byte-for-byte intact, so we do not run
#     `patchelf` or `strip` on the binary (both would drop the trailing pack).
#   * The builder, and every binary it produces (the game, the carried clang/lld),
#     are linked against a glibc 2.35 sysroot with the standard
#     `/lib64/ld-linux-x86-64.so.2` interpreter, which does not exist on NixOS.
#     `buildFHSEnv` provides that interpreter and the usual library paths, and
#     keeps the host's Vulkan drivers reachable.
#
# To update: bump `version` and replace `hash` with the SHA-256 of the new
# `longshot-builder-v<version>-linux-x64` asset (see the release's SHA256SUMS).
{
  lib,
  stdenv,
  fetchurl,
  buildFHSEnv,
  writeShellScriptBin,
  ...
}:

let
  version = "4.1.0";

  # The release is a single self-contained executable. Keep it untouched: the
  # sources/tools/objects pack is appended after the ELF.
  longshotBuilder = stdenv.mkDerivation {
    pname = "longshot-builder";
    inherit version;

    src = fetchurl {
      url = "https://releases.magicbean.dev/MagicBeanDev/Longshot/releases/download/v${version}/longshot-builder-v${version}-linux-x64";
      hash = "sha256-CB/BopksrYzLtFU0M1cTs4XXAVxmckgYMr8kyhweUj8=";
    };

    dontUnpack = true;
    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 $src $out/bin/longshot-builder
      runHook postInstall
    '';

    meta = {
      description = "Longshot builder/player (official self-contained Linux release)";
      homepage = "https://longshot.magicbean.dev/";
      license = lib.licenses.gpl3Plus;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      maintainers = [ ];
    };
  };

  # `play` expects `builds/` and `profile/` beside the program, which is
  # read-only in the store. Point them at the user's XDG data directory instead.
  longshotWrapper = writeShellScriptBin "longshot" ''
    export LONGSHOT_PROFILE_DIR="''${LONGSHOT_PROFILE_DIR:-''${XDG_DATA_HOME:-$HOME/.local/share}/longshot/profile}"
    export LONGSHOT_BUILDS_DIR="''${LONGSHOT_BUILDS_DIR:-''${XDG_DATA_HOME:-$HOME/.local/share}/longshot/builds}"

    # NixOS keeps the Vulkan ICDs in /run/opengl-driver; make sure the loader
    # finds them inside the FHS.
    if [ -z "$VK_ICD_FILENAMES" ] && [ -d /run/opengl-driver/share/vulkan/icd.d ]; then
      for f in /run/opengl-driver/share/vulkan/icd.d/*.json; do
        [ -e "$f" ] || continue
        if [ -z "$VK_ICD_FILENAMES" ]; then
          VK_ICD_FILENAMES="$f"
        else
          VK_ICD_FILENAMES="$VK_ICD_FILENAMES:$f"
        fi
      done
      export VK_ICD_FILENAMES
    fi

    exec ${longshotBuilder}/bin/longshot-builder "$@"
  '';
in
buildFHSEnv {
  name = "longshot";

  targetPkgs =
    pkgs:
    with pkgs; [
      longshotBuilder
      longshotWrapper

      # The builder links C++ (shaderc) and zlib.
      stdenv.cc.cc.lib
      zlib

      # winit (Slint's window) loads X11 or Wayland at run time; the game's
      # bundled SDL2 links the usual X11 set.
      libx11
      libxcursor
      libxrandr
      libxi
      libxext
      libxrender
      libxinerama
      libxscrnsaver
      libxfixes
      libxkbcommon
      libxcb
      wayland
      libdecor
      cairo

      # Vulkan / GL, and SDL3 for the builder's message boxes.
      libGL
      libEGL
      vulkan-loader
      sdl3

      # Slint's font handling (fontique) dlopens fontconfig.
      fontconfig
      freetype

      # The game's SDL2 dlopens these for sound and controllers.
      alsa-lib
      libpulseaudio
      pipewire
      udev

      # Downloads (curl) and the tools the builder shells out to.
      curl
      gnutar
      gzip
      xz
      zstd

      # SDL's message boxes on Wayland run zenity; the builder opens links and
      # folders with xdg-open.
      zenity
      xdg-utils
    ];

  # The host's Vulkan ICDs live in /run/opengl-driver, the session bus and
  # Wayland socket in /run/user, and the X11 socket in /tmp/.X11-unix; all are
  # outside the FHS's tmpfs /run and /tmp, so bind them in.
  extraBwrapArgs = [
    "--ro-bind-try /run/opengl-driver /run/opengl-driver"
    "--bind-try /run/user /run/user"
    "--bind-try /tmp/.X11-unix /tmp/.X11-unix"
  ];

  runScript = "${longshotWrapper}/bin/longshot";

  meta = {
    description = "Static recompilation of a supported console game, built from your own copy";
    homepage = "https://longshot.magicbean.dev/";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    maintainers = [ ];
  };
}
