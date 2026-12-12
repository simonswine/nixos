{
  lib,
  rustPlatform,
  fetchFromGitHub,
  python3,
}:

rustPlatform.buildRustPackage rec {
  pname = "rustanka";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "grafana";
    repo = "rustanka";
    rev = "v${version}";
    hash = "sha256-mFsNbpe4Y8f4YETvyhyFAij9HuuhRUMJRvv+YZ3MH/w=";
  };

  patches = [ ./typed-lists.patch ];

  nativeBuildInputs = [ python3 ];

  # Backport https://github.com/kube-rs/kube/pull/2194 until kube-core ships
  # null-tolerant aggregated discovery and rustanka updates its dependency.
  # Patch the writable vendor copy, leaving the fixed-output cargoDeps intact.
  postPatch = ''
    kubeCore="$cargoDepsCopy/source-registry-0/kube-core-4.2.0"
    patch -d "$kubeCore" -p1 < ${./kube-core-null-verbs.patch}
    python3 - "$kubeCore" <<'PY'
    import hashlib
    import json
    import pathlib
    import sys

    crate = pathlib.Path(sys.argv[1])
    checksum_file = crate / ".cargo-checksum.json"
    checksums = json.loads(checksum_file.read_text())
    source = "src/discovery/v2.rs"
    checksums["files"][source] = hashlib.sha256((crate / source).read_bytes()).hexdigest()
    checksum_file.write_text(json.dumps(checksums))
    PY
  '';

  # Release archives retain the placeholder Cargo version; build.rs uses this
  # package version when Git metadata is unavailable in the Nix sandbox.
  preBuild = ''
    substituteInPlace cmds/rtk/Cargo.toml \
      --replace-fail 'version = "0.1.0"' 'version = "${version}"'
    substituteInPlace Cargo.lock \
      --replace-fail $'name = "rtk"\nversion = "0.1.0"' $'name = "rtk"\nversion = "${version}"'
  '';

  cargoHash = "sha256-vDNqGV3AGWidUih/GxA5wFYBS5W7iitHkhAYbfdfI98=";
  cargoBuildFlags = [
    "-p"
    "rtk"
    "--features"
    "kube/socks5"
  ];
  doCheck = true;
  checkPhase = ''
    runHook preCheck
    cargo test --offline --release -p rtk-jsonnet-jrsonnet --lib native_function_tests
    cargo test --offline --release -p rtk-environments --lib export::process::tests
    runHook postCheck
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/rtk" --version)" = "rtk ${version}"
    runHook postInstallCheck
  '';

  meta = {
    description = "Rust implementation of Tanka for Kubernetes deployments";
    homepage = "https://github.com/grafana/rustanka";
    changelog = "https://github.com/grafana/rustanka/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "rtk";
  };
}
