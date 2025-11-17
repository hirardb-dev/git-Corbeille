#!/bin/bash
[ $# -lt 1 ] && exit 1
[ $# -lt 2 ] && echo 'Il faut définir un mot de passe' && exit 2

mdp=`echo $* | cut -d ' ' -f $#`
mdp=`echo $mdp | sed -E "y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"`

for i in $*
do
	if [ -d $i ]
	then # si $i est un dossier :
		ls $i | while read a
		do
			$0 $i/$a $mdp
		done
		FILENAME=`basename $i`
		DIRNAME=`dirname $i`
		N=`cat .sh-trashbox/ID`
		
		mv $DIRNAME/$FILENAME .sh-trashbox/$N
		
		yyyymmdd=`date -I | tr -d '-'`
		hhmmss=`date | tr -s ' ' | cut -d ' ' -f 5 | tr -d ':'`
		datefin=`echo $yyyymmdd $hhmmss | tr -d ' '`
		echo "$N:$DIRNAME:$FILENAME:$datefin:dos" >> .sh-trashbox/INDEX
		echo `expr $N + 1` > .sh-trashbox/ID
	elif [ -f $i ] # si c'est un fichier
	then
		DIRNAME=`dirname $i`
		./transpose_mdp $i $mdp  # d'abord on transpose le dans le dossier courant
		ls $DIRNAME | sed 's/\//\\\//g' | sed -E -n "/$i-KEY--$mdp--PART-[0-9]+/p" | while read a #puis de la même manière on recupère les fichiers broyés et on les déplace dans .sh-trashbox
		do
			N=`cat .sh-trashbox/ID`
			FILENAME=`basename $a`
			echo $FILENAME
			mv $DIRNAME/$FILENAME .sh-trashbox/$N
			yyyymmdd=`date -I | tr -d '-'`
			hhmmss=`date | tr -s ' ' | cut -d ' ' -f 5 | tr -d ':'`
			datefin=`echo $yyyymmdd $hhmmss | tr -d ' '`
			echo "$N:$DIRNAME:$FILENAME:$datefin:fich" >> .sh-trashbox/INDEX
			echo `expr $N + 1` > .sh-trashbox/ID			
		done
		
	else
		i=`echo $i | sed -E "y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"`
		[ $i != $mdp ] && echo $i n\'existe pas
		i=`echo $i | sed -E "y/ABCDEFGHIJKLMNOPQRSTUVWXYZ/abcdefghijklmnopqrstuvwxyz/"`
	fi
done
exit 0