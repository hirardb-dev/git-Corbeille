#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct {        // Structure pour lier un caractère avec sa position
    char caractere;
    int position;
} Caractereposition;

int comparer(const void *a, const void *b) {
    Caractereposition *ca = (Caractereposition *)a;
    Caractereposition *cb = (Caractereposition *)b;
    if (ca->caractere == cb->caractere)
        return ca->position - cb->position; // Si égalité alors utiliser l'ordre d'origine
    return ca->caractere - cb->caractere;
}

void calculerordre(char *clef, int *tableau, int colonne) {
    Caractereposition liste[colonne];

    for (int i = 0; i < colonne; i++) {     // on remplie la structure avec les caractères et leurs positions
        liste[i].caractere = clef[i];
        liste[i].position = i;
    }
    qsort(liste, colonne, sizeof(Caractereposition), comparer);

    for (int i = 0; i < colonne; i++) {     // on associe les positions triées à l'ordre d'origine
        tableau[liste[i].position] = i;
    }
}

int main(int argc,char * argv[]){
    int colonne=strlen(argv[2]);
    int ordre[colonne];
    for (size_t i = 0; i < strlen(argv[2]); i++)
    {
        argv[2][i]=toupper(argv[2][i]);
    }
    if (argc>3 && (strcmp(argv[3],"-d")==0))
    {
        char *fichier_source_nom = argv[1];
        char *clef = argv[2];
        int colonne = strlen(clef);
        
        calculerordre(clef, ordre,colonne);

        FILE **f_colonnes = malloc(colonne * sizeof(FILE *));           // Ouverture des fichiers
        char nom_fich[100];
        for (int j = 0; j < colonne; j++) {
            snprintf(nom_fich, sizeof(nom_fich), "%s-KEY--%s--PART-%d", fichier_source_nom, clef, j + 1);
            f_colonnes[j] = fopen(nom_fich, "r");
            if (!f_colonnes[j]) {
                fprintf(stderr, "Erreur d'ouverture du fichier : %s\n", nom_fich);
                for (int k = 0; k < j; k++) {
                    fclose(f_colonnes[k]);
                }
                free(f_colonnes);
                return 1;
            }  
        }

        FILE *f_source = fopen(fichier_source_nom, "w");    //On crée le fichier initial
        if (!f_source) {
            perror("Erreur de création du fichier source");
            for (int j = 0; j < colonne; j++) {
                fclose(f_colonnes[j]);
            }
            free(f_colonnes);
            return 1;
        }

        int fin = 0;
        while (!fin) {                              // Reconstruction du fichier initial
            fin = 1;                                // On suppose que tous les fichiers sont terminés jusqu'à preuve du contraire
            for (int i = 0; i < colonne; i++) {
                int j = ordre[i];
                char c = fgetc(f_colonnes[j]);
                if (c != EOF) {
                    fputc(c, f_source);
                    fin = 0;                        // Au moins un fichier n'est pas encore fini
                }
            }
        }

        fclose(f_source);
        for (size_t i = 0; i < colonne; i++)
        {
            snprintf(nom_fich, sizeof(nom_fich), "%s-KEY--%s--PART-%ld", fichier_source_nom, clef, i + 1);
            remove(nom_fich);
        }

        free(f_colonnes);

        printf("Le fichier initial '%s' a été recréé\n", fichier_source_nom);
    }else
    {
        for (size_t i = 0; i < colonne; i++)
        {
            ordre[i]=0;
        }
        char clef[strlen(argv[2])];
        strcpy(clef,argv[2]);
        char min;
        for (size_t i = 0; i < colonne; i++)
        {
            min=clef[i];
            for (size_t j = 0; j < colonne; j++)
            {
                if ((min > clef[j]) || (j==0))
                {
                    ordre[i]=j;
                    min=clef[j];
                }
            }
            clef[ordre[i]]='[';
        }

        char transpo[50][colonne];
        char c;
        int i=0,j=0;

        for (size_t i = 0; i < 50; i++)
        {
            for (size_t j = 0; j < colonne; j++)
            {
                transpo[i][j]='\0';                     //Initialisation du tableau avec des valeurs \0
            }
        }

        i=0,j=0;
        FILE* f=fopen(argv[1],"r+");
        while ((c=fgetc(f))!=EOF && (i<50))
        {
            if (j<colonne)
            {
                transpo[i][j]=c;
                j++;
            }else
            {
                i++;
                j=0;
                transpo[i][j]=c;
                j++;
            }
        }

        for (size_t j = 0; j < colonne; j++)
        {
            char nom_fich[50];                          //Création d'un nouveau nom de fichier
            snprintf(nom_fich, sizeof(nom_fich), "%s-KEY--%s--PART-%zu", argv[1],argv[2], j+1);


            FILE* f_sortie=fopen(nom_fich,"w");         //Ouverture d'un nouveau fichier pour la colonne
            for (size_t i = 0; i < 50; i++)
            {
                fputc(transpo[i][ordre[j]], f_sortie);
            }

            fclose(f_sortie);
        }
        
        int r=remove(argv[1]);
        fclose(f);
    }

    return 0;
}