# rom-properties: file-browser extension for video game ROM and disc images.
#
# We build the GTK3 frontend because it is the one that installs the
# freedesktop thumbnailer (`libexec/rp-thumbnail` +
# `share/thumbnailers/rom-properties.thumbnailer`). Luciole uses the shared
# freedesktop thumbnail cache and `.thumbnailer` helpers, so ROM thumbnails
# work in Luciole. The Properties tab, custom columns and context-menu
# entries are Nautilus/Dolphin-specific and are not available in Luciole.
#
{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  gettext,
  glib,
  python3,
  gtk3,
  gdk-pixbuf,
  cairo,
  pango,
  gsound,
  zlib,
  libpng,
  libjpeg_turbo,
  nettle,
  pugixml,
  libseccomp,
  fmt,
  zstd,
  lz4,
  lzo,
  curl,
  libwebp,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rom-properties";
  version = "2.9";

  src = builtins.fetchTarball {
    url = "https://github.com/GerbilSoft/rom-properties/archive/v${finalAttrs.version}.tar.gz";
    sha256 = "56379c4a7d0c2b840056f24f533734b6f59de92f650de26c1156053f7b3629b8";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    gettext
    glib
    python3
  ];

  buildInputs = [
    gtk3
    gdk-pixbuf
    cairo
    pango
    gsound
    zlib
    libpng
    libjpeg_turbo
    nettle
    pugixml
    libseccomp
    fmt
    zstd
    lz4
    lzo
    curl
    libwebp
  ];

  cmakeFlags = [
    "-GNinja"
    "-DCMAKE_BUILD_TYPE=Release"
    # NixOS-specific install paths (avoids a double-prefix debug path).
    "-DENABLE_NIXOS=ON"
    # Do not try to install AppArmor profiles into /etc.
    "-DINSTALL_APPARMOR=OFF"
    # No split debug files / debug package.
    "-DSPLIT_DEBUG=OFF"
    "-DINSTALL_DEBUG=OFF"
    "-DBUILD_TESTING=OFF"
    "-DENABLE_PCH=OFF"
    "-DENABLE_LTO=OFF"
    # Keep the build GPL-2+ (unice68 is GPL-3).
    "-DENABLE_UNICE68=OFF"
    # Use the system libraries instead of the bundled copies.
    "-DUSE_INTERNAL_XML=OFF"
    "-DUSE_INTERNAL_ZSTD=OFF"
    "-DUSE_INTERNAL_LZ4=OFF"
    "-DUSE_INTERNAL_LZO=OFF"
    "-DUSE_INTERNAL_FMT=OFF"
    # Only the GTK3 frontend is needed for the freedesktop thumbnailer.
    "-DBUILD_GTK3=ON"
    "-DBUILD_GTK4=OFF"
    "-DBUILD_KF5=OFF"
    "-DBUILD_KF6=OFF"
    "-DBUILD_KDE4=OFF"
    "-DBUILD_XFCE=OFF"
    # Features.
    "-DENABLE_NLS=ON"
    "-DENABLE_NETWORKING=ON"
    "-DENABLE_ACHIEVEMENTS=ON"
    "-DENABLE_DECRYPTION=ON"
    "-DENABLE_JPEG=ON"
    "-DENABLE_ZSTD=ON"
    "-DENABLE_LZ4=ON"
    "-DENABLE_LZO=ON"
    "-DENABLE_LIBMSPACK=ON"
    "-DENABLE_PVRTC=ON"
    "-DENABLE_ASTC=ON"
  ];

  meta = {
    description = "File browser extension for managing video game ROM and disc images";
    homepage = "https://github.com/GerbilSoft/rom-properties";
    license = lib.licenses.gpl2Plus;
    maintainers = [];
    platforms = lib.platforms.linux;
  };
})
