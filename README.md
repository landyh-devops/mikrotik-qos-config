# mikrotik-qos-config

> **FR** : QoS sur routeur MikroTik : partage équitable de la bande passante, limite de débit par utilisateur, et priorité à un poste et aux visioconférences (Teams, Zoom, Meet).
> **EN**: MikroTik QoS: fair bandwidth sharing, per-user rate limits, and priority for one workstation and video calls (Teams, Zoom, Meet).

## Contexte et problème

Quelques utilisateurs qui téléchargeaient beaucoup ralentissaient tout le réseau, et les visioconférences coupaient. Il fallait partager la bande passante équitablement, limiter chaque utilisateur, et garantir la qualité des appels vidéo et d’un poste prioritaire.

## Solution

1. **Marquage (mangle)** : le routeur reconnaît le trafic visio (par ports UDP), le trafic du poste prioritaire (par IP) et le reste.
2. **Files PCQ** : chaque adresse IP reçoit une part égale du débit, avec un maximum par utilisateur (10M en réception, 5M en envoi dans l’exemple).
3. **Arbre de files (queue tree)** : la visio passe en premier (priorité 1), puis le poste prioritaire (2), puis le trafic normal (8). `limit-at` garantit un débit minimum à la visio même quand le lien est saturé.

Pourquoi PCQ : une seule règle suffit pour tous les utilisateurs, au lieu d’une file par adresse IP, et les nouveaux appareils sont pris en compte automatiquement.

## Architecture

```mermaid
flowchart TB
    L[Utilisateurs LAN<br>10.0.0.0/24] --> M[Mangle<br>marquage des paquets]
    M -->|pkt-visio| V[File VISIO<br>priorité 1]
    M -->|pkt-prio| P[File PRIO<br>priorité 2]
    M -->|pkt-normal-down / up| N[Files NORMAL<br>priorité 8, PCQ]
    V & P & N --> T[TOTAL<br>limite du lien]
    T --> I[Internet]
```

## Utilisation

1. Adapter dans `qos.rsc` : le réseau LAN, l’IP du poste prioritaire et les débits (`max-limit`) à votre lien réel (un peu en dessous du débit contractuel).
2. Importer sur le routeur (Winbox > Files, puis dans le terminal) :

```
/import file-name=qos.rsc
```

3. Vérifier avec les commandes de `docs/verification.md`.

> Je n’ai pas pu tester ce script sur un routeur pendant la rédaction du portfolio : à valider sur un équipement de test avant toute production. Les plages de ports visio peuvent aussi évoluer : vérifier la documentation de chaque éditeur.

## Résultat et ce que j’ai appris

- Le partage PCQ empêche un seul utilisateur de saturer le lien.
- Les priorités ne servent que si la limite totale est réglée un peu sous le débit réel du lien : sinon la file se forme chez le fournisseur, hors du contrôle du routeur.

## Pistes d’amélioration

- Séparer les files download et upload par interface pour plus de précision.
- Ajouter des horaires (limites plus strictes en journée).
