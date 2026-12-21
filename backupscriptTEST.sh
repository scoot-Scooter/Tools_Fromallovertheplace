#!/bin/bash

DIRNAME="/home/`whoami`/Backups"
[ -e $DIRNAME ] && echo "Directory already exists" || mkdir $DIRNAME
