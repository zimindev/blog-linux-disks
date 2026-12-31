sudo blkid /dev/sdb1             # find out the UUID
sudo findmnt --verify            # check the file
sudo systemctl daemon-reload && sudo mount -a
