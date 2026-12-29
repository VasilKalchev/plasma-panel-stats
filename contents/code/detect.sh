#!/bin/sh
# Finds the hardware the widget shows by default. Prints key=value lines, and
# leaves a line out when there is nothing to report:
#
#     disk=<file system UUID>             the one that holds the home folder
#     diskTemp=lmsensors/<chip>/temp1     the drive under that file system
#     net=<interface>                     the one with the default route
#
# The values are the ids that ksystemstats uses in its sensor names.
export LC_ALL=C
PATH=$PATH:/usr/sbin:/sbin

uuid=$(findmnt -vno UUID -T "$HOME" 2>/dev/null | head -n1)
[ -n "$uuid" ] && echo "disk=$uuid"

# From the partition down to the drive, through LUKS or LVM if there is any.
source=$(findmnt -vno SOURCE -T "$HOME" 2>/dev/null | head -n1)
drive=$(lsblk -srno NAME,TYPE "$source" 2>/dev/null | awk '$2 == "disk" { print $1; exit }')

# The chip name is built the way lm_sensors does it: nvme-pci-0100, drivetemp-scsi-1-0.
for hwmon in "/sys/block/$drive/device"/hwmon[0-9]* "/sys/block/$drive/device"/hwmon/hwmon[0-9]*; do
    [ -n "$drive" ] && [ -r "$hwmon/name" ] || continue
    case $(cat "$hwmon/name") in
        nvme)
            # .../0000:01:00.0/nvme/nvme0: domain, bus, slot and function in hex
            pci=$(readlink -f "/sys/block/$drive/device/device")
            IFS=:. read -r domain bus slot fn <<X
${pci##*/}
X
            chip=$(printf 'nvme-pci-%04x' $(((0x$domain << 16) + (0x$bus << 8) + (0x$slot << 3) + 0x$fn)))
            ;;
        drivetemp)
            scsi=$(readlink -f "/sys/block/$drive/device")
            IFS=: read -r host channel target lun <<X
${scsi##*/}
X
            chip=$(printf 'drivetemp-scsi-%d-%x' "$host" $(((channel << 8) + (target << 4) + lun)))
            ;;
        *) continue ;;
    esac
    echo "diskTemp=lmsensors/$chip/temp1"
    break
done

net=$(ip route show default 2>/dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
[ -n "$net" ] && echo "net=$net"
exit 0
