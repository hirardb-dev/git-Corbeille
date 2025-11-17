#!/bin/bash

[ $# -lt 1 ] && exit 1
[ $# -lt 2 ] && echo 'Il faut définir un mot de passe' && exit 2

mdp=`echo $* | cut -d ' ' -f $#`
mdp=`echo $mdp | sed -E "y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"`

if [ $1 == "-r" ]
then
    for i in $@
    do
        [ $i == $1 ] && continue
        nb_part=`cat .sh-trashbox/INDEX | grep -E -c "$i-KEY--$mdp--PART-"`
        for j in `seq 1 $nb_part`
        do
            j="$i-KEY--$mdp--PART-$j"
            record=$(grep -E ":.*$j:" .sh-trashbox/INDEX | tail -n 1)
            [ -z $record ]  && continue
            id_elt=$(echo $record | cut -d ':' -f 1)
            dir=$(echo $record | cut -d ':' -f 2)
            [ ! -d $dir ] && mkdir -p $dir
            if [ -f .sh-trashbox/$id_elt ]
            then
                mv .sh-trashbox/$id_elt $dir/$j
                grep -E -v "^$id_elt:" .sh-trashbox/INDEX > .sh-trashbox/TMP
                mv .sh-trashbox/TMP .sh-trashbox/INDEX
            elif [ -d .sh-trashbox/$id_elt ]
            then
                mv .sh-trashbox/$id_elt $dir/$j
                grep -E -v "^$id_elt:" .sh-trashbox/INDEX > .sh-trashbox/TMP
                mv .sh-trashbox/TMP .sh-trashbox/INDEX
                arborescence=`cat .sh-trashbox/INDEX | grep -E "^[0-9]+:[^\.].*[$j].*:.*$" | cut -d ':' -f 3`
                $0 -r $arborescence
            fi
        done
        i=`echo $i | sed -E "y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"`
		[ $i == $mdp ] && continue
		i=`echo $i | sed -E "y/ABCDEFGHIJKLMNOPQRSTUVWXYZ/abcdefghijklmnopqrstuvwxyz/"`
        ./transpose_mdp $i $mdp -d
    done
    ID=`wc -l < .sh-trashbox/INDEX`
    ID=$((ID + 1))
    echo $ID > .sh-trashbox/ID
elif [ $1 == "-d" ]
then
    target_dir=$2
    [ ! -d $target_dir ] && mkdir -p $target_dir
    for i in $@
    do
        [ $i == $1 ] || [ $i == $2 ] && continue
        nb_part=`cat .sh-trashbox/INDEX | grep -E -c "$i-KEY--$mdp--PART-"`
        for j in `seq 1 $nb_part`
        do
            j="$i-KEY--$mdp--PART-$j"
            record=$(grep -E ":.*$j:" .sh-trashbox/INDEX | tail -n 1)
            [ -z $record ] && continue
            id_elt=$(echo $record | cut -d ':' -f 1)
            if [ -f .sh-trashbox/$id_elt ]
            then
                mv .sh-trashbox/$id_elt $target_dir/$j
                grep -v "^$id_elt:" .sh-trashbox/INDEX > .sh-trashbox/TMP
                mv .sh-trashbox/TMP .sh-trashbox/INDEX
            elif [ -d .sh-trashbox/$id_elt ]
            then
                mv .sh-trashbox/$id_elt $dir/$j
                grep -E -v "^$id_elt:" .sh-trashbox/INDEX > .sh-trashbox/TMP
                mv .sh-trashbox/TMP .sh-trashbox/INDEX
                arborescence=`cat .sh-trashbox/INDEX | grep -E "^[0-9]+:[^\.].*[$j].*:.*$" | cut -d ':' -f 3`
                $0 -r $arborescence
            fi
        done
        i=`echo $i | sed -E "y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"`
		[ $i == $mdp ] && continue
		i=`echo $i | sed -E "y/ABCDEFGHIJKLMNOPQRSTUVWXYZ/abcdefghijklmnopqrstuvwxyz/"`
        ./transpose_mdp $i $mdp -d
    done
    ID=`wc -l < .sh-trashbox/INDEX`
    ID=$((ID + 1))
    echo $ID > .sh-trashbox/ID
else
    for i in $@
    do
        $0 -d ./ $i $mdp
    done
fi
#Mise à niveau de l'INDEX
n=1
touch .sh-trashbox/TEMP

cat .sh-trashbox/INDEX | while read -r a
do
    courrant_id=$(echo $a | cut -d ':' -f 1)
    dir=$(echo $a | cut -d ':' -f 2)
    file=$(echo $a | cut -d ':' -f 3)
    date=$(echo $a | cut -d ':' -f 4)

    if [ $courrant_id -ne $n ]
    then
        [ -f .sh-trashbox/$courrant_id ] && mv .sh-trashbox/$courrant_id .sh-trashbox/$n
        echo "$n:$dir:$file:$date" >> .sh-trashbox/TEMP
    else
        echo $a >> .sh-trashbox/TEMP
    fi
    n=$((n + 1))
done

mv .sh-trashbox/TEMP .sh-trashbox/INDEX

exit 0