# TP FPGA Avancé

## Tutoriel Nios V

### 1. Organisation et Création du projet

Pour ces deux parties, nous avons suivi les instructions du TP, et n'avons pas rencontré de difficultés particulières.

### 2. Création du SOPC

Pour cette partie, certains nome de modules n'existaient pas sous le nom exact indiqué dans le sujet du TP. Nous avons donc suposé les changements suivants :

| Nom du module dans le sujet | Nom du module utilisé |
| --- | --- |
| Nios V/m Microcontroller Intel FPGA IP | Nios V/m Microcontroller IP |
| On-chip Memory (RAM or ROM) Intel FPGA IP | On-Chip Memory (RAM or ROM) IP |
| Interface Protocols > JTAG UART Intel FPGA IP | Interface Protocols > Serial > JTAG UART IP |
| PIO (Parallel I/O) Intel FPGA IP | PIO (Parallel I/O) IP |

### 3. De retour dans Quartus

La compilation s'est passée sans problème, en 2m34s, un temps tout à fait résonable pour un projet qui ne fait rien.

### 4. Création du projet soft

On a suivi les instructions du TP, et n'avons pas rencontré de difficultés particulières.

### 5. Hello World !

Pour le terminal, comme on a lancé RiscFree en bloquant, on a dû lancer un autre terminal `niosv-shell` pour pouvoir se connecter à la carte. Quand on a lancé la commande `juart-terminal` dans ce nouveau terminal, on reçoit le message de connexion à la carte, suivi du message "Hello World !". Ce message étant affiché dans le terminal sans que l'on ait eu besoin de relancer la carte, il a donc été concervé dans un buffer. 

### 6. L'inévitable chenillard

Le code du chenillard est dans le fichier [`chenillard.c`](./tp_nios_v/soft/app/chenillard.c). Le code compile bien et s'exécute correctement sur le soft core Nios V. 

## Petit projet

### Le niveau à bulles

On commence par ajouter l'IP I2C, pour le code vhdl, on reprend le bloc de code de l'énoncé, cependant il faut définir les signaux (les nom commencent par `s_`) et les ports (les nom commencent par `io_` et `o_`) de l'IP I2C attention les ports `io_` sont en `inout` et les ports `o_` sont en `out`.

Ensuite on doit ajouter le mapping des ports dans la fenêtre `Assignments > Pin Planner` on utilise pour cela ceux indiqués dans l'annexe du sujet, il faut aussi penser à les passer en `3.3-V LVTTL` dans la colonne `I/O Standard` afin d'utiliser le même niveau de tension que les leds.

Enfin afin de pouvoir de nouveau téléverser du code c sur la carte, il faut refaire les étapes 5 à 8 de la [section 4. Création du projet soft](#4-creation-du-projet-soft).

On peut ensuite créer le code C pour le niveau à bulles, il est dans le fichier [`niveauBulle.c`](./tp_nios_v/soft/app/niveauBulle.c). On achoisit d'utiliser l'axe y pour pouvoir plus facilement faire les tests, pour l'effacemeent de l'écran ce sera l'axe z. 

### Le retour de l'écran magique

Pour intégrer l'écran magique, on a commencé par ajouter un autre IP PIO dans platform designer, qui sera utilisé pour commander l'éffacement de l'écran. Ensuite on a ajouté les codes vhdl du projet [`écran magique`](../../mineure/3-tp/ecran_magic/). Pour interfacer l'écran magique avec le soft core Nios V, on a ajouté tout les ports de l'écran magique dans l'entité du soft core sauf les ports `clk`, `reset` et `leds`, qui sont déjà utilisés par le soft core. Pour les ports `clk` et `reset` on a utilisé `i_clk` et `i_rst_n` de l'IP Nios, pour les leds on a décidé de retirer les leds de l'implémentation de l'écran magique car elle n'étaient pas utilisées, on a aussi ajouté un signal `s_eff` entre le soft core et l'instanciation de l'écran magique pour pouvoir commander l'effacement de l'écran. Ensuite on a lancer une première fois l'annalyse afin de faire apparaitre les signaux de l'écran magique dans la fenêtre `Assignments > Pin Planner`, on a ensuite fait le mapping des ports de l'écran magique dans cette fenêtre, en utilisant les ports utilisés dans le projet [`écran magique`](../../mineure/3-tp/ecran_magic/). Enfin on a lancé la compilation finale du projet, qui s'est déroulée sans erreur. Cependant, avec cette dernière version du projet, on ne parvient plus à programmer le FPGA, et on a pas eu le temps de trouver la cause de ce problème avant la fin du TP.

On a cependant écrit le code C final dans le fichier [`main.c`](./tp_nios_v/soft/app/main.c) en s'appuyant sur le code du niveau à bulles et en ajoutant juste un test qui fait passer le bit d'effacement à 1 si la carte est à l'envers (z < -200) et à 0 sinon.
