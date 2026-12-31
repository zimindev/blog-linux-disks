lsblk -f                         # find it by size, for example /dev/sdb
sudo parted /dev/sdb mklabel gpt mkpart data ext4 1MiB 100%
sudo mkfs.ext4 -L data /dev/sdb1
sudo mkdir /mnt/data && sudo mount /dev/sdb1 /mnt/data
