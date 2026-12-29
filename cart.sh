#!/bin/bash  

source ./common.sh 

app_name=cart

check_root
VALIDATE
app_set_up
nodejs_setup
systemd_setup
restart
print_total_time








