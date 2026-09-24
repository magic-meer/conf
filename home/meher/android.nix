{lib, pkgs, ...}:

let
  # nixpkgs' androidenv, pre-composed. Requires
  # nixpkgs.config.android_sdk.accept_license = true, which is set in
  # system/jinnnn/packages.nix (nixpkgs config only exists at system level).
  androidEnv = pkgs.androidenv.androidPkgs;

  buildTools = builtins.head androidEnv.build-tools;
  platform37 = builtins.head (builtins.filter (p: lib.hasPrefix "android-sdk-platforms-37" p.name) androidEnv.platforms);
  platformTools = androidEnv.platform-tools;

  licenseFile = pkgs.writeText "android-sdk-license" ''
    24333f8a63b6825ea9c5514f83c2829b004d1fee
    d56f5187479451eabf01fb78af6dfcb131a6481e
    24333f8a63b6825ea9c5514f83c2829b004d1fee
  '';

  # Lean SDK: only what the KMP project needs (API 37 + build-tools 37.0.0 +
  # platform-tools), avoiding the multi-GB emulator/system images that
  # androidPkgs.androidsdk pulls in. Components are autoPatchelfHook-patched by
  # nixpkgs, so they run on NixOS. $out is the SDK root, so ANDROID_HOME can
  # point straight at it.
  androidSdk = pkgs.runCommand "android-sdk" { } ''
    mkdir -p $out
    cp -rl ${buildTools}/libexec/android-sdk/. $out/
    cp -rl ${platform37}/libexec/android-sdk/. $out/
    cp -rl ${platformTools}/libexec/android-sdk/. $out/
    mkdir -p $out/licenses
    cp ${licenseFile} $out/licenses/android-sdk-license
  '';

  jdk = "${pkgs.jdk25}/lib/openjdk";
in {
  home.packages = [
    platformTools
    buildTools
  ];

  home.sessionVariables = {
    ANDROID_HOME = toString androidSdk;
    ANDROID_SDK_ROOT = toString androidSdk;
    ANDROID_USER_HOME = "$HOME/.android";
    # Stops the Kotlin wrapper from provisioning its own JRE/JDK.
    KOTLIN_CLI_JAVA_HOME = jdk;
    JAVA_HOME = jdk;
  };
}
