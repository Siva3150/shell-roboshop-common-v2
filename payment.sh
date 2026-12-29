#!/bin/bash  

source ./common.sh 

app_name=payment

check_root
VALIDATE
app_set_up
python_set_up
systemd_setup


restart
print_total_time