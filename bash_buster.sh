#!/bin/bash


if [[ $# -ne 2 ]]
then
	echo "[*] Not enough arguments"
	echo "[*] Usage: ./bash_buster.sh <http://target> <wordlist>"
else
	wordlist=$(cat $2)
	echo "[*] Starting Scan..."
	echo "==========================================="

	for word in $wordlist
	do
		status=$(curl -o /dev/null -s -w "%{http_code}\n" $1/$word)
		if [[ $status == "200" ]]
		then
			echo "[!] Directory Found: /$word"
		fi
	done
	echo ""
	echo "============================================"
fi

echo ""
read -p "[*] Open Browser? y/n: " answer
case $answer in
	y|Y)
		read -p "[*] Enter web directory (e.g. /login.php): " directory
		firefox $1/$directory
		exit
		;;
	n|N)
		echo "[*] Goodbye!"
		echo ""
		exit
		;;
	*)
		echo "[*] Yeah, that's not a y|Y or n|N"
		echo ""
		;;
esac

