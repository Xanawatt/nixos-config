{ ... }:

{
  # Swapfile on the ext4 root, sized >= RAM (62 GiB) so a hibernation image always fits.
  # size is in MiB; it must match the existing file exactly or NixOS recreates it
  # (which moves it on disk and invalidates resume_offset below).
  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 64 * 1024;
  }];

  # Partition holding the swapfile (the root fs).
  boot.resumeDevice = "/dev/disk/by-uuid/70980c6d-cc45-407c-bd3d-1496c37c2d72";

  # Physical offset of the swapfile, from:
  #   sudo filefrag -v /var/lib/swapfile | awk '$1=="0:" {print substr($4, 1, length($4)-2)}'
  # Must be updated if the swapfile is ever deleted/recreated.
  boot.kernelParams = [ "resume_offset=42520576" ];
}
