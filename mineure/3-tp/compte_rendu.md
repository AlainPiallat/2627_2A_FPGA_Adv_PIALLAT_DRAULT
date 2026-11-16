# Petit projet : Écran magique
- Sylvain DRAULT & Alain PIALLAT

Ce document est notre compte rendu pour le TP "Écran magique" réalisé dans le cadre du cours de mineure 2A à l'ENSEA. Le but de ce TP était de concevoir et de programmer un écran magique utilisant un FPGA pour afficher des motifs via la sortie HDMI contrôlés par les deux encodeurs rotatifs de la carte.

## 1. Gestion des encodeurs rotatifs

Dans cette première partie, nous avions à implémenter la gestion des encodeurs rotatifs, qui sont les principaux moyens d'interaction avec l'écran magique, en effet, ils serviront à déplacer le curseur sur l'écran afin de dessiner des formes. 

### 1.1. Projet initial

Il nous a été indiqué dans le sujet de partir du [projet initial](./telecran.zip) fourni dans le dossier sous la forme d'un .zip. On a extrait le projet dans le dossier [ecran_magic](./ecran_magic), le projet fournissait déjà plusieurs fichiers VHDL, notamment le fichier `telecran.vhd` qui contient le code de base pour la gestion de l'écran, on ne l'utilise pas à cette étape, afin d'utiliser un fichier principal [`test_encodeur.vhd`](./ecran_magic/test_encodeur.vhd) plus simple pour tester la gestion des encodeurs rotatifs. Le projet initial contenait également un fichier [`dpram.vhd`](./ecran_magic/dpram.vhd) qui nous permettra d'utiliser une mémoire dual-port pour stocker les données de l'écran. Il y avait également un dossier `I2C` contenant on suppose une implémentation de la communication I2C, mais nous n'avons pas eu besoin de l'utiliser pour ce TP. Enfin il y avait plusieurs autres fichiers `telecran.*` qui contiennent la configuration du projet dont, entre autres, l'attribution des broches du FPGA, mais nous n'avons pas cherché à savoir à quoi servaient chaque fichier, ni toutes les configurations qui y étaient enregistrées.

### 1.2. Schéma de la détection de front montant ou descendant

En repartant du schéma fourni dans le sujet de TP, pour pouvoir détecter les fronts (montants ou descendants), nous cherchons à détecter un changement d'état du signal A, pour cela l'idée est d'utiliser deux registres en série, comme ça on a l'état actuel dans le premier registre et l'état précédent dans le second registre, et avec un XOR entre les deux registres on peut savoir si le signal A a changé d'état (les deux registres n'ont pas la même valeur). On obtient donc le schéma suivant pour la détection de front sur le signal A :

![Schéma de la détection de front sur le signal A](./CR_assets/encodeur_front.png)

*Note : les entrées `EN` correspondent à l'enableur qui est expliqué plus loin dans la partie 1.5. Les sources de ces schémas sont au format JSON ([`encodeur_front.json`](./CR_assets/encodeur_front.json)) et sont générées avec `schemas.py`.*

Ensuite, le but étant de savoir s'il faut incrémenter ou décrémenter le compteur de l'encodeur, en s'appuyant sur le fonctionnement des signaux fournis dans le sujet : 

```markdown
- Il y a deux conditions possible pour incrémenter le registre :
    1. Front montant sur A et B à l'état bas
    2. Front descendant sur A et B à l'état haut
- Il y a deux conditions possible pour décrémenter le registre :
    1. Front montant sur B et A à l'état bas
    2. Front descendant sur B et A à l'état haut
```

*Note : On observe que les conditions pour incrémenter et décrémenter sont symétriques, on peut donc se concentrer sur l'incrémentation, et on pourra utiliser le même schéma pour la décrémentation en inversant les signaux A et B.*

On en déduit la table de vérité suivante pour l'incrémentation :

| Front A | Etat A | Etat B | Incrémenter | Note                     |
|---------|--------|--------|-------------|--------------------------|
| 0       | 0      | 0      | 0           |                          |
| 0       | 0      | 1      | 0           |                          |
| 0       | 1      | 0      | 0           |                          |
| 0       | 1      | 1      | 0           |                          |
| 1       | 0      | 0      | 0           |                          |
| 1       | 0      | 1      | 1           | *Front descendant sur A et B à l'état haut* |
| 1       | 1      | 0      | 1           | *Front montant sur A et B à l'état bas* |
| 1       | 1      | 1      | 0           |                          |

*Note :* 
- *Front A = 1 si un front est détecté sur A, soit la sortie du XOR du schéma précédent*
- *Etat A, nous permet de savoir si le front est montant ou descendant, en effet, si l'état actuel est haut alors s'il y a un front sur A, c'est un front montant, et réciproquement si l'état actuel est bas, alors s'il y a un front sur A, c'est un front descendant.*

On en déduit que pour détecter une incrémentation, il faut que le front soit détecté sur A et que l'état de A et de B soient différents (soit un XOR entre A et B). On obtient donc la formule logique suivante pour l'incrémentation :

```
Incrémenter = Front A AND (Etat A XOR Etat B)
```

On en déduit le schéma suivant pour l'incrémentation, où la sortie du premier registre correspond à `Etat A`, la sortie du XOR du haut à `Etat A XOR Etat B` et la sortie du XOR du bas à `Front A` ([`encodeur_incr.json`](./CR_assets/encodeur_incr.json)) :

![Schéma de l'incrémentation](./CR_assets/encodeur_incr.png)

### 1.3. Implémentation VHDL

Pour l'implémentation VHDL ([encodeur.vhd](./ecran_magic/encodeur.vhd)), afin de mettre en avant l'utilisation des bascules D dans notre implémentation, nous avons choisi d'utiliser le [`bascule_d.vhd`](./ecran_magic/bascule_d.vhd) (c'est le fichier `dff.vhd` créé dans le premier TD mais on a dû le renommer pour éviter un conflit de nom). On définit quatre registres dans l'architecture qui correspondent aux sorties des quatre bascules D, deux pour le signal A (`r_current_a` et `r_past_a` pour l'état actuel et l'état précédent) et pareillement pour le signal B (`r_current_b` et `r_past_b`). On utilise également les entrées `i_clk`, `i_rst` et `i_en` pour paramétrer les bascules D, qui font partie de l'interface du composant. Ensuite, on utilise un processus sensible au front montant de l'horloge et au reset similaire à celui des bascules D pour mettre à jour la valeur du registre `r_int` qui contient l'état de l'incrémentation, en utilisant la formule logique que l'on a déduite précédemment. 

*Note : suite à une mauvaise compréhension des attendus, nous avons implémenté le compteur de l'encodeur de tel sorte que le générique `N` corresponde au nombre de bits du compteur, et non pas à la valeur maximale du compteur, ce qui fait que le compteur peut prendre des valeurs qui peuvent dépasser la valeur maximale attendue. Dans notre cas, la largeur et la hauteur de l'écran n'étant pas des puissances de deux, le problème apparaît quand on dépasse la dimension souhaitée. Une solution de ce problème est proposée [plus loin dans le compte rendu](#6-correction-et-amélioration).*

### 1.4. Simuler la solution

*Note : cette partie a été réalisée après la partie 1.5 (Tests sur la carte) lors du TP mais nous la mettons ici pour suivre l'ordre de l'énoncé du sujet.*

Nous avons réalisé une simulation avec ModelSim, le testbench [`encodeur_tb.vhd`](./ecran_magic/encodeur_tb.vhd) permet de simuler le fonctionnement de l'encodeur rotatif, on y vérifie que le compteur s'incrémente et se décrémente correctement en fonction des signaux A et B. On vérifie également le bon fonctionnement du reset et de l'activation du compteur (`i_rst` et `i_en`). Pour faciliter la relecture des résultats, nous avons ajouté un signal `tb_o_int_expected` qui contient la valeur attendue du compteur à tout moment, comme il y a deux registres qui se suivent qui doivent être mis à jour pour faire varier le compteur (un des registres d'entrée qui contient l'état actuel de l'encodeur et le registre contenant le compteur), il faut deux cycles d'horloge après un changement d'état de l'encodeur pour que le compteur soit mis à jour, ce délai est pris en compte dans le testbench pour calculer la valeur attendue du compteur, sauf pour le reset car il reset le compteur à zéro immédiatement. Pour lancer la simulation, et afficher les résultats, on a créé un script [`encodeur.do`](./ecran_magic/encodeur.do) qui compile les fichiers VHDL et lance la simulation, et ajoute les signaux à observer dans la fenêtre de simulation.

On peut observer que la simulation fonctionne correctement :

![Résultat de la simulation](./CR_assets/encodeur_test_bench.png)

### 1.5. Tests sur la carte

Afin de tester notre implémentation, nous avons utilisé le fichier [`test_encodeur.vhd`](./ecran_magic/test_encodeur.vhd) qui implémente l'encodeur rotatif gauche et lie la sortie de l'encodeur (Un `std_logic_vector` paramétré à 10 bits par le générique `N`) au leds du shield (carte d'extension où se trouvent également les encodeurs rotatifs). Pour qu'il devienne le fichier principal du projet, dans `Project Navigator`, on choisit `Files`. Puis on fait un clic droit sur le fichier `test_encodeur.vhd` et on choisit `Set as Top-Level Entity`. Ensuite, on lance `Analysis & Synthesis` pour compiler le projet, puis on vérifie avec `Assignments -> Pin Planner` que les broches sont bien attribuées aux bons signaux, comme on a gardé les mêmes noms de signaux que dans le projet initial, les broches sont déjà attribuées correctement. Enfin, on continue le processus de compilation classique avec `Compile Design`, et on charge le fichier `.sof` généré sur la carte FPGA. 

Lors du test, nous avons pu observer deux problèmes :
- le premier était un délai dû à la première implémentation, où les tests d'incrémentation et de décrémentation étaient implémentés comme des registres, ce qui faisait qu'au lieu de mettre à jour le compteur quand un front était détecté, il enregistrait le sens de la modification du compteur (incrémentation ou décrémentation) et attendait le prochain front pour mettre à jour le compteur, ce qui faisait que quand on changeait le sens de rotation de l'encodeur, il continuait dans le même sens un cran avant de changer de sens. Pour corriger ce problème, nous avons déplacé les tests d'incrémentation et de décrémentation directement dans les `if` qui gèrent l'incrémentation et la décrémentation du compteur, cependant, cela n'est quand même pas instantané, car le compteur étant un registre, il faut attendre un cycle d'horloge de plus (avec la division d'horloge dont on parle ci-dessous il faut attendre un cycle de l'enableur, soit 50 000 cycles d'horloge, soit 1 ms) pour que le compteur soit mis à jour, mais c'est bien mieux que la première implémentation, on pourrait faire fonctionner le registre du compteur 1 cycle d'horloge après l'enableur, pour réduire ce délai, mais cela demande plus d'attention car cela désynchronise le compteur des autres composants qui utilisent l'enableur, c'est pourquoi nous avons choisi de ne pas le faire et d'accepter ce délai d'une milliseconde pour la mise à jour du compteur.

- Un autre problème que nous avons rencontré était que à chaque incrémentation ou décrémentation du compteur, la valeur augmentait ou diminuait de plusieurs unités. On nous a indiqué que cela venait du fonctionnement mécanique de l'encodeur rotatif : les signaux sont générés par une lame de métal qui se tord avant de venir faire contact, ce qui génère des rebonds sur les signaux A et B. Comme dans notre première implémentation l'encodeur fonctionnait directement à la fréquence de l'horloge, plusieurs fronts étaient détectés pour un seul mouvement de l'encodeur, et donc plusieurs incrémentations ou décrémentations du compteur. Pour corriger ce problème, il suffit d'ajouter un diviseur d'horloge, qui va réduire la fréquence de l'horloge de l'encodeur, et donc l'empêcher de détecter les rebonds sur les signaux A et B. Pour réaliser ce diviseur d'horloge, nous avons créé le fichier [`enabler.vhd`](./ecran_magic/enabler.vhd) qui implémente un compteur qui va compter et générer un signal d'activation tous les `N` cycles d'horloge, ce signal sera utilisé comme enableur sur les encodeurs rotatifs et sur tous les composants qui doivent être activés à une fréquence plus basse que l'horloge principale. Dans notre cas, après plusieurs tests, nous avons trouvé que diviser l'horloge par 50 000, soit une fréquence de 1 kHz, était un bon compromis pour supprimer tous les rebonds mais quand même réussir à détecter tous les mouvements de l'encodeur. Lors de l'implémentation, nous avons écrit cette valeur en dur dans le code, mais une amélioration possible serait de la rendre paramétrable via un générique.

## 2. Contrôleur HDMI

### 2.1. TD3

Pour le contrôleur HDMI, nous avons utilisé le code réalisé lors du TD3, un compte rendu de ce TD sera disponible dans le fichier [fpga_td_reponse.md](../2-td/fpga_td_reponse.md). 

### 2.2. Ajout du contrôleur HDMI dans le projet

Pour ajouter le contrôleur HDMI dans le projet, nous avons copié les fichiers [`hdmi_controler.vhd`](./ecran_magic/hdmi_controler.vhd) dans le dossier du projet, puis sur Quartus, nous avons drag and drop le fichier `hdmi_controler.vhd` dans quartus afin de l'ouvrir dans l'éditeur de code, puis nous l'avons ajouté au projet via le menu `Project->Add Current File to Project`. 

### 2.3. Instanciation du contrôleur HDMI

L'instanciation du contrôleur HDMI s'est faite dans le fichier principal [`telecran.vhd`](./ecran_magic/telecran.vhd), on a associé les signaux d'entrée et de sortie du contrôleur HDMI aux signaux du fichier principal, ainsi que les génériques de dimension de l'écran qui sont définis dans le fichier principal, cependant, pour les autres génériques du contrôleur HDMI, comme il n'y a pas de valeur dans le fichier principal, nous avons laissé les valeurs par défaut du contrôleur HDMI sans mapping depuis le fichier principal. Il faut faire attention à l'horloge d'entrée car ce n'est pas la même que celle des encodeurs rotatifs, comme indiqué dans le sujet.

### 2.4. Sortie de test

Pour permettre de tester le contrôleur HDMI, nous avons utilisé l'affichage du motif de test fourni dans le sujet :

```VHDL
o_hdmi_tx_d(23 downto 16) <= std_logic_vector(to_unsigned(s_x_counter, 8));
o_hdmi_tx_d(15 downto 8) <= std_logic_vector(to_unsigned(s_y_counter, 8));
o_hdmi_tx_d(7 downto 0) <= (others => '0');
```

Cette fonction permet d'afficher deux dégradés de couleurs sur l'écran, un dégradé rouge horizontal et un dégradé vert vertical, ce qui permet de vérifier que l'affichage fonctionne correctement, et que l'on n'a pas interverti les axes X et Y.

### 2.5. Fonctionnement de `o_hdmi_tx_d`

Le signal `o_hdmi_tx_d` est un bus de 24 bits qui contient les valeurs des couleurs rouge, vert et bleu (RGB) de chaque pixel à afficher sur l'écran, chaque couleur est codée sur 8 bits, soit une valeur entre 0 et 255. La répartition des bits est la suivante : les 8 bits de poids fort (bits 23 à 16) correspondent à la couleur rouge, les 8 bits du milieu (bits 15 à 8) correspondent à la couleur verte, et les 8 bits de poids faible (bits 7 à 0) correspondent à la couleur bleue. Ainsi, pour afficher une couleur sur l'écran, il suffit de définir les valeurs des trois couleurs dans le bus `o_hdmi_tx_d`. Pour dessiner et faire varier les couleurs d'un pixel à l'autre, il suffit de faire varier les valeurs des couleurs dans le bus `o_hdmi_tx_d` en fonction des coordonnées du pixel à afficher, qui sont données par les signaux `s_x_counter` et `s_y_counter` qui sont des compteurs qui comptent les pixels à afficher sur l'écran, attention, il ne faut pas ajouter des bascules ou des registres sur ces signaux car cela introduirait un décalage dans l'affichage des pixels, et donc un décalage dans les couleurs affichées.

### 2.6. Tests sur la carte

Les tests sur la carte ont été effectués en chargeant le code sur la carte FPGA et en observant l'affichage sur VLC à l'aide de l'adaptateur HDMI vers USB. Nous obtenons le résultat suivant : un dégradé rouge horizontal et un dégradé vert vertical, ce qui confirme que l'affichage fonctionne correctement et que les axes X et Y ne sont pas intervertis. De plus, on peut vérifier que l'on ne s'est pas trompé sur les dimensions de l'écran (que l'on est dans le bon ordre de grandeur) car on voit un peu moins de deux dégradés verticaux soit un peu moins de 512 (2 * 256) pixels de haut or on est sensé avoir 480 pixels de haut, et on voit un peu moins de 3 dégradés horizontaux soit un peu moins de 768 (3 * 256) pixels de large or on est sensé avoir 720 pixels de large. On peut donc conclure que l'affichage fonctionne correctement et que les dimensions de l'écran sont correctes.

![Résultat de l'affichage sur la carte](./CR_assets/affichage_test_HDMI.png)

## 3. Déplacement d'un pixel

### 3.1. Implémentation du déplacement d'un pixel

Premièrement, nous avons besoin d'instancier l'[`enableur`](./ecran_magic/enabler.vhd) et les [`encodeurs`](./ecran_magic/encodeur.vhd) dans le module principal pour pouvoir utiliser les encodeurs rotatifs pour fournir des coordonnées horizontales (encodeur gauche) et verticales (encodeur droit) sur l'écran, pour cela nous avons utilisé un `N` de 10 bits pour l'encodeur gauche ($log_2(720) \approx 9.49$) et un `N` de 9 bits pour l'encodeur droit ($log_2(480) \approx 8.91$).

Ensuite pour l'affichage du pixel sur l'écran, on utilise le code suivant qui regarde si les coordonnées du pixel à afficher sont les mêmes que celles des encodeurs rotatifs, et si c'est le cas, on affiche un pixel blanc (tous les bits à 1), sinon on affiche un pixel noir (tous les bits à 0) :

```VHDL
s_is_pointed <= '1' when (s_x_counter = to_integer(unsigned(s_horizontal_int))
                    AND s_y_counter = to_integer(unsigned(s_vertical_int))) 
                    else '0';

o_hdmi_tx_d(23 downto 0) <= (others => s_is_pointed);
```

### 3.2. Tests sur la carte


On compile le projet et on le charge sur la carte FPGA, puis on observe l'affichage sur VLC à l'aide de l'adaptateur HDMI vers USB. On peut déplacer le pixel blanc sur l'écran en tournant les encodeurs rotatifs, et on peut vérifier que le pixel blanc se déplace correctement sur l'écran en fonction des mouvements des encodeurs rotatifs. Pour l'encodeur gauche, le sens de déplacement est contre-intuitif, on a donc décidé d'inverser les canaux A et B de l'encodeur dans son implémentation. Le résultat obtenu est le suivant (même si ce n'est pas très visuel) : 

![Résultat du déplacement d'un pixel sur la carte](./CR_assets/deplacement_pixel.png)


## 4. Mémorisation

### 4.1. Mémoire dual-port

Une mémoire dual-port est une mémoire qui possède deux ports d'accès indépendants, ce qui permet de lire et/ou d'écrire sur la mémoire en même temps avec deux accès différents. Chaque port a sa propre horloge, sa propre adresse, ses propres données et un signal d'écriture, et les deux ports peuvent donc fonctionner à des fréquences différentes. Ce qui est nécessaire dans notre cas car les encodeurs et le contrôleur HDMI n'utilisent pas la même horloge. Dans le fichier [`dpram.vhd`](./ecran_magic/dpram.vhd) fourni, les deux ports (A et B) peuvent chacun lire et écrire.

Cette mémoire est adaptée à notre problème car l'écriture et la lecture n'ont ni la même source ni la même fréquence :
- l'écriture dépend des encodeurs, donc de l'horloge de 50 MHz ;
- la lecture dépend du contrôleur HDMI, qui utilise sa propre horloge de 27 MHz.

### 4.2. Schéma de mémorisation des pixels

Pour mémoriser les pixels parcourus, on utilise un *framebuffer* : une mémoire qui contient une case par pixel de l'écran, soit `720 × 480 = 345 600` cases. Chaque case contient 8 bits, ce qui correspond à la taille d'une composante couleur du bus `o_hdmi_tx_d` : on pourra donc relier directement la valeur lue à l'affichage. La valeur `0` correspond à un pixel éteint et la valeur `255` à un pixel allumé.

![Schéma de la mémorisation des pixels](./CR_assets/memorisation.png)

*Source du schéma : [`memorisation.json`](./CR_assets/memorisation.json). Le port B n'est utilisé qu'en lecture (son `we_b` est à 0 et sa donnée d'entrée est ignorée), ces signaux ne sont pas tracés. L'adresse du port A est calculée sur le même modèle que celle du port B.*

Comme suggéré dans le sujet, on utilise les deux ports de la façon suivante :
- **Port A (écriture)** : l'adresse est calculée à partir des coordonnées données par les encodeurs, `adresse = x × 480 + y`. On écrit la valeur `255` (pixel allumé) lorsque l'on dessine, avec le signal `we_a` à 1, et le port est cadencé par l'horloge de 50 MHz, la même que les encodeurs. Quand `we_a` est à 0, le curseur peut se déplacer sans modifier le contenu de la mémoire.
- **Port B (lecture)** : l'adresse est calculée avec la même formule à partir des compteurs `x_counter` et `y_counter` du contrôleur HDMI, qui parcourent tous les pixels de l'écran. Le port est cadencé par l'horloge pixel de 27 MHz. La valeur lue sur `q_b` est utilisée pour construire la sortie `o_hdmi_tx_d` : la valeur lue est copiée sur les 8 bits de poids fort (rouge) et les 8 bits du milieu (vert), et les 8 bits de poids faible (bleu) sont mis à zéro. Ainsi, un pixel allumé est affiché en jaune et un pixel éteint en noir.

### 4.3. Implémentation, test et affichage

Pour l'implémentation, nous l'avons ajoutée dans le fichier principal [`telecran.vhd`](./ecran_magic/telecran.vhd), en instanciant la mémoire dual-port et en connectant les signaux d'entrée et de sortie aux signaux du fichier principal en suivant le schéma ci-dessus.

### 4.4. Signal d'affichage

Pour l'affichage il se décompose maintenant en deux parties, reliées par un `OR` logique afin d'afficher les deux informations :
- La première partie est l'affichage de ce qui est stocké dans la mémoire, pour cette partie on récupère la valeur lue sur le port B de la mémoire dual-port, et on l'affiche sur les 8 bits de poids fort (rouge) et les 8 bits du milieu (vert), et rien sur les 8 bits de poids faible (bleu), ce qui permet d'afficher un pixel allumé en jaune et un pixel éteint en noir.
- Pour la deuxième partie, c'est l'affichage du curseur, nous avons décidé d'ajouter un "curseur" le plus simple que l'on a trouvé, et de remplacer le `AND` par un `OR` dans la condition de l'affichage du pixel pointé, ce qui permet d'afficher une croix qui traverse l'écran, plutôt qu'un simple pixel, ce qui permet de mieux repérer la position du curseur sur l'écran.

### 4.5 Test sur l'écran

Lors du test sur l'écran, on a constaté que l'affichage était correct, mais le curseur était décalé d'un pixel par rapport à la position où se faisait le dessin. Cela est dû au fait que le signal passe par un registre lors de l'affichage, il y a donc un décalage d'un pixel (probablement en raison d'un registre sur l'affichage qui décale d'un pixel le comptenu affiché), pour corriger ce problème, nous avons choisi la solution la plus simple qui était simplement de décaler le curseur affiché en ajoutant 1 à la coordonnée horizontale on obtient donc le code suivant pour l'affichage du curseur :

```VHDL
s_is_pointed <= '1' when (s_x_counter = to_integer(unsigned(s_horizontal_int)) + 1
                    OR s_y_counter = to_integer(unsigned(s_vertical_int))) 
                    else '0';
```

Par ailleurs, on a également ajouté une fonctionnalité qui permet de si l'encodeur droit est pressé de se déplacer sans écrire, cette fonctionnalité a été remplacée par une fonctionnalité plus puissante dans la version finale, mais elle a permis de faire le dessin suivant : 

![Résultat du dessin sur la carte](./CR_assets/memo_resultat.png)

## 5. Effacement

### 5.1. Comment résoudre le problème

Effacer l'écran revient à écrire la valeur `0` dans **toutes** les cases de la mémoire des pixels. Or la mémoire ne peut écrire qu'une case par cycle d'horloge et par port : il faut donc parcourir toutes les adresses de `0` à `720 × 480 − 1` (soit 345 600 adresses), et écrire un zéro à chacune. Avec le port A cadencé à 50 MHz, cela prend 345 600 / 50 MHz ≈ 6,9 ms, soit moins d'une image à l'écran (≈ 16,7 ms à 59,94 Hz) : l'effacement est donc en théorie imperceptible pour l'utilisateur.

Par ailleurs, on nous a précisé que l'effacement devait se faire à la lecture de l'impulsion du bouton gauche et non pas pendant son appui, afin d'assurer que l'effacement se fasse toujours entièrement, même si l'utilisateur relâche le bouton avant la fin de l'effacement. 

Pour cela, nous avons choisi d'implémenter l'éffacement avec un simble toggle qui s'active quand le bouton gauche est pressé, ce qui s'ignale qu'il faut effacer l'écran, quand le bouton gauche est relâché, l'effacement commence (cela permet entre autre si on se rend compte que l'on a appuyé par erreur sur le bouton gauche, de pouvoir prendre une capture d'écran avant que l'effacement ne se fasse). Une fois l'effacement terminé, le toggle se désactive et on revient à l'état normal. L'écriture peut reprendre son cours normal. L'effacement se fait à la fréquence de l'horloge contrairement à l'écriture afin d'accélérer l'effacement.

Ce système fonctionne un peu comme une machine à états même s'il ne cherche pas à en être une, et donc n'en respecte pas tous les principes.

### 5.2. Implémentation, test et affichage

L'implémentation de l'effacement a été ajoutée dans le fichier principal [`telecran.vhd`](./ecran_magic/telecran.vhd). Lors du test l'éffacement à fonctionné correctement du premier coup.

## 6. Correction et amélioration

### 6.1. Mode de déplacement du curseur

On a décidé d'ajouter un sélecteur de mode de déplacement du curseur, qui permet de choisir entre trois modes de déplacement du curseur : le mode écriture (avec un curseur vert) qui dessine sur l'écran là où se trouve le curseur, le mode effacement (avec un curseur rouge) qui efface l'écran à la position du curseur, et le mode déplacement (avec un curseur bleu) qui permet de déplacer le curseur sans dessiner ni effacer. Le passage d'un mode à l'autre se fait en appuyant sur le bouton droit de l'encodeur droit, et le mode actuel est affiché par la couleur du curseur. Le code a été ajouté dans le fichier principal [`telecran.vhd`](./ecran_magic/telecran.vhd).

Le cicle des modes est le suivant (les 4 états fascilitent l'implémentation du sélecteur de mode on fait +1 et le modulo 4 est automatique car on utilise un `std_logic_vector` de 2 bits pour le mode) :
- Mode écriture (curseur vert) 
- Mode déplacement (curseur bleu)
- Mode effacement (curseur rouge)
- Mode déplacement (curseur bleu)

### 6.2. Correction du générique `N` des encodeurs

Cela n'a pas encore été fait, mais on pourrait changer l'implémentation de la taille des compteurs des encodeurs en utilisant un autre générique qui correspondrait à la valeur maximale du compteur, et non pas à sa largeur en bits, cela n'a pas encore été fait.

## 7. Conclusion

Dans ce TP, nous avons conçu un écran magique numérique sur la carte DE10-Nano : les encodeurs rotatifs déplacent un curseur sur l'écran HDMI, les pixels parcourus sont mémorisés dans une mémoire dual-port et l'écran peut être effacé. Les difficultés rencontrées sur les encodeurs (rebonds et délai de mise à jour) ont été résolues grâce à une division d'horloge, et la mémoire dual-port s'est révélée adaptée à notre problème car les accès en écriture (encodeurs) et en lecture (affichage HDMI) sont indépendants et cadencés par deux horloges différentes.

