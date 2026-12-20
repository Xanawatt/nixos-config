# Secondary NTFS data drives.
{ ... }:

let
  ntfsOpts = [
    "uid=1000"            # xanawatt
    "gid=100"             # users
    "windows_names"       # refuse filenames Windows can't handle
    "nofail"              # don't block boot if a drive is missing or dirty
    "x-systemd.device-timeout=10s"
  ];
in
{
  fileSystems."/mnt/kumiko" = {
    device = "/dev/disk/by-uuid/14F6FA6AF6FA4C0C";  # sda2, label "Kumiko"
    fsType = "ntfs3";
    options = ntfsOpts;
  };

  fileSystems."/mnt/scratch" = {
    device = "/dev/disk/by-uuid/AEE04C67E04C37BB";  # nvme1n1p2, label "Scratch"
    fsType = "ntfs3";
    options = ntfsOpts;
  };
}
