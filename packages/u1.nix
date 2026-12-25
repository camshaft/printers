{pkgs, src}: let
  revision = src.rev;
  version = builtins.substring 0 12 revision;
  mkMcu = name: pkgs.stdenvNoCC.mkDerivation {
    pname = "u1-klipper-${name}";
    inherit version src;
    nativeBuildInputs = [pkgs.gcc-arm-embedded pkgs.python3 pkgs.binutils];
    dontConfigure = true;
    dontFixup = true;
    postPatch = ''
      patchShebangs scripts
      # A source archive has no Git metadata. Preserve the vendor's version
      # reporting function but give our offline build a distinct, stable ID.
      substituteInPlace scripts/buildcommands.py \
        --replace-fail 'version = git_version()' 'version = "u1-nix-${revision}"' \
        --replace-fail 'btime = time.strftime("%Y%m%d_%H%M%S")' 'btime = "pinned"' \
        --replace-fail 'hostname = socket.gethostname()' 'hostname = "nix"'
    '';
    buildPhase = ''
      runHook preBuild
      cp lava/${name}_config .config
      make CROSS_PREFIX=arm-none-eabi- CPP=arm-none-eabi-cpp
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp out/klipper.bin "$out/${name}.bin"
      cp out/klipper.elf out/klipper.dict .config "$out/"
      echo ${revision} > "$out/source-revision"
      arm-none-eabi-gcc --version > "$out/toolchain-version"
      runHook postInstall
    '';
  };
  host = pkgs.pkgsCross.aarch64-multiplatform.stdenv.mkDerivation {
    pname = "u1-klipper-chelper";
    inherit version src;
    dontConfigure = true;
    buildPhase = ''
      runHook preBuild
      make -C klippy/chelper CC="$CC"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/klippy/chelper"
      cp klippy/chelper/c_helper.so "$out/klippy/chelper/"
      echo ${revision} > "$out/source-revision"
      "$CC" --version > "$out/toolchain-version"
      runHook postInstall
    '';
  };
in {
  u1-klipper-source = pkgs.runCommand "u1-klipper-source-${version}" {} ''
    mkdir -p "$out"
    cp -r ${src}/. "$out/"
  '';
  u1-klipper-configuration = pkgs.runCommand "u1-klipper-configuration-${version}" {} ''
    mkdir -p "$out"
    cp ${src}/lava/*.cfg ${src}/lava/*_config "$out/"
    echo ${revision} > "$out/source-revision"
  '';
  u1-klipper-mainboard = mkMcu "at32f403a";
  u1-klipper-toolhead = mkMcu "at32f415";
  u1-klipper-chelper = host;
}
