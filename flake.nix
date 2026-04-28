{
  nixConfig.bash-prompt = "\[selfprivacy\]$ ";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      flake-parts,
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem =
        {
          self',
          inputs',
          pkgs,
          system,
          lib,
          config,
          ...
        }:
        let
          spCommands = [
            "run-test"
            "run-analyze"
            "run-scanner"

            "package-linux-flatpak"
            "package-linux-appimage"
            "package-linux-archive"

            "build-linux-generic"
            "build-android-apk"
            "build-android-aab"
            # "build-macos"
            # "build-ios"

            "sign-android-standalone"
            "sign-android-fdroid"
            "sign-android-google"
            # "sign-macos"
            # "sign-ios"

            "deploy-android-google"
            "deploy-android-fdroid"
            # "deploy-macos"
            # "deploy-ios"
          ];

          spJava = pkgs.openjdk17_headless;
          spFlutter = pkgs.flutter335;
          spAndroidSDK = pkgs.androidenv.composeAndroidPackages {
            platformToolsVersion = "35.0.2";
            buildToolsVersions = [ "34.0.0" ];
            platformVersions = [
              "36"
              "35"
              "34"
              "33"
              "32"
              "31"
              "30"
            ];
            includeNDK = true;
            ndkVersions = [ "27.0.12077973" ];
            cmakeVersions = [ "3.22.1" ];

            # includeEmulator = true;
            # includeSystemImages = true;
            # systemImageTypes = [ "google_apis_playstore" ];
            # abiVersions = [ "x86_64" ];
          };

          buildTools = with pkgs; [
            spFlutter
            spFlutter.dart
            clang
            bash
            curl
            git
            unzip
            which
            xz
            cmake
            ninja
            pkg-config
            libsecret
            (if pkgs.stdenv.isDarwin then cocoapods else "")
          ];

          androidBuildTools = with pkgs; [
            spAndroidSDK.androidsdk
            spJava
          ];

          buildLibs =
            with pkgs;
            (
              if pkgs.stdenv.isLinux then
                [
                  gtk3
                  glib
                  pcre
                  util-linux
                  libselinux
                  libsepol
                  libthai
                  libdatrie
                  xorg.libXdmcp
                  xorg.libXtst
                  libxkbcommon
                  dbus
                  at-spi2-core
                  libsecret
                  jsoncpp
                  xorg.libX11
                  libepoxy
                  libgcrypt
                  libgpg-error
                  wayland
                  patchelf
                  wrapGAppsHook3
                  autoPatchelfHook
                  xdg-user-dirs
                  libsecret
                ]
              else
                [ ]
            );

          signTools = with pkgs; [
            apksigner
            fastlane
          ];

          fdroidTools = with pkgs; [
            fdroidserver
          ];

          analyzeTools = with pkgs; [
            spFlutter
            spFlutter.dart
          ];

          scannerTools = with pkgs; [
            sonar-scanner-cli-minimal
          ];

          flatpakTools = with pkgs; [
            flatpak
            flatpak-builder
            ostree
            patchelf
            cacert
            appstream
          ];

          appimageTools = with pkgs; [
            pkgs-unstable.linuxdeploy
            patchelf
          ];

          archiveTools = with pkgs; [
            gnutar
            xz
          ];

          testTools = with pkgs; [
            spFlutter
            spFlutter.dart
          ];

          toNixFromYAML =
            path:
            pkgs.lib.importJSON (
              pkgs.runCommand "yml2json" {
                nativeBuildInputs = [ pkgs.yq ];
                src = path;
              } "cat $src | yq . > $out"
            );

          spFlutterPubspec = toNixFromYAML ./pubspec.yaml;

          shortSystem = builtins.head (lib.strings.splitString "-" system);
          spFlatpakManifestFile = ./flatpak.yml;
          spDesktopFile = ./org.selfprivacy.app.desktop;
          spAppstreamFile = ./org.selfprivacy.app.metainfo.xml;
          spIconPNGFile = ./assets/images/icon/logo_android.png;
          spIconSVGFile = ./assets/images/icon/logo.svg;
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;

            config = {
              allowUnfree = true;
              android_sdk.accept_license = true;
            };

            overlays = [
              (final: prev: {
                pkgs-unstable = import nixpkgs-unstable {
                  inherit system;

                  config = {
                    allowUnfree = true;
                    android_sdk.accept_license = true;
                  };
                };
              })
            ];
          };

          packages = {
            default = self'.packages.build-linux-nix;

            run-test = pkgs.writeShellApplication {
              name = "run-test";
              runtimeInputs = testTools;
              text = "flutter test --coverage";
            };
            run-analyze = pkgs.writeShellApplication {
              name = "run-analyze";
              runtimeInputs = analyzeTools;
              text = "flutter analyze";
            };
            run-scanner = pkgs.writeShellApplication {
              name = "run-scanner";
              runtimeInputs = scannerTools;
              text = "";
            };

            build-linux-nix = spFlutter.buildFlutterApplication rec {
              pname = spFlutterPubspec.name;
              version = spFlutterPubspec.version;

              autoPubspecLock = ./pubspec.lock;

              src = ./.;

              gitHashes = {
                "sp_lints" = "sha256-henUl8JcN6YRSnymnVAiNjm8bmRJGPPjVhLP0EJcZk0=";
              };

              desktopItem = pkgs.makeDesktopItem {
                name = "${pname}";
                exec = "@out@/bin/${pname}";
                desktopName = "SelfPrivacy";
              };

              postInstall = ''
                  patchShebangs $out/bin/$pname
                chmod +x $out/bin/$pname
                wrapProgram $out/bin/$pname --set PATH ${pkgs.lib.makeBinPath [ pkgs.xdg-user-dirs ]}

                mkdir -p $out/share/applications
                cp $desktopItem/share/applications/*.desktop $out/share/applications
                substituteInPlace $out/share/applications/*.desktop --subst-var out
              '';
            };

            build-linux-generic = pkgs.stdenv.mkDerivation {
              name = "build-linux-generic";
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
              phases = [ "installPhase" ];

              installPhase = ''
                mkdir -p $out/bin
                cat > $out/bin/$name <<EOF
                #!/usr/bin/env bash
                set -euo pipefail

                export PATH="${
                  pkgs.lib.makeBinPath (
                    buildTools
                    ++ buildLibs
                    ++ [
                      pkgs.coreutils
                      pkgs.bash
                    ]
                  )
                }"
                export PKG_CONFIG_PATH="${
                  pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)
                }"
                export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (buildTools ++ buildLibs)}"

                export TMP=\$(mktemp -d)
                export HOME="\$TMP"
                export PUB_CACHE=''\${PUB_CACHE:-"\$HOME/.pub-cache"}

                flutter build linux --release
                patchelf --set-rpath /app/lib:/usr/lib/x86_64-linux-gnu build/linux/x64/release/bundle/selfprivacy
                patchelf --set-interpreter /lib64/ld-linux-x86-64.so.2 build/linux/x64/release/bundle/selfprivacy
                EOF
                chmod +x $out/bin/$name
              '';
            };

            build-android-apk = pkgs.stdenv.mkDerivation {
              name = "build-android-apk";
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
              phases = [ "installPhase" ];

              installPhase = ''
                mkdir -p $out/bin
                cat > $out/bin/$name <<EOF
                #!/usr/bin/env bash
                set -euo pipefail

                export PATH="${
                  pkgs.lib.makeBinPath (
                    buildTools
                    ++ buildLibs
                    ++ [
                      pkgs.coreutils
                      pkgs.bash
                    ]
                  )
                }"
                export PKG_CONFIG_PATH="${
                  pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)
                }"
                export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (buildTools ++ buildLibs)}"

                export TMP=\$(mktemp -d)
                export HOME="\$TMP"
                export PUB_CACHE=''\${PUB_CACHE:-"\$HOME/.pub-cache"}

                export JAVA_HOME="${spJava.home}"
                export ANDROID_HOME="${spAndroidSDK.androidsdk}/libexec/android-sdk"
                export ANDROID_SDK_ROOT="${spAndroidSDK.androidsdk}/libexec/android-sdk"
                export ANDROID_NDK_HOME="${spAndroidSDK.androidsdk}/libexec/android-sdk/ndk"

                flutter build apk --release
                EOF
                chmod +x $out/bin/$name
              '';
            };

            build-android-aab = pkgs.stdenv.mkDerivation {
              name = "build-android-aab";
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
              phases = [ "installPhase" ];

              installPhase = ''
                mkdir -p $out/bin
                cat > $out/bin/$name <<EOF
                #!/usr/bin/env bash
                set -euo pipefail

                export PATH="${
                  pkgs.lib.makeBinPath (
                    buildTools
                    ++ buildLibs
                    ++ [
                      pkgs.coreutils
                      pkgs.bash
                    ]
                  )
                }"
                export PKG_CONFIG_PATH="${
                  pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)
                }"
                export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (buildTools ++ buildLibs)}"

                export TMP=\$(mktemp -d)
                export HOME="\$TMP"
                export PUB_CACHE=''\${PUB_CACHE:-"\$HOME/.pub-cache"}

                export JAVA_HOME="${spJava.home}"
                export ANDROID_HOME="${spAndroidSDK.androidsdk}/libexec/android-sdk"
                export ANDROID_SDK_ROOT="${spAndroidSDK.androidsdk}/libexec/android-sdk"
                export ANDROID_NDK_HOME="${spAndroidSDK.androidsdk}/libexec/android-sdk/ndk"

                flutter build appbundle --release
                EOF
                chmod +x $out/bin/$name
              '';
            };

            package-linux-flatpak-sdk =
              let
                commitSDK = "94938f2e7cc692b9c95f64a972e92528598979ff72daf4af8b463c3d8878d7e5";
                commitRuntime = "1937643312594be1a9f3839b7c7c14f9d8fe123653bb03f4df42fa66dd7f917c";
              in
              pkgs.stdenv.mkDerivation rec {
                pname = "${spFlutterPubspec.name}-flatpak-sdk";
                version = "25.08";

                nativeBuildInputs = flatpakTools;

                outputHashMode = "recursive";
                outputHashAlgo = "sha256";
                outputHash = "sha256-+JDuN4zlG6LUIFtZaII5dZfGTiDNYQv0TQ7Wv00fJXc=";

                builder = pkgs.writeShellScript "fetch-flatpak-sdk" ''
                  export HOME=$TMPDIR
                  export FLATPAK_USER_DIR=$HOME/flatpak

                  mkdir -p $out/repo
                  ostree init --repo=$out/repo --mode=archive
                  ostree remote --repo=$out/repo add --set=gpg-verify=false flathub https://dl.flathub.org/repo/
                  ostree pull --repo=$out/repo --mirror --depth=0 flathub runtime/org.freedesktop.Sdk/${shortSystem}/${version}@${commitSDK}
                  ostree pull --repo=$out/repo --mirror --depth=0 flathub runtime/org.freedesktop.Platform/${shortSystem}/${version}@${commitRuntime}
                  ostree summary --repo=$out/repo -u
                '';
              };

            package-linux-flatpak =
              let
                spApplication = self'.packages.build-linux-nix;
                flatpakSDK = self'.packages.package-linux-flatpak-sdk;

                libsecretGit = pkgs.fetchFromGitLab {
                  domain = "gitlab.gnome.org";
                  owner = "GNOME";
                  repo = "libsecret";
                  rev = "0.21.7";
                  hash = "sha256-uN5+P2VkpoLqYVoruVj0/RM8rMNZSFu0VjKWW30bJrE=";
                };

                libjsoncppGit = pkgs.fetchFromGitHub {
                  owner = "open-source-parsers";
                  repo = "jsoncpp";
                  rev = "1.9.7";
                  hash = "sha256-rf8d2UNTVEZhuiyChK2XnUbfGDvsfXnKADhaSp8qBwQ=";
                };
              in
              pkgs.stdenv.mkDerivation rec {
                pname = "${spApplication.name}-flatpak";
                version = flatpakSDK.version;

                nativeBuildInputs = flatpakTools;
                unpackPhase = "true";

                buildPhase = ''
                  export HOME=$TMPDIR
                  export FLATPAK_USER_DIR=$HOME/.local/share/flatpak
                  export FLATPAK_SYSTEM_DIR=$HOME/.local/share/flatpak
                  export XDG_DATA_HOME=$HOME/.local/share
                  mkdir -p $FLATPAK_USER_DIR

                  mkdir -p vendor/build/linux/x64/release/bundle vendor/assets/images/icon
                  cp -pr ${spApplication}/app/selfprivacy/* vendor/build/linux/x64/release/bundle/
                  cp -pr ${libjsoncppGit} vendor/libjsoncpp
                  cp -pr ${libsecretGit} vendor/libsecret

                  cp ${spFlatpakManifestFile} vendor/flatpak.yml
                  # Appstream parsing fails on the logo.svg file for some reason, disable it
                  sed -i -e "23s/-/#-/" -e "30,31s/^[[:space:]]./#/" vendor/flatpak.yml
                  sed -i -e "45s/git/dir/" -e "46s/[^[:space:]].*/path: libsecret/" -e "47s/.*//" vendor/flatpak.yml
                  sed -i -e "55s/git/dir/" -e "56s/[^[:space:]].*/path: libjsoncpp/" -e "57s/.*//" vendor/flatpak.yml

                  cp ${spDesktopFile} vendor/org.selfprivacy.app.desktop
                  cp ${spAppstreamFile} vendor/org.selfprivacy.app.metainfo.xml
                  cp ${spIconPNGFile} vendor/assets/images/icon/logo_android.png
                  #cp ${spIconSVGFile} vendor/assets/images/icon/logo.svg

                  chmod -R +rw vendor/
                  patchelf --set-rpath /app/lib:/usr/lib/x86_64-linux-gnu vendor/build/linux/x64/release/bundle/selfprivacy
                  patchelf --set-interpreter /lib64/ld-linux-x86-64.so.2 vendor/build/linux/x64/release/bundle/selfprivacy

                  flatpak remote-add --user --if-not-exists --no-gpg-verify flathub ${flatpakSDK}/repo
                  flatpak install --user -y flathub org.freedesktop.Sdk/${shortSystem}/${flatpakSDK.version} org.freedesktop.Platform/${shortSystem}/${flatpakSDK.version}
                  flatpak-builder --user --force-clean --disable-cache --disable-rofiles-fuse --repo=flatpak-repo flatpak-build vendor/flatpak.yml
                '';

                installPhase = ''
                  mkdir -p $out
                  flatpak build-bundle flatpak-repo $out/${pname}-${version}.flatpak org.selfprivacy.app
                '';
              };

            package-linux-appimage = pkgs.writeShellApplication {
              name = "package-linux-appimage";
              runtimeInputs = appimageTools;
              text = ''
                if [ -f "build/linux/x64/release/bundle/selfprivacy" ]; then
                  flatpak-builder --force-clean --repo=flatpak-repo flatpak-build flatpak.yml
                  flatpak build-bundle flatpak-repo ${spFlutterPubspec.name}-${spFlutterPubspec.version}.flatpak org.selfprivacy.app
                else
                  echo "No binary to package! Build one using nix run .#build-linux-generic"
                fi
              '';
            };

            package-linux-archive = pkgs.writeShellApplication {
              name = "package-linux-archive";
              runtimeInputs = archiveTools;
              text = ''
                if [ -f "build/linux/x64/release/bundle/selfprivacy" ]; then
                  tar -C build/linux/x64/release/bundle -vacf ${spFlutterPubspec.name}-${spFlutterPubspec.version}.tar.xz .
                else
                  echo "No binary to package! Build one using nix run .#build-linux"
                fi
              '';
            };

            sign-android-standalone = pkgs.writeShellApplication {
              name = "sign-android-standalone-apk";
              runtimeInputs = [ ];
              text = "";
            };
            sign-android-fdroid = pkgs.writeShellApplication {
              name = "sign-android-fdroid-apk";
              runtimeInputs = [ ];
              text = "";
            };
            sign-android-google = pkgs.writeShellApplication {
              name = "sign-android-google-aab";
              runtimeInputs = [ ];
              text = "";
            };
            # sign-macos = null;
            # sign-ios = null;

            deploy-android-google = pkgs.writeShellApplication {
              name = "deploy-android-fdroid-apk";
              runtimeInputs = [ ];
              text = "";
            };

            deploy-android-fdroid = pkgs.writeShellApplication {
              name = "deploy-android-fdroid-apk";
              runtimeInputs = [ ];
              text = "";
            };
            # deploy-macos = null;
            # deploy-ios = null;
          };

          apps = lib.genAttrs spCommands (name: {
            type = "app";
            program = "${self'.packages.${name}}/bin/${name}";
          });

          devShells = {
            analyze = pkgs.mkShell { nativeBuildInputs = analyzeTools; };
            scanner = pkgs.mkShell { nativeBuildInputs = scannerTools; };
            test = pkgs.mkShell { nativeBuildInputs = testTools; };
            sign = pkgs.mkShell { nativeBuildInputs = signTools; };
            build-android = pkgs.mkShell {
              nativeBuildInputs =
                buildTools ++ self'.packages.build-android-apk ++ self'.packages.build-android-aab;
              buildInputs = buildLibs;

              JAVA_HOME = "${spJava.home}";
              ANDROID_HOME = "${spAndroidSDK.androidsdk}/libexec/android-sdk";
              ANDROID_SDK_ROOT = "${spAndroidSDK.androidsdk}/libexec/android-sdk";
              ANDROID_NDK_HOME = "${spAndroidSDK.androidsdk}/libexec/android-sdk/ndk";

              shellHook = ''
                export TMP=$(mktemp -d)
                export HOME="$TMP"
                export PUB_CACHE=''${PUB_CACHE:-"$HOME/.pub-cache"}
              '';
            };
            build-linux = pkgs.mkShell {
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;

              shellHook = ''
                export TMP=$(mktemp -d)
                export HOME="$TMP"
                export PUB_CACHE=''${PUB_CACHE:-"$HOME/.pub-cache"}
              '';
            };

            build-linux-flatpak = pkgs.mkShell {
              nativeBuildInputs = flatpakTools;

              shellHook = ''
                export TMP=$(mktemp -d)
                export HOME="$TMP"
              '';
            };

            #build-ios = pkgs.mkShell { nativeBuildinputs = iosTools; buildInputs = iosLibs };
            build-macos = pkgs.mkShell {
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
            };
            fdroid = pkgs.mkShell { nativeBuildInputs = fdroidTools; };
          };
        };
    };
}
