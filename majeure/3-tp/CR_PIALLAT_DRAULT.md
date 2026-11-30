# TP FPGA Avancé

## 1. Organisation et Création du projet

Pour ces deux parties, nous avons suivi les instructions du TP, et n'avons pas rencontré de difficultés particulières.

## 2. Création du SOPC

Pour cette partie, certains nome de modules n'existaient pas sous le nom exact indiqué dans le sujet du TP. Nous avons donc suposé les changements suivants :

| Nom du module dans le sujet | Nom du module utilisé |
| --- | --- |
| Nios V/m Microcontroller Intel FPGA IP | Nios V/m Microcontroller IP |
| On-chip Memory (RAM or ROM) Intel FPGA IP | On-Chip Memory (RAM or ROM) IP |
| Interface Protocols > JTAG UART Intel FPGA IP | Interface Protocols > Serial > JTAG UART IP |
| PIO (Parallel I/O) Intel FPGA IP | PIO (Parallel I/O) IP |

## 3. De retour dans Quartus

La compilation s'est passée sans problème, en 2m34s, un temps tout à fait résonable pour un projet qui ne fait rien.

## 4. Création du projet soft

On a suivi les instructions du TP, et n'avons pas rencontré de difficultés particulières.

## 5. Hello World !

Pour le terminal, comme on a lancé RiscFree en bloquant, on a dû lancer un autre terminal `niosv-shell` pour pouvoir se connecter à la carte. Quand on a lancé la commande `juart-terminal` dans ce nouveau terminal, on reçoit le message de connexion à la carte, suivi du message "Hello World !". Ce message étant affiché dans le terminal sans que l'on ait eu besoin de relancer la carte, il a donc été concervé dans un buffer. 

## 6. L'inévitable chenillard

On a commencé a implémenter le chenillard, mais on a pas eu le temps de le finir.
