#!/bin/bash

menu(){

clear
echo  "

Welcome to the EasyMenu system!
===============================

1) disk usage
2) ip address
3) exit program

"

read -p "Choose option number...>" opt

case $opt in
	1)	clear
		df -h
		read -p "Press enter to continue"
		menu ;;
	2)	ipconfig -a;;
	3)	exit ;;
	*)	echo "Invalid option"
		menu ;;
esac


}

menu
