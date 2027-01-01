{
  linuxManualConfig,
  fetchFromGitHub,
  ubootTools,
  ...
}:
(linuxManualConfig {
  src = fetchFromGitHub {
    owner = "simonswine";
    repo = "linux-rockchip";
    rev = "0ea35c7e5a2302ec7267f688653e6ac3bf23d09f";
    hash = "sha256-bwgDHda3xwvZjMolq/18LwZALB+gymhAFzEhrOXAttU=";
  };
  version = "6.1.197-rockchip";
  modDirVersion = "6.1.197-rockchip";
  extraMeta.branch = "6.1";
  features.efiBootStub = true;
  # this is from https://raw.githubusercontent.com/Joshua-Riek/linux-rockchip/ffa29fd4b815ff04b78e9f850ac42c6b7011ad17/debian.rockchip/config/config.common.ubuntu
  # then a docker container is used to make oldconfig
  # with modules
  # aes aes_generic blowfish twofish serpent cbc xts lrw sha1 sha256 sha512 af_alg algif_skcipher xts ecb
  # dm_mod dm_crypt cryptd input_leds
  # $ docker run -t -i -v $(pwd):/app --workdir /app debian
  # $ apt-get update && apt-get -y install build-essential bc kmod cpio flex libncurses5-dev libelf-dev libssl-dev dwarves bison git vim
  configfile = ./config;
  allowImportFromDerivation = true;
}).overrideAttrs
  (
    finalAttrs: previousAttrs: {
      nativeBuildInputs = previousAttrs.nativeBuildInputs ++ [
        ubootTools
      ];
    }
  )
