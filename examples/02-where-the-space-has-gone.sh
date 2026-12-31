df -h                                     # which disk is full
sudo du -xh --max-depth=1 / | sort -h     # which folder; then go deeper
sudo ncdu -x /                            # the same, but convenient
