{
  description = "Development shell for oc2r";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in
    {
      devShells = forAllSystems (pkgs:
        let
          jdk17 = pkgs.temurin-bin-17;
          jdk21 = pkgs.temurin-bin-21;
          gradleToolchains = "${jdk21},${jdk17}";
          gradleToolchainEnv = "JAVA21_HOME,JAVA17_HOME";
          guiLibs = with pkgs; [
            alsa-lib
            libGL
            libX11
            libXcursor
            libXext
            libXfixes
            libXi
            libXinerama
            libXrandr
            libXrender
            libXtst
            libpulseaudio
            stdenv.cc.cc.lib
            udev
            wayland
          ];
          guiLibraryPath = pkgs.lib.makeLibraryPath guiLibs;
        in
        {
          default = pkgs.mkShell {
            hardeningDisable = [ "format" ];

            packages = [
              pkgs.file
              pkgs.glfw
              pkgs.squashfsTools
              pkgs.wget
              pkgs.unzip
              pkgs.bc
              jdk17
              jdk21
              pkgs.perl
            ];

            shellHook = ''
              export JAVA17_HOME="${jdk17}"
              export JAVA21_HOME="${jdk21}"
              export JAVA_HOME="${jdk21}"
              export LD_LIBRARY_PATH="${guiLibraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
              export ORG_GRADLE_JAVA_INSTALLATIONS_FROM_ENV="${gradleToolchainEnv}"
              export ORG_GRADLE_JAVA_INSTALLATIONS_PATHS="${gradleToolchains}"
              if [ -n "$GRADLE_OPTS" ]; then
                export GRADLE_OPTS="$GRADLE_OPTS -Dorg.gradle.java.installations.fromEnv=${gradleToolchainEnv} -Dorg.gradle.java.installations.paths=${gradleToolchains}"
              else
                export GRADLE_OPTS="-Dorg.gradle.java.installations.fromEnv=${gradleToolchainEnv} -Dorg.gradle.java.installations.paths=${gradleToolchains}"
              fi

              echo "JAVA_HOME=$JAVA_HOME"
              echo "Gradle toolchains: $ORG_GRADLE_JAVA_INSTALLATIONS_PATHS"
            '';
          };
        });
    };
}
