sudo smartctl -a /dev/sda        # the package smartmontools
sudo dmesg -T | grep -iE 'i/o error|ata.*fail'
