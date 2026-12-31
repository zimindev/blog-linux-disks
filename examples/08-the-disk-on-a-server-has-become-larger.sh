sudo growpart /dev/vda 1
sudo resize2fs /dev/vda1         # ext4; for XFS: xfs_growfs /
