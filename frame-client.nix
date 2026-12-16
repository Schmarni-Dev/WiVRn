{
  config,
  lib,
  stdenv,
  fetchFromGitHub,
  fetchFromGitLab,
  applyPatches,
  autoAddDriverRunpath,
  android-tools,
  avahi,
  boost,
  cli11,
  cmake,
  eigen,
  ffmpeg,
  freetype,
  git,
  glib,
  glm,
  glslang,
  harfbuzz,
  hexdump,
  kdePackages,
  libarchive,
  libdrm,
  libGL,
  libnotify,
  librsvg,
  libva,
  libx11,
  libxrandr,
  makeDesktopItem,
  nix-update-script,
  nlohmann_json,
  openxr-loader,
  pipewire,
  pkg-config,
  python3,
  qt6,
  sdl2-compat,
  shaderc,
  systemdLibs,
  udev,
  vulkan-headers,
  vulkan-loader,
  ktx-tools,
  curl,
  fontconfig,
  simdjson,
  spdlog,
  stb,
  uni-algo,
  entt,
  implot,
  fetchurl,
  fetchzip,
}:

let simdjson_4 = simdjson.overrideAttrs(finalAttrs: oldAttrs: {
  src = fetchFromGitHub {
	owner = "simdjson";
	repo = "simdjson";
	tag = "v4.2.2";
	hash = "sha256-ydMFiBfToJQn74rIHwR7cA/qILP7AoRh3pBvjBbpIIY=";
  };
}); in
stdenv.mkDerivation (finalAttrs: {
  pname = "wivrn-frame-client";
  version = "26.11";

  src = fetchFromGitHub {
    owner = "wivrn";
    repo = "wivrn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-30df2a2268220fc0d0e034bed1550aabdd7a2500573c5216f64fc70d59c3d91e";
  };

  postPatch = let webxr_assets = fetchurl { 
		pname = "webxr-input-profiles"; 
		version = "1.0.20"; 
		url = "https://registry.npmjs.com/@webxr-input-profiles/assets/-/assets-1.0.20.tgz"; 
		hash = "sha256-MN8qImgiD8DQ4DS+0VUKq916JQBXPFIW9k/HDVnD2R4="; 
	}; in "echo \${PWD}/@webxr-input-profiles-1.0.20.tgz; echo ${webxr_assets}; ln -s ${webxr_assets} ./@webxr-input-profiles-1.0.20.tgz";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    git
    # glib
    glslang
    hexdump
    librsvg
    pkg-config
    python3
    ktx-tools
  ];

  buildInputs = [
    vulkan-headers
    vulkan-loader
    ktx-tools
    # eigen
    freetype
    # glm
    # harfbuzz
	curl
    openxr-loader
    systemdLibs
    udev
    shaderc
    nlohmann_json
    pipewire
	boost
    shaderc
	fontconfig
	harfbuzz
	# TODO: fastgltf
	# simdjson_4
	simdjson
	spdlog
	stb
	uni-algo
	entt
	glm
	spdlog
  ];

  # doesn't build with the imgui version in nixpkgs
  cmakeFlags = let imgui =applyPatches {
	  src = fetchzip {
		url = "https://github.com/ocornut/imgui/archive/refs/tags/v1.92.9.tar.gz";
		hash = "sha256-TPEiZw9hlR8+9RZ37YNrX8dKKsu63n7JNhPkv4Yvp7o=";
	  };
	  patches = [
		"${finalAttrs.src}/patches/imgui/0001-Change-ImGui-ButtonBehavior-default-flags-when-using.patch"
		"${finalAttrs.src}/patches/imgui/0002-Add-ImGuiWindowFlags_NoFocusOnClick-flag.patch"
	  ];
	}; fastgltf = fetchzip {
	  url = "https://github.com/spnda/fastgltf/archive/refs/tags/v0.9.0.tar.gz";
	  hash = "sha256-15hFpOZdCo1I9+XJpbtEk3sqE19IO67PpbnpE4RnbBU=";
	};implot = fetchzip {
	  url = "https://github.com/epezent/implot/releases/download/v1.0/implot-v1.0.tar.gz";
	  hash = "sha256-dMZ7B8qkBKloEXgwN+RMX9lL/Owq+nnE5PNigaw1mN0=";
	};spirv-reflect = fetchzip {
	  url = "https://github.com/KhronosGroup/SPIRV-Reflect/archive/refs/tags/vulkan-sdk-1.4.328.1.tar.gz";
	  hash = "sha256-CIv4AzltLm/sLumYYqlbOcaGjFS+GaD1K1kF16pLuLo=";
	}; in [
    (lib.cmakeBool "WIVRN_BUILD_CLIENT" true)
    (lib.cmakeBool "WIVRN_BUILD_DASHBOARD" false)
    (lib.cmakeBool "WIVRN_BUILD_SERVER" false)
    (lib.cmakeBool "WIVRN_BUILD_SERVER_LIBRARY" false)
    (lib.cmakeBool "WIVRN_BUILD_WIVRNCTL" false)
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
    # (lib.cmakeFeature "WIVRN_OPENXR_MANIFEST_TYPE" "absolute")
    # (lib.cmakeBool "WIVRN_OPENXR_MANIFEST_ABI" clientLibOnly)
    (lib.cmakeFeature "GIT_TAG" "v${finalAttrs.version}")
	# nixpkgs doesn't have gltf-transform
    (lib.cmakeBool "WIVRN_COMPRESS_GLB" false)
    (lib.cmakeBool "WIVRN_USE_PIPEWIRE" true)
    (lib.cmakeBool "WIVRN_USE_V4L2" true)
	(lib.cmakeBool "WIVRN_USE_NVENC" false)
    (lib.cmakeBool "WIVRN_USE_VAAPI" false)
    (lib.cmakeBool "WIVRN_USE_VULKAN_ENCODE" false)
    (lib.cmakeBool "WIVRN_USE_X264" false)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_BOOST" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_LIBKTX" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_OPENXR" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_SIMDJSON" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_GLM" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_UNI_ALGO" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_ENTT" true)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_FASTGLTF" false)
    (lib.cmakeBool "WIVRN_USE_SYSTEM_SPIRV_REFLECT" false)
	# "-DFETCHCONTENT_SOURCE_DIR_SIMDJSON=${simdjson_4.src}"
	# "-Dsimdjson_SOURCE_DIR=${simdjson.src}"
	"-DFETCHCONTENT_SOURCE_DIR_IMGUI=${imgui}"
	"-DFETCHCONTENT_SOURCE_DIR_IMPLOT=${implot}"
	"-DFETCHCONTENT_SOURCE_DIR_FASTGLTF=${fastgltf}"
	"-DFETCHCONTENT_SOURCE_DIR_STB=${stb.src}"
	"-DFETCHCONTENT_SOURCE_DIR_SPIRV-REFLECT=${spirv-reflect}"
	"-DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS"
  ];

  # dontWrapQtApps = true;
  separateDebugInfo = true;
  #
  # preFixup = lib.optionalString (!clientLibOnly) ''
  #   wrapProgram "$out/bin/wivrn-server" \
  #     --prefix LD_LIBRARY_PATH : ${
  #       lib.makeLibraryPath [
  #         sdl2-compat
  #         udev
  #       ]
  #     }
  #   wrapQtApp "$out/bin/wivrn-dashboard" \
  #     --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ vulkan-loader ]} \
  #     --prefix PATH : ${lib.makeBinPath [ android-tools ]}
  # '';

  desktopItems = [
    (makeDesktopItem {
      name = "WiVRn";
      desktopName = "WiVRn";
      genericName = "WiVRn client";
      comment = "Play your PC VR games on a standalone headset";
      icon = "io.github.wivrn.wivrn";
      exec = "wivrn-dashboard";
      type = "Application";
      categories = [ "Network" "X-WiVRn-VR" ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OpenXR streaming application to a standalone headset";
    homepage = "https://github.com/WiVRn/WiVRn/";
    changelog = "https://github.com/WiVRn/WiVRn/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
    ];
    platforms = lib.platforms.linux;
    mainProgram = "wivrn";
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
