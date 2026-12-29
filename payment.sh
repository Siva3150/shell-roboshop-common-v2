#!/bin/bash  

source ./common.sh 

app_name=payment

check_root
app_set_up
python_set_up
systemd_setup


app_restart
print_total_time