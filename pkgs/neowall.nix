{ lib, stdenv, pkgs }:

pkgs.stdenv.mkDerivation {
      pname = "neowall";
      version = "main";

      src = pkgs.fetchFromGitHub {
        owner = "1ay1";
        repo = "neowall";
        rev = "main";
        sha256 = "sha256-aReFRtkXMDG9T6OMHYDxUUty6ZFaPoVog5hIzmhEIh0=";
      };

      nativeBuildInputs = with pkgs; [ meson ninja pkg-config ];
      buildInputs = with pkgs; [
        cmake
        wayland
        wayland-protocols
        mesa
        libpng
        libjpeg
        libx11
        libxrandr
        libxkbcommon
        libGL
        egl-wayland
        wayland-scanner
      ];
    }
