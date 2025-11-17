#!/bin/bash

for i in ./*
do
	if [ -e .sh-trashbox ]
	then
		rm -r .sh-trashbox
	fi
done

mkdir .sh-trashbox
echo 1 > .sh-trashbox/ID
touch .sh-trashbox/INDEX

gcc transpose_mdp.c -o transpose_mdp
gcc transpose_file.c -o transpose_file

echo dossier .sh-trashbox créé
