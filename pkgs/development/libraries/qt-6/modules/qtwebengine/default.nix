{
  qtModule,
  fetchzip,
  fetchpatch2,
  qtdeclarative,
  qtwebchannel,
  qtpositioning,
  qtwebsockets,
  buildPackages,
  bison,
  coreutils,
  flex,
  gperf,
  ninja,
  python3,
  which,
  nodejs,
  libxext,
  libxdamage,
  libxcomposite,
  xrandr,
  libxkbfile,
  libpciaccess,
  libxcursor,
  libxscrnsaver,
  libxrandr,
  libxtst,
  libxshmfence,
  libxi,
  cups,
  fontconfig,
  freetype,
  harfbuzz,
  icu,
  dbus,
  expat,
  libdrm,
  zlib,
  minizip,
  libjpeg,
  libpng,
  libtiff,
  libwebp,
  libopus,
  jsoncpp,
  protobuf,
  srtp,
  snappy,
  nss,
  libevent,
  openssl,
  alsa-lib,
  pulseaudio,
  libcap,
  pciutils,
  pipewire,
  gn,
  ffmpeg,
  lib,
  stdenv,
  glib,
  libxml2,
  libxslt,
  lcms2,
  libkrb5,
  libgbm,
  libva,
  enableProprietaryCodecs ? true,
  # darwin
  bootstrap_cmds,
  cctools,
  xcbuild,
}:

qtModule {
  pname = "qtwebengine";

  version = "6.140.1";
  src = fetchzip {
    url = "mirror://qt/official_releases/qtwebengine/6.140/6.140.1/src/qtwebengine-everywhere-src-6.140.1.tar.xz";
    hash = "sha256-Fq79n/59ivHGvndFvqah3ULZ+V7DPU8hAUHkbSgkPjo=";
  };

  nativeBuildInputs = [
    bison
    coreutils
    flex
    gperf
    ninja
    (python3.withPackages (ps: with ps; [ html5lib ]))
    which
    gn
    nodejs
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    bootstrap_cmds
    cctools
    xcbuild
  ];
  doCheck = true;
  outputs = [
    "out"
    "dev"
  ];

  dontUseGnConfigure = true;

  # ninja builds some components with -Wno-format,
  # which cannot be set at the same time as -Wformat-security
  hardeningDisable = [ "format" ];

  patches = [
    # Don't assume /usr/share/X11, and also respect the XKB_CONFIG_ROOT
    # environment variable, since NixOS relies on it working.
    # See https://github.com/NixOS/nixpkgs/issues/226484 for more context.
    ./xkb-includes.patch

    ./link-pulseaudio.patch

    # Override locales install path so they go to QtWebEngine's $out
    ./locales-path.patch

    # Look for things in the right places in our split-prefix config
    ./split-prefix.patch

    # Reproducibility QTBUG-136068
    ./gn-object-sorted.patch

    # Don't require compiler to identify as AppleClang on Darwin
    ./darwin-compiler.patch

    # Disable Metal shader precompilation, which requires Apple proprietary tools
    ./darwin-no-metal.patch

    # Generating debug symbols fails the build because it can't find dsymutil
    # FIXME: figure out how to fix this properly
    ./darwin-no-debug-symbols.patch

    # Darwin toolchain fixes
    # FIXME: do we still need these?
    ./clang-base-path-from-cmake-compiler.patch
    ./lflags-remove-strip-darwin-isysroot.patch
  ]
  ++ lib.optionals stdenv.hostPlatform.isLoongArch64 [
    ./ffmpeg-loong.patch
    (fetchpatch2 {
      name = "add-loong64-support.patch";
      url = "https://github.com/lcpu-club/loongarch-packages/raw/de8b8896f4a3da7a3c7bb12a1fc2c138b4a4589c/qt6-webengine/add-loong64-support.patch?full_index=1";
      stripLen = 2;
      extraPrefix = "";
      excludes = [
        "src/3rdparty/chromium/third_party/ffmpeg/ffmpeg_generated.gni"
      ];
      hash = "sha256-DXu+rcp45n6iHXl2fkDgmsGvrXB/FjUhxe2Vmer4ZJM=";
    })
    (fetchpatch2 {
      name = "fix-para-type-in-delay.cc.patch";
      url = "https://github.com/lcpu-club/loongarch-packages/raw/a4149fb25d2ff85509854815e2905e3452ea6640/qt6-webengine/fix-para-type-in-delay.cc.patch?full_index=1";
      stripLen = 1;
      extraPrefix = "src/3rdparty/chromium/";
      hash = "sha256-FmWhwpZvRPmf62ec7ActBVryPzt6uJN/wR17/Mdva/o=";
    })
    (fetchpatch2 {
      name = "fix-v8-assembler-kMaximalBufferSize.patch";
      url = "https://github.com/lcpu-club/loongarch-packages/raw/7292b33657f6e476b286793cb8f3840b3d19e27f/qt6-webengine/fix-v8-assembler-kMaximalBufferSize.patch?full_index=1";
      stripLen = 1;
      extraPrefix = "src/3rdparty/chromium/";
      hash = "sha256-3sHHdQ7PiDnyYFFqHLjfO8bLAkOxz3/vv1IKvcuB4b8=";
    })
    (fetchpatch2 {
      name = "fix-v8-liftoff-setup-frame-calling-pc-offset.patch";
      url = "https://github.com/lcpu-club/loongarch-packages/raw/342b6254efa31bfcb554e35a358fd3738ab3757c/qt6-webengine/fix-v8-liftoff-setup-frame-calling-pc-offset.patch?full_index=1";
      stripLen = 1;
      extraPrefix = "src/3rdparty/chromium/";
      hash = "sha256-q62vSI2RbvgCAjBGaelszeFgY85ETFphqxpXQSHiSoQ=";
    })
    (fetchpatch2 {
      name = "libyuv-loongarch-fix-row_lsx.cc-and-row_lasx.cc.patch";
      url = "https://github.com/lcpu-club/loongarch-packages/raw/7292b33657f6e476b286793cb8f3840b3d19e27f/qt6-webengine/libyuv-loongarch-fix-row_lsx.cc-and-row_lasx.cc.patch?full_index=1";
      stripLen = 1;
      extraPrefix = "src/3rdparty/chromium/";
      hash = "sha256-S4rj3XSjHENpJjGH9zH1+NIGjxRQOhBFL3Ya9VuPtWw=";
    })
  ];

  postPatch = ''
    # Patch Chromium build tools
    (cd src/3rdparty/chromium; patchShebangs .)
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace cmake/QtToolchainHelpers.cmake \
      --replace-fail "/usr/bin/xcrun" "${xcbuild}/bin/xcrun"
  '';

  cmakeFlags = [
    "-DQT_FEATURE_qtpdf_build=ON"
    "-DQT_FEATURE_qtpdf_widgets_build=ON"
    "-DQT_FEATURE_qtpdf_quick_build=ON"
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isLoongArch64) [
    "-DQT_FEATURE_pdf_v8=ON"
    "-DQT_FEATURE_pdf_xfa=ON"
    "-DQT_FEATURE_pdf_xfa_bmp=ON"
    "-DQT_FEATURE_pdf_xfa_gif=ON"
    "-DQT_FEATURE_pdf_xfa_png=ON"
    "-DQT_FEATURE_pdf_xfa_tiff=ON"
  ]
  ++ [
    "-DQT_FEATURE_webengine_system_libevent=ON"
    "-DQT_FEATURE_webengine_system_ffmpeg=ON"
    # force bypass the libavformat check, we apply the patch to our ffmpeg
    "-DTEST_libavformat=ON"
    # android only. https://bugreports.qt.io/browse/QTBUG-100293
    # "-DQT_FEATURE_webengine_native_spellchecker=ON"
    "-DQT_FEATURE_webengine_kerberos=ON"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "-DQT_FEATURE_webengine_system_libxml=ON"
    "-DQT_FEATURE_webengine_webrtc_pipewire=ON"

    # Appears not to work on some platforms
    # https://github.com/Homebrew/homebrew-core/issues/104008
    "-DQT_FEATURE_webengine_system_icu=ON"
  ]
  ++ lib.optionals enableProprietaryCodecs [
    "-DQT_FEATURE_webengine_proprietary_codecs=ON"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "-DCMAKE_OSX_DEPLOYMENT_TARGET=12.0" # Per Qt 6’s deployment target (why doesn’t the hook work?)
    "-DCMAKE_CXX_COMPILER=${lib.getExe' stdenv.cc "clang++"}"
  ];

  propagatedBuildInputs = [
    qtdeclarative
    qtwebchannel
    qtwebsockets
    qtpositioning

    # Image formats
    libjpeg
    libpng
    libtiff
    libwebp

    # Video formats
    srtp

    # Audio formats
    libopus

    # Text rendering
    harfbuzz

    openssl
    glib
    libxslt
    lcms2

    libevent
    ffmpeg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    expat
    zlib
    minizip
    snappy
    nss
    protobuf
    jsoncpp

    icu
    libxml2

    # Audio formats
    alsa-lib
    pulseaudio

    # Text rendering
    fontconfig
    freetype

    libcap
    pciutils

    # X11 libs
    xrandr
    libxscrnsaver
    libxcursor
    libxrandr
    libpciaccess
    libxtst
    libxcomposite
    libxdamage
    libdrm
    libxkbfile
    libxshmfence
    libxi
    libxext

    # Pipewire
    pipewire

    libkrb5
    libgbm
    libva
  ];

  buildInputs = [
    cups
  ];

  requiredSystemFeatures = [ "big-parallel" ];

  preConfigure = ''
    export NINJAFLAGS="-j$NIX_BUILD_CORES"
  '';

  # Debug info is too big to link with LTO.
  separateDebugInfo = false;

  # Add dlopen-only dependencies after shrink-rpath, which would remove them.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath "${
      lib.makeLibraryPath [
        pipewire
        pciutils
      ]
    }" "$out/lib/libQt6WebEngineCore.so"
  '';

  meta = {
    description = "Web engine based on the Chromium web browser";
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "armv7a-linux"
      "armv7l-linux"
      "loongarch64-linux"
      "x86_64-linux"
    ];
    # This build takes a long time; particularly on slow architectures
    # 1 hour on 32x3.6GHz -> maybe 12 hours on 4x2.4GHz
    timeout = 24 * 3600;
  };
}
