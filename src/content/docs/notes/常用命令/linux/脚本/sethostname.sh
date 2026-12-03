#!/bin/bash

export host_name="hebsjzx-wzjd-master-"`ifconfig|grep 10.252|awk '{print $2}'|awk -F '.' '{print $3}'`"-"`ifconfig|grep 10.252|awk '{print $2}'|awk -F '.' '{print $4}'`

hostnamectl set-hostname $host_name
echo $host_name
echo $host_name > /etc/hostname