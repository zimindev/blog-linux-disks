# Linux Disks: Free Space, Partitions, mount and fstab 💽

![Linux Disks: Free Space, Partitions, mount and fstab](cover.png)

> Find what fills the disk with df and du, format and mount a new drive, write fstab by UUID, enlarge a partition and check health.

📖 Read on the blog: [blog.zimin.dev/linux-disk-space-mount-fstab-df-du-lsblk](https://blog.zimin.dev/linux-disk-space-mount-fstab-df-du-lsblk/)

▶️ Live demo: [zimindev.github.io/blog-linux-disks](https://zimindev.github.io/blog-linux-disks/)

Hi, friends! "No space left on device" always comes at the wrong time. Let's see where the space goes and how to connect a new disk. In the demo we make a disk out of an ordinary file, so formatting is not scary.

```bash
# a "disk" of 40 MB
truncate -s 40M disk.img
mkfs.ext4 -q -L photos disk.img
sudo mkdir -p /mnt/photos
sudo mount -o loop disk.img /mnt/photos
sudo chown friend /mnt/photos
df -h /mnt/photos
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS

# fill it up
mkdir /mnt/photos/{2025,2026}
fallocate -l 8M /mnt/photos/2025/a.raw
head -c 60M /dev/zero > /mnt/photos/2026/b.raw
df -h /mnt/photos | tail -1

# who is guilty
du -h --max-depth=1 /mnt/photos 2>/dev/null | sort -h | tail -3
rm /mnt/photos/2026/b.raw

# make the disk larger without losing the data
sudo umount /mnt/photos
truncate -s 80M disk.img
e2fsck -fp disk.img
resize2fs disk.img 2>&1 | grep now
sudo mount -o loop disk.img /mnt/photos
df -h /mnt/photos | tail -1
ls /mnt/photos/2025

# a line for fstab
echo "UUID=$(sudo blkid -s UUID -o value disk.img) /mnt/photos ext4 defaults,nofail 0 2"
```

## Where the space has gone

```bash
df -h                                     # which disk is full
sudo du -xh --max-depth=1 / | sort -h     # which folder; then go deeper
sudo ncdu -x /                            # the same, but convenient
```

Usually guilty:

```bash
sudo journalctl --vacuum-size=200M        # logs of the system
sudo apt clean                            # downloaded packages; pacman -Sc in Arch
docker system df                          # images and containers
```

Before `docker system prune` read what it is going to delete.

## df says "full" and du does not see it

- A deleted file is still open in some program: `sudo lsof +L1`. Restart the program.
- The names have run out, not the space: `df -i`. Millions of tiny files in a cache or sessions.
- Files lie **under** a mounted disk: it covered the old folder.
- In ext4 5% is kept for root.

## A new disk

```bash
lsblk -f                         # find it by size, for example /dev/sdb
sudo parted /dev/sdb mklabel gpt mkpart data ext4 1MiB 100%
sudo mkfs.ext4 -L data /dev/sdb1
sudo mkdir /mnt/data && sudo mount /dev/sdb1 /mnt/data
```

`mkfs` erases everything. Look at `lsblk` once more before pressing Enter: `sda` and `sdb` can change places after a restart.

## So that it connects by itself

`/etc/fstab`:

```text
UUID=1c2f…  /mnt/data  ext4  defaults,nofail,noatime  0  2
```

```bash
sudo blkid /dev/sdb1             # find out the UUID
sudo findmnt --verify            # check the file
sudo systemctl daemon-reload && sudo mount -a
```

Always check with `mount -a` before a restart. With a mistake in `fstab` and without `nofail` a server will not boot, and you will have to look for a console.

## Cannot disconnect

```bash
sudo umount /mnt/data            # target is busy
sudo lsof +f -- /mnt/data        # who holds it
```

Often it is you yourself: the terminal is open in this folder. Do `cd ~`. Before pulling out a flash drive always do `umount`: a part of the data may still be in memory.

## The disk on a server has become larger

You bought more space from the hoster, and the partition is still the old size:

```bash
sudo growpart /dev/vda 1
sudo resize2fs /dev/vda1         # ext4; for XFS: xfs_growfs /
```

Both work without stopping. But make a snapshot first.

## Which file system

- **ext4**: reliable and ordinary. If in doubt, take it.
- **XFS**: large files and servers. It cannot become smaller.
- **Btrfs**: snapshots and compression. Convenient on a desktop.
- **exFAT**: a flash drive for Windows, Mac and Linux.

## Is the disk healthy

```bash
sudo smartctl -a /dev/sda        # the package smartmontools
sudo dmesg -T | grep -iE 'i/o error|ata.*fail'
```

Growing `Reallocated_Sector_Ct` or errors in the log mean: copy the data today and buy a new one.

## RAID is not a backup

It saves you from the death of a disk, but not from `rm`, a virus or a fire. A copy must lie on another device and, better, in another place.

## Code examples

The demo is in `index.html`, `style.css` and `script.js`. It runs a real Linux in the browser with [v86](https://github.com/copy/v86) and the system from [blog-linux-playground](https://github.com/zimindev/blog-linux-playground). All snippets from the article as separate files:

- [01-intro.sh](examples/01-intro.sh)
- [02-where-the-space-has-gone.sh](examples/02-where-the-space-has-gone.sh)
- [03-where-the-space-has-gone.sh](examples/03-where-the-space-has-gone.sh)
- [04-a-new-disk.sh](examples/04-a-new-disk.sh)
- [05-so-that-it-connects-by-itself.txt](examples/05-so-that-it-connects-by-itself.txt)
- [06-so-that-it-connects-by-itself.sh](examples/06-so-that-it-connects-by-itself.sh)
- [07-cannot-disconnect.sh](examples/07-cannot-disconnect.sh)
- [08-the-disk-on-a-server-has-become-larger.sh](examples/08-the-disk-on-a-server-has-become-larger.sh)
- [09-is-the-disk-healthy.sh](examples/09-is-the-disk-healthy.sh)

---

Author: [Sasha Zimin](https://zimin.dev) · Blog: [blog.zimin.dev](https://blog.zimin.dev)
