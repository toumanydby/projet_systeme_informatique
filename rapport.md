# Rapport Technique — Projet Systèmes Informatiques
## Du compilateur C vers le microprocesseur RISC pipeline
**Auteurs: *Ospital Clément, Doumbouya Toumany***  

---

## 1. Introduction et Démarche de Conception

### 1.1 Vue d'ensemble du système

Le projet réalise une chaîne de compilation et d'exécution complète articulée en deux niveaux :

1. **Compilateur** (Lex/Yacc/C) : traduit un sous-ensemble du langage C en code assembleur orienté mémoire (instructions mnémoniques + version codée).
2. **Microprocesseur RISC pipeline 5 étages** (VHDL) : exécute le code registre sur architecture synthétisable sur FPGA Xilinx Spartan 6.

```
Source C  ──► Compilateur LEX/YACC ──► ASM mémoire ──► Cross-Assembleur ──► ASM registre ──► Processeur RISC
```

### 1.2 Démarche de développement incrémentale

**Compilateur — 3 passes successives :**

| Phase | Périmètre ajouté | Validation |
|-------|-----------------|------------|
| 1 | Analyseur lexical seul (tokens affichés) | Reconnaissance des tokens du fichier `test.c` |
| 2 | Analyseur syntaxique : déclarations, affectations, opérations arithmétiques, `printf` | Génération du code assembleur pour expressions simples |
| 3 | Structures de contrôle (`if/else`, `while`) + pointeurs (`*`, `&`) | Fichier `test.c` complet compilé sans erreur |
| 4 | Interpreteur de l'ASM et Cross-Assembleur pour passer d'un jeu d'instructions orienté mémoire à un orienté registre | Génération correcte grâce à la commande `make run-cross` |
**Processeur VHDL — par instruction :**

La conception du chemin de données a suivi l'ordre préconisé dans le sujet : `AFC` → `COP` → `ADD/SOU/MUL/DIV` → `LOAD` → `STORE`. Chaque instruction a été validée par simulation Vivado avant d'intégrer la suivante, limitant l'espace de débogage à chaque itération.

---

## 2. Choix d'Implémentation

### 2.1 Compilateur

#### Table des symboles — structure et politique d'allocation

La table est organisée en **deux listes chaînées indépendantes** (champ `Symbol`) :

- **`vars`** : variables et constantes persistantes, allouées par `add_symbol()`. Chaque symbole porte un champ `depth` (profondeur de portée) et une adresse mémoire séquentielle (`var_count`).
- **`temps`** : temporaires empilés par `new_temp_variable()`, libérés par LIFO avec `free_temp_variable()`. Leurs adresses sont calculées **au-delà du segment `vars`** (`var_count + temp_count`), évitant tout chevauchement.


Cette séparation garantit que les temporaires n'écrasent jamais une variable déclarée, même en cas d'expressions imbriquées profondes.

#### Gestion des portées (scopes)

Le parseur maintient un entier `current_depth` incrémenté à l'ouverture de chaque bloc `{` et décrémenté à la fermeture `}`. À la fermeture, `remove_depth()` purge de la liste `vars` tous les symboles de profondeur `current_depth`.

Les variables de blocs imbriqués ne survivent pas à leur portée et leur adresse mémoire devient réutilisable pour de futures allocations.

#### Support des pointeurs

Un pointeur est déclaré avec `add_pointer_symbol()` qui positionne `is_pointer = 1` dans la structure `Symbol`. Le champ `target_address` stocke l'adresse de la variable cible, résolue **statiquement** au moment de la compilation. Trois règles syntaxiques supplémentaires ont été ajoutées :

| Construction C | Règle Yacc | Instruction générée |
|---------------|-----------|-------------------|
| `int *ptr` | `PointerVars` | — (allocation seule) |
| `ptr = &toto` | `tVAR tAFFECT tAND tVAR` | `COP addr_ptr addr_toto` |
| `*ptr = val` | `tMULT tVAR tAFFECT Expression` | `STORE @addr_cible val` |
| `x = *ptr` | `tMULT Expression %prec UDEREF` | `LOAD res @addr_cible` |

### 2.2 Processeur VHDL

#### Architecture du chemin de données (5 étages)

Le fichier `data_path.vhd` intègre tous les composants dans un seul `architecture Behavioral`. Les registres de pipeline sont des signaux internes mis à jour dans un unique `process(CLK, RST)` sur front montant.

| Registre pipeline | Signaux propagés |
|------------------|-----------------|
| `LI/DI` | `op_li_di`, `a_li_di`, `b_li_di`, `c_li_di` |
| `DI/EX` | `op_di_ex`, `a_di_ex`, `b_di_ex` (post-MUX), `c_di_ex` |
| `EX/MEM` | `op_ex_mem`, `a_ex_mem`, `b_ex_mem` (post-MUX) |
| `MEM/RE` | `op_mem_re`, `a_mem_re`, `b_mem_re` (post-MUX) |

#### Signaux de contrôle combinatoires

Tous les signaux pour les `PORT MAP` et, les conditions de MUX sont des **instructions concurrentes hors `process`**, ce qui garantit leur mise à jour immédiate sans introduire de cycle d'horloge supplémentaire.

#### Bypass dans le banc de registres

Pour gérer un aléa simple (lecture/écriture simultanée sur le même registre), le banc de registres implémente un **bypass combinatoire D→Q** :

```vhdl
QA <= DATA when (W = A and w_in = '1') else registers(to_integer(unsigned(A)));
QB <= DATA when (W = B and w_in = '1') else registers(to_integer(unsigned(B)));
```

Si l'adresse en écriture (`W`) coïncide avec une adresse en lecture et que l'écriture est active, la valeur `DATA` est directement propagée en sortie sans attendre le prochain front d'horloge.

### 2.3 Tableau de correspondances complet

| Construction C | Règle Yacc | Instruction ASM | Signaux VHDL actifs (étage EX) |
|---------------|-----------|----------------|-------------------------------|
| `int a` | `Vars` | — (table symb.) | — |
| `a = 10` | `tNB` + `Instruction` | `AFC addr 10` | `Ctrl_Alu = "111"`, `lc_mem_re='1'`, `mux_bench_di=b_li_di` |
| `b = a` | `tVAR` + `Instruction` | `COP addr_b addr_a` | `lc_mem_re='1'`, `mux_bench_di=QA_out` |
| `a + b` | `Expression tADD Expression` | `ADD t res1 res2` | `Ctrl_Alu="001"`, `mux_alu_ex=S_out` |
| `a * b` | `Expression tMULT Expression` | `MUL t res1 res2` | `Ctrl_Alu="010"`, `mux_alu_ex=S_out` |
| `if (cond)` | `If` | `JMPF cond addr` + `JMP addr_else` | — (contrôle flot) |
| `while (cond)` | `While` | `JMPF cond addr_fin` + `JMP addr_debut` | — |
| `printf(a)` | `tPRINT tPO Expression tPF` | `PRI addr` | — |
| `*ptr = val` | `tMULT tVAR tAFFECT Expression` | `STORE @addr_cible val` | `RW_aux='0'`, `mux_mem_data=a_ex_mem` |
| `x = *ptr` | `tMULT Expression` | `LOAD reg @addr` | `mux_data_re=Data_out`, `lc_mem_re='1'` |

### 2.4 Le rôle de l'Interpréteur et du Cross-Assembleur
Pour faire le lien entre le code C de haut niveau et le processeur physique (VHDL) dont le fonctionnement est très contraint, nous avons mis en place deux outils intermédiaires indispensables : l'interpréteur et le cross-assembleur.

#### 1. L'Interpréteur (Validation logicielle)
Le compilateur transforme le code C en opérations assembleur *"orientées mémoire"* (qui manipulent directement des cases mémoire, ex: `ADD @adr_res @adr_op1 @adr_op2`). 
L'interpréteur (écrit en C) agit comme une machine virtuelle basique. Il lit ce code assembleur intermédiaire et l'exécute sur le champ.
* **Le but :** Valider très rapidement que le compilateur fonctionne bien et que la logique du code source (calculs, if, while) a été traduite correctement, sans avoir besoin d'attendre ou de dépendre de la simulation VHDL complexe. C'est un outil de test et de débogage logiciel.

#### 2. Le Cross-Assembleur (Le pont vers le matériel)
Le microprocesseur que nous avons codé en VHDL possède une architecture **RISC Load/Store**. Cela signifie que ses unités de calcul ne savent additionner ou multiplier *que* des valeurs pré-chargées dans des **registres internes** très rapides, et non pas des variables stockées directement dans la mémoire de données.

Or, notre compilateur génère des instructions de haut niveau agissant sur la mémoire. Le rôle du **cross-assembleur** (écrit en Python) est donc de traduire cet assembleur "mémoire" en véritable assembleur "registre" compréhensible par le processeur physique. 

Pour toute instruction arithmétique globale, le cross-assembleur va générer des micro-instructions en suivant toujours le même squelette :
1. **LOAD** : on charge la première variable depuis la mémoire dans le registre 0.
2. **LOAD** : on charge la seconde variable depuis la mémoire dans le registre 1.
3. **OPÉRATION** (`ADD`, `SUB`, `MUL`, etc.) : l'ALU fait l'opération entre le registre 0 et le registre 1, puis stocke le résultat dans le registre 1.
4. **STORE** : on sauvegarde le résultat obtenu dans le registre 1 vers sa case mémoire de destination finale.

**Exemple de traduction :**
Pour un simple `a = b + c` (où `b` est à l'adresse 4, `c` à l'adresse 8 et `a` à l'adresse 0) :
* *Code généré par le compilateur :* `ADD 0 4 8`
* *Code traduit par le cross-assembleur :* 
  ```assembly
  LOAD 0 4  (R0 = memoire[4])
  LOAD 1 8  (R1 = memoire[8])
  ADD 1 1 0 (R1 = R1 + R0)
  STORE 0 1 (memoire[0] = R1)
    ```

**PS:** *Noter que les differentes operations LOAD STORE ADD, ... doivent être converties en opcode correspondant pour matcher le jeu d'instructions de notre processeur. Chose qui n'est pas le cas a la fin de notre projet car nous n'avons pas fait le lien entre le l'output du cross-assembleur et le processeur, nous loadons des données sous le bon format directement dans la memoire d'instructions pour effectuer les tests et autres.* 

---

## 3. Problèmes Rencontrés et Solutions Appliquées

### Problème 1 — Backpatching pour les sauts conditionnels

**Nature du problème :** lors de la génération de code pour `if` et `while`, l'adresse cible du saut (`JMPF`, `JMP`) n'est pas connue au moment où l'instruction de saut est écrite dans le fichier de sortie. En effet, cette adresse correspond à la première instruction **après** le bloc conditionnel, dont la taille n'est déterminée qu'après compilation complète du corps.

**Solution — Backpatching via `ftell`/`fseek` :**

1. À la rencontre du `JMPF`, on écrit une instruction avec un espace réservé (`"    "`) et on mémorise la position courante dans le fichier avec `ftell()` dans `pos_jmpf`.
2. Après compilation complète du bloc `if` (ou `while`), `current_line` contient le numéro de ligne correct.
3. On revient à la position mémorisée avec `fseek(output_asm, pos_jmpf, SEEK_SET)` et on écrase l'espace réservé avec l'adresse définitive.
4. On restaure le pointeur de fichier en fin de fichier avec un second `fseek`.

Cette technique fonctionne car le fichier est ouvert en mode `"w+"` (lecture/écriture). Elle s'applique de manière symétrique au `JMP` de fin du bloc `if` (pour sauter le `else`) et au `JMP` de rebouclage du `while`.

**Limitation :** cette approche est limitée à des structures non imbriquées ou à un seul niveau d'imbrication, car `pos_jmpf` et `pos_jmpf_else` sont des variables globales scalaires. Des structures imbriquées profondes nécessiteraient une pile de positions.

### Problème 2 — Résolution statique des adresses de pointeurs

**Nature du problème :** dans une architecture RISC Load/Store, l'instruction `STORE @addr Rj` requiert une adresse mémoire **immédiate et connue à la compilation**. Le problème avec l'instruction `*ptr = val` en C, c'est que l'adresse n'est pas fixe. Notre processeur doit découvrir cette adresse pendant que le programme tourne en lisant le contenu du pointeur. Pour que ca fonctionne, le circuit matériel aurait besoin de nouvelles instructions qui ne sont pas intégrées. C'est pour contourner ce manque que l'on résout ce problème directement dans notre compilateur.

**Solution — Résolution statique dans la table des symboles :**

L'opérateur `&` est intercepté au niveau du parseur et traduit en récupération directe de l'adresse mémoire du symbole cible dans la table (sans génération de code).

Lors de `ptr = &toto`, la valeur sémantique `$$` est l'entier `addr_toto`. L'instruction `Instruction` suivante `COP addr_ptr addr_toto` copie cet entier dans l'emplacement mémoire de `ptr`. Simultanément, `set_pointer_target()` enregistre `target_address = addr_toto` dans le nœud `Symbol` de `ptr`.

Lors d'un `*ptr = val` ultérieur, `get_pointer_target_by_address()` retrouve cette adresse statique et génère directement `STORE @addr_toto val`.

**Contrainte acceptée :** un pointeur ne peut pointer que vers une variable dont l'adresse est fixée à la compilation. 

### Problème 3 — Aléas de données dans le pipeline

**Nature du problème :** dans un pipeline à 5 étages sans mécanisme d'aléas, une instruction qui lit un registre (étage DI) peut lire une valeur obsolète si l'instruction précédente n'a pas encore atteint l'étage RE (écriture). Exemple :


À `t=1`, quand `COP` lit `R1` en étage DI, `AFC` est seulement en étage EX : la valeur `12` n'a pas encore été écrite dans le banc de registres (qui se fait à l'étage RE, soit `t=4`).


**Solution pragmatique adoptée :** le programme de test encodé dans `instruction_memory.vhd` a été conçu manuellement avec des `NOP` intercalés aux positions critiques, de sorte que le résultat de chaque instruction soit écrit avant d'être lu par l'instruction suivante. Cette approche est valide pour un jeu d'instructions de test fixe mais ne constitue pas une solution générale.

Le bypass D→Q implémenté dans `register_bench.vhd` gère le cas spécifique où lecture et écriture sur le même registre se produisent **au même cycle d'horloge**.

---

## 4. Instructions Assembleur Ajoutées — LOAD et STORE

### Motivation architecturale

Le jeu d'instructions orienté mémoire du compilateur opère directement sur des adresses mémoire comme opérandes. Ce modèle n'est pas compatible avec une architecture RISC dont les unités de calcul (ALU) n'opèrent **que sur des registres**.

### Justification

Dans un processeur RISC de type **Load/Store**, ces deux instructions sont les **seuls points d'échange** entre le banc de registres et la mémoire de données. Toutes les opérations arithmétiques et logiques travaillent exclusivement sur des registres.

**LOAD** est indispensable pour :
- Charger une variable depuis la mémoire de données vers un registre avant toute opération (traduit les instructions COP/ADD/... orientées mémoire).
- Implémenter la déréférence de pointeur (`x = *ptr`).

**STORE** est indispensable pour :
- Sauvegarder le résultat d'un calcul depuis un registre vers la mémoire (nécessaire en fin de séquence pour rendre les résultats persistants).
- Implémenter l'affectation via pointeur (`*ptr = val`).

### Implémentation VHDL

**LOAD** (étage MEM) : le MUX `mux_data_re` sélectionne la sortie de la mémoire de données lorsque `op_ex_mem = x"07"`. Le signal `lc_mem_re` reste à `'1'`, autorisant l'écriture dans le banc de registres.

**STORE** (étage MEM) : le signal `RW_aux` passe à `'0'` (écriture mémoire). Le MUX `mux_mem_data` sélectionne `a_ex_mem` comme adresse destination. Le signal `lc_mem_re` passe à `'0'` : aucun registre n'est modifié.

---

## 5. Résultats Obtenus et Analyse de Performance

### 5.1 Validation de la chaîne complète

Le fichier `test.c` fourni couvre l'ensemble des fonctionnalités implémentées :
- Déclarations `int` multiples
- Constantes `const int`
- Notation exponentielle (`2E2`)
- Déclaration et affectation de pointeur 
- Déréférence en lecture (`*ptr`) 
- Déréférence en écriture (`*ptr = val`) 
- Opérations arithmétiques (+, *, /) 
- `printf` 
- `if / else` 
- `while` 
- Gestion de la profondeur des blocs 

### 5.2 Validation du processeur VHDL (simulation Vivado)

Le programme de test encodé dans `instruction_memory.vhd` exécute la séquence suivante :

```
AFC R1 10   → R1 = 10
AFC R2 42   → R2 = 42
COP R5 R1   → R5 = 10
ADD R3 R2 R1 → R3 = 52
MUL R2 R1 R5 → R2 = 100
STORE @1 R3 → MEM[1] = 52
LOAD R4 @1  → R4 = 52
```

Les chronogrammes de simulation ont confirmé :
- La montée correcte des signaux `op_li_di → op_di_ex → op_ex_mem → op_mem_re` sur 4 cycles successifs après lecture d'une instruction.
- La stabilisation des sorties `QA`/`QB` du banc de registres aux valeurs attendues après l'étage RE.
- Le bon fonctionnement du bypass D→Q dans `register_bench.vhd` lors de lectures/écritures simultanées.
- La correcte sélection par les MUX combinatoires en fonction de l'opcode propagé.

### 5.3 Données de synthèse FPGA

> **[À COMPLÉTER — Insérer ici les données issues du rapport de synthèse Vivado]**

```
┌─────────────────────────────────────────────────────────────┐
│  RÉSULTATS DE SYNTHÈSE — FPGA Xilinx Spartan 6              │
├─────────────────────────────┬───────────────────────────────┤
│  Fréquence maximale (Fmax)  │  [___ MHz]                    │
│  Période minimale           │  [___ ns]                     │
├─────────────────────────────┼───────────────────────────────┤
│  LUT utilisées              │  [___] / [total] ([___] %)    │
│  Flip-Flops utilisés        │  [___] / [total] ([___] %)    │
│  BRAM utilisées             │  [___] / [total] ([___] %)    │
│  DSP48 utilisés             │  [___] / [total] ([___] %)    │
├─────────────────────────────┼───────────────────────────────┤
│  Consommation statique      │  [___ mW]                     │
│  Consommation dynamique     │  [___ mW]                     │
│  Consommation totale        │  [___ mW]                     │
└─────────────────────────────┴───────────────────────────────┘
```

**Analyse du chemin critique :**

> **[À COMPLÉTER — Insérer ici le chemin critique identifié par Vivado (timing report)]**

Le chemin critique attendu traverse : Mémoire instructions → Registre LI/DI → MUX `mux_bench_di` → ALU (multiplication) → Registre EX/MEM. La multiplication (`unsigned * unsigned` sur 8 bits) est l'opération la plus coûteuse en termes de délai de propagation et représente le facteur limitant de la fréquence maximale.

---
