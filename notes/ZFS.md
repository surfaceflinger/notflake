# ZFS on `blahaj`

The root filesystem is tmpfs. [Core mounts](../modules/core/mounts.nix) use
`<hostname>/NixOS` for persistent data. [Host storage](../modules/hosts/blahaj/storage.nix)
sets the ZFS host ID, EFI partition and extra pools.

## Create the system pool

> [!WARNING]
> For a fresh installation only. Set `disk1` and `disk2` to the intended unused
> `/dev/disk/by-id/` paths. This is a stripe: losing either device loses the pool.
> Preview the layout with `-n`, verify both paths, then repeat without `-n` to create it.

```sh
zpool create -n -R /mnt -o ashift=13 \
  -O canmount=off -O mountpoint=none \
  -O acltype=posix -O atime=off -O checksum=blake3 -O compression=zstd \
  -O devices=off -O dnodesize=auto -O normalization=formD -O utf8only=on -O xattr=sa \
  -O encryption=aes-256-gcm -O keyformat=passphrase -O keylocation=prompt \
  blahaj "${disk1:?set disk1}" "${disk2:?set disk2}"
```

`-R /mnt` prefixes mountpoints for this import. Child datasets inherit encryption
from the root dataset. Dataset names remain visible while locked.

## Create the datasets

The [snapshot timers](../modules/core/zfs.nix) select mounted filesystems with
`com.sun:auto-snapshot=true`. Enable it on the pool's root dataset. `/nix` and
`/var/log` opt out. Parents with `canmount=off` pass their mountpoints on to
children while leaving `/`, `/etc` and `/var` on tmpfs.

```sh
zfs set com.sun:auto-snapshot=true blahaj
zfs create -o canmount=off -o mountpoint=/ blahaj/NixOS
zfs create -o canmount=off blahaj/NixOS/etc
zfs create -o canmount=off blahaj/NixOS/etc/NetworkManager
zfs create blahaj/NixOS/etc/NetworkManager/system-connections
zfs create blahaj/NixOS/etc/lact
zfs create blahaj/NixOS/etc/nixos
zfs create blahaj/NixOS/etc/ssh
zfs create blahaj/NixOS/home
zfs create -o com.sun:auto-snapshot=false blahaj/NixOS/nix
zfs create -o canmount=off blahaj/NixOS/var
zfs create blahaj/NixOS/var/cache
zfs create blahaj/NixOS/var/lib
zfs create -o com.sun:auto-snapshot=false blahaj/NixOS/var/log
```

Games use separate datasets with explicit mountpoints:

| Dataset | Mountpoint | Automatic snapshots |
| --- | --- | --- |
| `blahaj/Games` | `/vol/blahaj/Games` | Inherited from `blahaj` (on) |
| `smolhaj/Games` | `/vol/Games` | Inherited from `smolhaj` (off) |

## Verify after boot

```sh
zfs list -r -t filesystem -o name,canmount,mounted,mountpoint,com.sun:auto-snapshot blahaj/NixOS
zfs get -o name,property,value,source com.sun:auto-snapshot,com.sun:auto-snapshot:daily blahaj/NixOS/home blahaj/NixOS/var/lib
systemctl list-timers 'zfs-snapshot-*'
zfs list -r -t snapshot -o name,creation -s creation blahaj/NixOS/home blahaj/NixOS/var/lib
```

`home` and `var/lib` should be mounted and inherit `true` from `blahaj`. An
interval-specific property such as `com.sun:auto-snapshot:daily` takes precedence
when set. After the first timer fires, check for a fresh snapshot of each dataset.
