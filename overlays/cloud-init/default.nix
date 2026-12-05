self: super: {
  cloud-init = super.cloud-init.overrideAttrs (old: {
    doCheck = false;
    patches = (old.patches or [ ]) ++ [
      ./zfs-zpool-status.patch
    ];
  });
}
