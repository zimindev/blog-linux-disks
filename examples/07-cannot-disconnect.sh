sudo umount /mnt/data            # target is busy
sudo lsof +f -- /mnt/data        # who holds it
