{
  description = "terminallyill";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }: 
    let
      pkgs = import nixpkgs { 
        system = "x86_64-linux";
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
          };
        };
      androidPkgs = pkgs.androidenv.composeAndroidPackages {
        cmdLineToolsVersion = "19.0";
        platformToolsVersion = "36.0.0";
        platformVersions = [ "33" "36" ];
        buildToolsVersions = [ "36.0.0" "35.0.0" ];
        includeNDK = true;
        ndkVersions = [ "27.1.12297006" "27.0.12077973" ];
        includeEmulator = false;
        includeSystemImages = false;
        includeSources = true;
        includeCmake = true;
        cmakeVersions = [ "3.22.1" ];
        abiVersions = [ "arm64-v8a" ];
      };
    in {
      devShells.x86_64-linux.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          flutter
          dart
          git
          curl
          wget
          unzip
          coreutils
          qrencode
          openjdk17
          cmake
          ninja
          pkg-config
          gtk3
          mesa
          mesa-demos
          libglvnd
          egl-wayland
          xorg.libX11
          androidPkgs.androidsdk
          androidPkgs.ndk-bundle
          androidPkgs.platform-tools
        ];

        ANDROID_HOME = "${androidPkgs.androidsdk}/libexec/android-sdk";
        ANDROID_SDK_ROOT = "${androidPkgs.androidsdk}/libexec/android-sdk";
        ANDROID_NDK_HOME = "${androidPkgs.ndk-bundle}/libexec/android-sdk/ndk/27.0.12077973";
        JAVA_HOME = pkgs.openjdk17;
        EDITOR = "/usr/bin/nvim";

        shellHook = ''
          unset SOURCE_DATE_EPOCH
          
          BLE_DIR_NAME="ble-nightly"
          if [ ! -d "$BLE_DIR_NAME" ]; then
            ${pkgs.curl}/bin/curl -L https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz \
              | ${pkgs.gnutar}/bin/tar xJf -
          fi
          source "$BLE_DIR_NAME/ble.sh"

          export PATH=$PATH:$ANDROID_HOME/cmdline-tools/19.0/bin:$ANDROID_HOME/platform-tools:$ANDROID_NDK_HOME
          export PKG_CONFIG_PATH=$PKG_CONFIG_PATH:${pkgs.glib.dev}/lib/pkgconfig:${pkgs.sysprof.dev}/lib/pkgconfig
          export FLUTTER_SUPPRESS_ANALYTICS=true
          export ANDROID_SDK_LICENSES_ACCEPTED=true

          flutter config --enable-web >/dev/null 2>&1

          alias flutter-web="flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0"
          alias flutter-web-qr='qrencode -t ansiutf8 "http://$(hostname -I | awk "{print \$1}"):8080"'
          alias flutter-linux="flutter run -d linux"
          alias flutter-windows="flutter run -d windows"
          alias flutter-android="flutter run -d Pixel"
          alias flutter-android-install="flutter build apk && adb install build/app/outputs/flutter-apk/app-release.apk"
          alias flutter-android-debug-install="flutter build apk --debug && adb install -r build/app/outputs/flutter-apk/app-debug.apk"

          echo "
          ---------------------------------------------------
          Flutter Dev Shell Ready!
          Flutter:            $(flutter --version | head -n1)
          Dart:               $(dart --version 2>&1 | head -n1)
          Java:               $(java -version 2>&1 | head -n1)
          Platform:           Android SDK 36 (NDK 27)
          SDK:                $ANDROID_SDK_ROOT
          NDK:                $ANDROID_NDK_HOME
          ---------------------------------------------------
          "

          if command -v adb >/dev/null 2>&1; then
            adb start-server >/dev/null 2>&1
            connected_devices=$(adb devices | awk 'NR>1 && $2=="device"{print $1}')
            if [ -n "$connected_devices" ]; then
              echo "✅ Existing ADB device(s) connected:"
              echo "$connected_devices"
            else
              echo "→ No devices detected. Trying USB and wireless debugging..."
              usb_device=$(adb devices | awk 'NR>1 && $2=="device"{print $1}')
              if [ -n "$usb_device" ]; then
                echo "✅ Connected via USB: $usb_device"
              else
                adb connect 192.168.1.142:38047 >/dev/null 2>&1
                wifi_device=$(adb devices | awk 'NR>1 && $2=="device"{print $1}')
                if [ -n "$wifi_device" ]; then
                  echo "✅ Connected via Wi-Fi: $wifi_device"
                else
                  echo "⚠️  Could not connect via USB or Wi-Fi. Ensure device is on same LAN, USB debugging enabled, and wireless debugging enabled."
                fi
              fi
            fi
          else
            echo "⚠️  adb not found in PATH."
          fi
        '';
      };
    };
}
