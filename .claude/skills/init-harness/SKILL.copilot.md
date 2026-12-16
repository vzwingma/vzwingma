---
name: init-harness
description: "Initialise le harnais multi-agents dans un projet (nouveau ou existant) : analyse du code, CLAUDE.md depuis le template, conventions par rôle, docs/ARCHITECTURE.md. Usage : /init-harness [type de projet ou consignes]."
---

# Initialisation du harnais multi-agents

Consignes de l'utilisateur (optionnel) : $ARGUMENTS

> **Source des modèles** (`<src>` ci-dessous) : racine du projet après copie du dépôt transverse
> (`QUICK_START_CLAUDE.md`, étape 1), ou chemin d'une copie locale du dépôt transverse fourni par 👤.
> Agents (`.claude/agents/`), skills (`.claude/skills/`) et garde-fou (`.claude/hooks/`) sont copiés tels quels :
> ce skill ne les modifie pas.
>
> Modèles requis dans `<src>` : `.claude/PLANS.md`, `.claude/CLAUDE.template.md`,
> `.claude/instructions/roles/{orchestrator,architect,dev,qa,doc}.template.md`, `docs/ARCHITECTURE.template.md`,
> `docs/adr/ADR-TEMPLATE.md`. Absents → lister les fichiers manquants et s'arrêter.

## 1. Détecter l'état du projet

- **Nouveau** : pas de `.claude/CLAUDE.md` → partir de `<src>/.claude/CLAUDE.template.md`.
- **Existant** : `.claude/CLAUDE.md` présent → **conserver** ses sections projet, ne remplacer que les
  sections génériques (agents, workflow, plans) par celles du template.
- **Ancien format** : fichiers `.claude/instructions/{orchestrator,architect,dev,qa,doc}.instructions.md` présents →
  Copilot les charge dans **toutes** les sessions (motif `*.instructions.md`). Reprendre leurs valeurs dans
  `.claude/instructions/roles/<rôle>.md` (étape 4), puis signaler à 👤 que ces anciens fichiers peuvent être retirés
  (ne pas les supprimer soi-même — règles absolues).
- **Plans dans `.claude/plans/`** (ancien emplacement) → proposer `git mv .claude/plans docs/plans` et mettre à jour
  les liens.
- **Garde-fou** : `.claude/hooks/guard.json` absent → le signaler (à copier depuis le dépôt transverse).

## 2. Analyser le projet

Identifier, **depuis le code réel** (jamais d'hypothèse) :
- structure (dossiers principaux), langage(s), framework(s), type de projet, plateformes cibles ;
- gestion d'état, couches, patterns architecturaux ;
- conventions observées : nommage, imports, style, gestion d'erreurs, tests ;
- commandes : build, lint, tests (manifestes, Makefile, scripts CI).

Sources utiles : `README.md`, manifestes de dépendances, config lint/format, CI, `CONTRIBUTING.md`,
`docs/` existants.

## 3. Générer `.claude/CLAUDE.md`

1. Copier le template (ou fusionner, cas existant).
2. Remplacer chaque placeholder `[...]` par la valeur observée.
3. Supprimer les sections `[📌 SECTION À COMPLÉTER : …]` une fois remplies.
4. Conserver intactes les sections génériques (agents, workflow, plans d'action).

## 4. Remplir les conventions par rôle

Pour chaque rôle `orchestrator`, `architect`, `dev`, `qa`, `doc` : copier
`<src>/.claude/instructions/roles/<rôle>.template.md` en `.claude/instructions/roles/<rôle>.md` (sans `.template`),
puis remplir ses placeholders avec les valeurs de l'étape 2.

Ne pas ajouter `applyTo` ni renommer en `*.instructions.md` : ces fichiers ne doivent pas être chargés
automatiquement par Copilot ; chaque agent lit uniquement le sien.

Valeur non déterminable depuis le code → conserver le placeholder et le signaler.

## 5. Documentation de base

- `docs/ARCHITECTURE.md` absent → le créer depuis `<src>/docs/ARCHITECTURE.template.md` et le remplir.
- `docs/adr/` absent → le créer avec `<src>/docs/adr/ADR-TEMPLATE.md`.
- `.claude/PLANS.md` absent → le copier depuis `<src>/.claude/PLANS.md`.
- `docs/plans/README.md` absent → créer l'index des plans (vide).

## 6. Livrer

Résumer : fichiers créés/modifiés, valeurs détectées (avec leur source), **placeholders restants**,
points à valider par 👤.

## ✅ Checklist

- [ ] `.claude/CLAUDE.md` créé ou fusionné, sections génériques intactes
- [ ] Conventions des 5 rôles remplies dans `.claude/instructions/roles/<rôle>.md` (placeholders restants listés)
- [ ] Ancien format `.claude/instructions/<rôle>.instructions.md` signalé s'il existe
- [ ] Commandes build/lint/test réelles renseignées
- [ ] `docs/ARCHITECTURE.md` et `docs/adr/` présents
- [ ] Garde-fou `.claude/hooks/guard.json` présent (sinon signalé)
- [ ] Aucune référence à un fichier inexistant
- [ ] Langue française pour le texte narratif
