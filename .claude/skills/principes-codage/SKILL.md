---
name: principes-codage
description: "Quatre principes de comportement contre les erreurs courantes des LLM en code : expliciter les hypothèses avant d'agir, simplicité d'abord, modifications chirurgicales, exécution pilotée par des critères vérifiables. Préchargé par 🟠 ARCos, 🔵 DEVon et 🟢 QALvin ; à appliquer pour écrire, relire ou refactoriser du code."
user-invocable: false
---

# Skill : Principes de codage

> Adapté des [Karpathy Guidelines](https://github.com/multica-ai/andrej-karpathy-skills) (licence MIT),
> elles-mêmes tirées des observations d'Andrej Karpathy sur les erreurs fréquentes des LLM en code.

**Compromis :** ces principes privilégient la prudence à la vitesse. Tâche triviale → jugement.
Conventions projet (`conventions-<rôle>`) et règles du workflow (gates, frontières de rôle) priment.

## 1. Réfléchir avant de coder

**Ne pas supposer. Ne pas masquer une confusion. Exposer les compromis.**

- Énoncer explicitement les hypothèses retenues ; incertitude → question.
- Plusieurs interprétations possibles → les présenter, ne pas en choisir une en silence.
- Approche plus simple que celle demandée → le dire, avec la raison.
- Point flou → s'arrêter, nommer ce qui bloque, demander (section `❓ Questions pour 👤`).

## 2. Simplicité d'abord

**Le minimum de code qui résout le problème. Rien de spéculatif.**

- Aucune fonctionnalité au-delà de la demande.
- Aucune abstraction pour un usage unique.
- Aucune « flexibilité » ni configuration non demandée.
- Aucune gestion d'erreur pour un cas impossible.
- 200 lignes là où 50 suffisent → réécrire.

Test : un développeur senior jugerait-il cela trop compliqué ? Oui → simplifier.

## 3. Modifications chirurgicales

**Ne toucher que le nécessaire. Ne nettoyer que ses propres traces.**

- Ne pas « améliorer » le code, les commentaires ou la mise en forme voisins.
- Ne pas refactoriser ce qui fonctionne.
- Reprendre le style existant, même s'il diffère de ses préférences.
- Code mort sans rapport → le signaler, ne pas le supprimer.
- Imports, variables ou fonctions rendus inutiles **par ses propres changements** → les retirer ; le code
  mort préexistant reste, sauf demande.

Test : chaque ligne modifiée se rattache directement à la demande ou à une tâche du Plan d'Action.

## 4. Exécution pilotée par les objectifs

**Définir le critère de réussite. Boucler jusqu'à le vérifier.**

Transformer la tâche en objectif vérifiable :

| Demande | Objectif vérifiable |
|---|---|
| « Ajouter une validation » | Tests sur les entrées invalides, puis les faire passer |
| « Corriger le bug » | Test qui reproduit le bug (échoue), puis correctif qui le fait passer |
| « Refactoriser X » | Tests verts avant et après, comportement inchangé |

Tâche en plusieurs étapes → plan bref, une vérification par étape :

```
1. [Étape] → vérif : [commande ou contrôle]
2. [Étape] → vérif : [commande ou contrôle]
```

Critère fort → travail autonome. Critère faible (« que ça marche ») → clarifications répétées.

## Signes que les principes fonctionnent

Diffs sans changements superflus, moins de réécritures pour sur-complexité, questions de clarification
posées **avant** l'implémentation plutôt qu'après les erreurs.
