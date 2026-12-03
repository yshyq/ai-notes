#!/bin/bash

if [ $UID -ne 0 ]; then
    echo "ERROR: are you root?"
    exit 1
fi

result=`mktemp`

# Retrieve all block devices
lsblk -oNAME,MOUNTPOINT | grep sd | grep -v sda > $result
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to lsblk"
    rm $result
    exit 1
fi

idx=1

while read line; do
    device=`echo $line | awk '{ print $1 }'`
    mp=`echo $line | awk '{ print $2 }'`

    #If Mount Point is NULL
    if [ -z "$mp" -o "$mp" = "" ]; then
       # only have one partition
       dev="$device"1

       # find out uuid
       uuid=`blkid | grep $dev | awk '{print $2}'`
       if [ -n "$uuid" ]; then
           # if uuid already exists, skip
           grep "$uuid" /etc/fstab > /dev/null
           if [ $? -eq 0 ]; then
               echo "WARNING: $dev $uuid has already exists"
               continue
           fi
       fi

       # if uuid already exists, skip
       grep $device /etc/fstab > /dev/null
       if [ $? -eq 0 ]; then
           echo "WARNING: $device has already exists"
           continue
       fi

       # skip sdx1
       echo "$device" | egrep '[0-9]+' > /dev/null
       if [ $? -eq 0 ]; then
           echo "WARNING: skip $device"
           continue
       fi

       idx_str=`printf "%02d" $idx`
       # data path
       data_path='/data'$idx_str
       grep "$data_path" /etc/fstab > /dev/null
       if [ $? -eq 0 ]; then
           idx=`expr $idx + 1`
           echo "WARNING: $data_path has already exists "
           continue
       fi

       parted -s /dev/$device mklabel gpt
#       parted -s /dev/$device mkpart primary xfs 0 -1
       parted -a optimal -- /dev/$device mkpart primary xfs 1 -1
       mkdir -p $data_path
       mkfs.xfs -f /dev/$dev
       uuid=`blkid | grep $dev | awk '{print $2}'`

       # Write the new entry to /etc/fstab
       echo "$uuid $data_path xfs defaults,noatime 0 0" >> /etc/fstab
       echo "INFO: [$idx] Adding $device $uuid mount point at $data_path"
       idx=`expr $idx + 1`
    else
        echo "WARNING: $device has already mounted"
    fi
done < $result

rm $result