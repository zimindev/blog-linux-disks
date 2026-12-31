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
