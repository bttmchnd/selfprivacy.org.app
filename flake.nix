{
  nixConfig.bash-prompt = "\[selfprivacy\]$ ";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    #nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nix-appimage.url = "github:ralismark/nix-appimage";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      #nixpkgs-unstable,
      flake-parts,
      nix-appimage,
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

<<<<<<< Updated upstream
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          config.android_sdk.accept_license = true;
        };

        spFlutter = pkgs.flutter335;

        androidComposition = pkgs.androidenv.composeAndroidPackages {
          platformToolsVersion = "34.0.5";
          buildToolsVersions = [ "34.0.0" ];
          platformVersions = [
            "34"
            "33"
            "32"
            "31"
            "30"
=======
          buildTools = with pkgs; [
            spFlutter
            spFlutter.dart
            spAndroidSDK.androidsdk
            spJava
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
>>>>>>> Stashed changes
          ];

          buildLibs =
            (if pkgs.stdenv.isLinux then with pkgs; [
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
              libsecret] else []);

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
            flatpak-builder
          ];

          archiveTools = with pkgs; [
            gnutar xz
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
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;

            config = {
              allowUnfree = true;
              android_sdk.accept_license = true;
            };

            overlays = [
              # (final: prev: {
              #   pkgs-unstable = import nixpkgs-unstable {
              #     inherit system;

              #     config = {
              #       allowUnfree = true;
              #       android_sdk.accept_license = true;
              #     };
              #   };
              # })
            ];
          };

          packages = {
            default = self'.packages.release;

            release = spFlutter.buildFlutterApplication rec {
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

            run-tests = pkgs.writeShellApplication {
              name = "run-tests";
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

            build-linux = pkgs.stdenv.mkDerivation {
              name = "build-linux";
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
              phases = [ "installPhase" ];

              installPhase = ''
                mkdir -p $out/bin
                cat > $out/bin/$name <<EOF
                #!/usr/bin/env bash
                set -euo pipefail

                export PATH="${pkgs.lib.makeBinPath (buildTools ++ buildLibs ++ [ pkgs.coreutils pkgs.bash ])}"
                export PKG_CONFIG_PATH="${pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)}"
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

                export PATH="${pkgs.lib.makeBinPath (buildTools ++ buildLibs ++ [ pkgs.coreutils pkgs.bash ])}"
                export PKG_CONFIG_PATH="${pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)}"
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

                export PATH="${pkgs.lib.makeBinPath (buildTools ++ buildLibs ++ [ pkgs.coreutils pkgs.bash ])}"
                export PKG_CONFIG_PATH="${pkgs.lib.makeSearchPathOutput "dev" "lib/pkgconfig" (buildTools ++ buildLibs)}"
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

            package-linux-flatpak = pkgs.writeShellApplication {
              name = "package-linux-flatpak";
              runtimeInputs = flatpakTools;
              text = ''
                if [ -f "build/linux/x64/release/bundle/selfprivacy" ]; then
                  flatpak-builder --force-clean --repo=flatpak-repo flatpak-build flatpak.yml
                  flatpak build-bundle flatpak-repo ${spFlutterPubspec.name}-${spFlutterPubspec.version}.flatpak org.selfprivacy.app
                else
                  echo "No binary to package! Build one using nix run .#build-linux"
                fi
              '';
            };

            package-linux-appimage = nix-appimage.bundlers.${system}.default (
              pkgs.symlinkJoin {
                name = "${spFlutterPubspec.name}";
                paths = [ self'.packages.release ];
                nativeBuildInputs = [ pkgs.makeWrapper ];
                postBuild = ''
                  wrapProgram $out/bin/${spFlutterPubspec.name} \
                    --prefix LD_LIBRARY_PATH : "/usr/lib:/usr/lib/x86_64-linux-gnu:/usr/lib64"
                  '';
              }
            );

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

            sign-android-standalone-apk = pkgs.writeShellApplication {
              name = "sign-android-standalone-apk";
              runtimeInputs = [ ];
              text = "";
            };
            sign-android-fdroid-apk = pkgs.writeShellApplication {
              name = "sign-android-fdroid-apk";
              runtimeInputs = [ ];
              text = "";
            };
            sign-android-google-apk = pkgs.writeShellApplication {
              name = "sign-android-google-apk";
              runtimeInputs = [ ];
              text = "";
            };
            sign-android-google-aab = pkgs.writeShellApplication {
              name = "sign-android-google-aab";
              runtimeInputs = [ ];
              text = "";
            };
            # sign-macos = null;
            # sign-ios = null;

            deploy-android-fdroid-apk = pkgs.writeShellApplication {
              name = "deploy-android-fdroid-apk";
              runtimeInputs = [ ];
              text = "";
            };
            deploy-android-fdroid-repo = pkgs.writeShellApplication {
              name = "deploy-android-fdroid-repo";
              runtimeInputs = [ ];
              text = "";
            };
            # deploy-macos = null;
            # deploy-ios = null;
          };

          apps = {
            run-test = {
              type = "app";
              program = "${self'.packages.run-tests}/bin/run-tests";
            };
            run-analyze = {
              type = "app";
              program = "${self'.packages.run-analyze}/bin/run-analyze";
            };
            run-scanner = {
              type = "app";
              program = "${self'.packages.run-scanner}/bin/run-scanner";
            };

            package-linux-flatpak = {
              type = "app";
              program = "${self'.packages.package-linux-flatpak}/bin/package-linux-flatpak";
            };
            package-linux-appimage = {
              type = "app";
              program = "${self'.packages.package-linux-appimage}/bin/package-linux-appimage";
            };
            package-linux-archive = {
              type = "app";
              program = "${self'.packages.package-linux-archive}/bin/package-linux-archive";
            };

            build-linux = {
              type = "app";
              program = "${self'.packages.build-linux}/bin/build-linux";
            };
            build-android-apk = {
              type = "app";
              program = "${self'.packages.build-android-apk}/bin/build-android-apk";
            };
            build-android-aab = {
              type = "app";
              program = "${self'.packages.build-android-aab}/bin/build-android-aab";
            };
            # build-macos = null;
            # build-ios = null;

            sign-android-standalone-apk = {
              type = "app";
              program = "${self'.packages.sign-android-standalone-apk}/bin/sign-android-standalone-apk";
            };
            sign-android-fdroid-apk = {
              type = "app";
              program = "${self'.packages.sign-android-fdroid-apk}/bin/sign-android-fdroid-apk";
            };
            sign-android-google-apk = {
              type = "app";
              program = "${self'.packages.sign-android-google-apk}/bin/sign-android-google-apk";
            };
            sign-android-google-aab = {
              type = "app";
              program = "${self'.packages.sign-android-google-aab}/bin/sign-android-google-aab";
            };
            # sign-macos = null;
            # sign-ios = null;

            deploy-android-fdroid-apk = {
              type = "app";
              program = "${self'.packages.deploy-android-fdroid-apk}/bin/deploy-android-fdroid-apk";
            };
            deploy-android-fdroid-repo = {
              type = "app";
              program = "${self'.packages.deploy-android-fdroid-repo}/bin/deploy-android-fdroid-repo";
            };
            # deploy-macos = null;
            # deploy-ios = null;
          };

          devShells = {
            analyze = pkgs.mkShell { nativeBuildInputs = analyzeTools; };
            scanner = pkgs.mkShell { nativeBuildInputs = scannerTools; };
            test = pkgs.mkShell { nativeBuildInputs = testTools; };
            sign = pkgs.mkShell { nativeBuildInputs = signTools; };
            build-android = pkgs.mkShell {
              nativeBuildInputs = buildTools ++ self'.packages.build-android-apk ++ self'.packages.build-android-aab;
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
              nativeBuildInputs = buildTools ++ flatpakTools ++ self'.packages.build-linux;
              buildInputs = buildLibs;

              shellHook = ''
                export TMP=$(mktemp -d)
                export HOME="$TMP"
                export PUB_CACHE=''${PUB_CACHE:-"$HOME/.pub-cache"}
              '';
            };
            #ios = pkgs.mkShell { nativeBuildinputs = iosTools; buildInputs = iosLibs };
            build-macos = pkgs.mkShell {
              nativeBuildInputs = buildTools;
              buildInputs = buildLibs;
            };
            fdroid = pkgs.mkShell { nativeBuildInputs = fdroidTools; };
          };
        };
    };
}
