#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[]) {
    int c, i = 0, j = 0;
    int colonne = atoi(argv[2]);
    int nb_chars = 0;

    FILE *f = fopen(argv[1], "r");

    while ((c = fgetc(f)) != EOF) {
        nb_chars++;
    }
    rewind(f);

    int lignes = (nb_chars + colonne - 1) / colonne;
    char **transpo = malloc(lignes * sizeof(char *));
    for (i = 0; i < lignes; i++) {
        transpo[i] = malloc(colonne * sizeof(char));
    }

    for (i = 0; i < lignes; i++) {
        for (j = 0; j < colonne; j++) {
            transpo[i][j] = '\0';
        }
    }

    
    i = 0; j = 0;
    while ((c = fgetc(f)) != EOF) {
        transpo[i][j] = c;
        j++;
        if (j == colonne) {
            j = 0;
            i++;
        }
    }
    fclose(f);

    for (j = 0; j < colonne; j++) {
        char nom_fich[50];
        snprintf(nom_fich, sizeof(nom_fich), "%s-KEY--PART-%d", argv[1], j+1);

        FILE *f_sortie = fopen(nom_fich, "w");
        for (i = 0; i < lignes; i++) {
            if (transpo[i][j] != '\0') {
                fputc(transpo[i][j], f_sortie);
            }
        }
        fclose(f_sortie);
    }

    for (i = 0; i < lignes; i++) {
        free(transpo[i]);
    }
    free(transpo);
    //remove(argv[1]);

    return 0;
}