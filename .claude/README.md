# 📚 PRisMe — agents et templates Claude Code

Ce dossier `.claude/` contient les **artefacts Claude réutilisables** de PRisMe : agents, skills (commandes,
procédures, conventions projet), hooks et settings. Il explique **qui fait quoi**, **comment les agents se
coordonnent** et **quels fichiers copier ou maintenir**, sans surcharger chaque `*.agent.md`.

Présentation générale, installation et structure du dépôt : [`README.md`](../README.md) racine.

<!-- claude-only -->
> **Source de vérité** : ce dossier `.claude/` est la **source unique** du harnais (ADR 003). Le dossier
> `.github/` en est une projection pour GitHub Copilot CLI, générée par `scripts/sync-claude-to-github.ps1` :
> ne jamais l'éditer à la main.
<!-- /claude-only -->
<!-- copilot-literal
> **Source de vérité** : ce dossier `.github/` est **généré** depuis `.claude/` (source unique, ADR 003) par
> `scripts/sync-claude-to-github.ps1`. Ne pas l'éditer à la main : modifier `.claude/`, puis régénérer.
-->

Les Plans d'Action vivent dans `docs/plans/`, hors du dossier protégé (ADR 004).

---

## 📂 Structure

```
.claude/
├── agents/                 # 5 agents + README
│   ├── Maina.agent.md      # ⚫ orchestratrice
│   ├── Arcos.agent.md      # 🟠 architecture (consulté par MAINa, lecture seule)
│   ├── Devon.agent.md      # 🔵 implémentation
│   ├── Qalvin.agent.md     # 🟢 tests
│   └── Docly.agent.md      # 🟣 documentation
├── skills/                 # 19 skills : commandes, procédures, conventions par rôle
├── CHANGELOG.md            # historique des versions des agents
├── PLANS.md                # guide des Plans d'Action
├── README.md               # ce fichier
├── CLAUDE.md               # instructions de ce dépôt
└── CLAUDE.template.md      # template à copier dans les projets
```

<!-- claude-only -->
Garde-fous : `hooks/` (`guard.sh` hook `PreToolUse`, `hooks.json` pour le plugin, `role-boundaries.conf`),
`settings.json` (ce dépôt), `settings.template.json` (à fusionner dans les projets via `/init-harness`).
<!-- /claude-only -->
<!-- copilot-literal
Garde-fou Copilot : `.github/hooks/` (`guard.json`, `guard.ps1`, `guard.sh`, `guard-patterns.txt`), copiés depuis
`scripts/copilot-assets/`. Conventions par rôle : `.github/instructions/roles/<rôle>.template.md`.
-->

---

<!-- claude-only -->
## 🔌 Distribution en plugin

Le dépôt est aussi le plugin Claude Code **PRisMe** (`prisme`, marketplace `vzwingma`, `.claude-plugin/`) : 5 agents,
skills génériques (hors `conventions-*`) et hook `guard.sh`. Installation, snippet `settings.json`, cloud et
migration depuis `vzw-agents` : [`PLUGIN.md`](../PLUGIN.md).

---
<!-- /claude-only -->

## 🚀 Démarrage sans plugin : réutiliser `.claude/`

### Étape 1 : copier les artefacts utiles

- `.claude/agents/`
- `.claude/skills/`
<!-- claude-only -->
- `.claude/hooks/` + `.claude/settings.template.json` (garde-fous : permissions + hook `PreToolUse`)
<!-- /claude-only -->
- `.claude/PLANS.md`
- `.claude/CLAUDE.template.md`

### Étape 2 : initialiser les instructions du projet

Lancer `/init-harness` : analyse du code, génération de `CLAUDE.md`, remplissage des conventions par rôle.

### Étape 3 : utiliser les agents

- `MAINa` pour orchestrer le workflow complet<!-- claude-only --> — en agent principal : `claude --agent MAINa` (gates interactifs)<!-- /claude-only -->
- `ARCos` pour analyser les options et concevoir (lecture seule)
- `DEVon` pour implémenter
- `QALvin` pour tester
- `DOCly` pour documenter

---

## 📖 Fichiers clés

### Agents (`.claude/agents/`)

| Agent | Rôle | Quand l'utiliser |
|---|---|---|
| **Maina.agent.md** (⚫ MAINa) | Orchestratrice + créatrice du Plan d'Action | `/maina-help`, « orchestre le workflow complet » |
| **Arcos.agent.md** (🟠 ARCos) | Expert architecture consulté par MAINa | « Analyse les options pour… », « Conçois une architecture pour… » |
| **Devon.agent.md** (🔵 DEVon) | Implémenteur | « Implémente cette fonctionnalité » |
| **Qalvin.agent.md** (🟢 QALvin) | QA / tests | « Écris des tests pour… » |
| **Docly.agent.md** (🟣 DOCly) | Documentation | « Mets à jour la documentation » |

Les agents restent focalisés sur leurs instructions d'exécution ; la vue transverse est documentée ici.

### Conventions projet

<!-- claude-only -->
| Skill | Agent | Rôle |
|---|---|---|
| `conventions-orchestrator` | ⚫ MAINa | Orchestration, gates humains, délégation |
| `conventions-architect` | 🟠 ARCos | Couches, état, accès données, intégrations |
| `conventions-dev` | 🔵 DEVon | Stack technique, versions, commandes, conventions de code |
| `conventions-qa` | 🟢 QALvin | Framework de test, commandes CI, couverture, cas à couvrir |
| `conventions-doc` | 🟣 DOCly | Cibles documentaires et conventions de doc |

Préchargées par l'agent correspondant (frontmatter `skills:`), à remplir via `/init-harness`.
<!-- /claude-only -->
<!-- copilot-literal
Un fichier par rôle (`orchestrator`, `architect`, `dev`, `qa`, `doc`) : `.github/instructions/roles/<rôle>.md`,
créé depuis `<rôle>.template.md` par `/init-harness`, lu uniquement par l'agent du rôle.
-->

### Commandes (`.claude/skills/`)

| Commande | Utilisation |
|---|---|
| `/init-harness` | Initialiser le harnais dans un projet (nouveau ou existant) |
| `/update-harness` | Auditer et mettre à jour les instructions et conventions depuis le code |
| `/maina-help` | Aide du workflow MAINa |
| `/maina`, `/arcos`, `/devon`, `/qalvin`, `/docly` | Activer un agent sur une demande |

<!-- claude-only -->
Installé en plugin, chaque commande prend le préfixe `prisme:` (`/prisme:init-harness`).
<!-- /claude-only -->

### Plans et gouvernance

| Fichier | Rôle |
|---|---|
| `PLANS.md` | Guide de création et d'exécution des Plans d'Action |
| `docs/plans/README.md` | Index des plans et statut global |
| `CHANGELOG.md` | Historique des versions des 5 agents |

---

## 🤝 Relations entre agents

1. 👤 **Développeur humain** : cadre le besoin et valide chaque livrable clé.
2. ⚫ **MAINa** consulte 🟠 **ARCos**, qui compare les options et recommande → ✅ **Gate #0** (choix de solution).
3. ⚫ **MAINa** crée le Plan d'Action (et l'ADR si décision majeure) → ✅ **Gate #1** (plan).
4. 🔵 **DEVon** implémente selon le plan, revue automatique → ✅ **Gate #2** (code).
5. 🟢 **QALvin** écrit et exécute les tests → ✅ **Gate #3** (tests).
6. 🟣 **DOCly** synchronise la documentation → ✅ **Gate #4** (clôture).

Passages : `MAINa` ↔ `ARCos` → plan → `DEVon` → `QALvin` → `DOCly`, avec retour au 👤 à chaque gate
(**GO / AJUSTER / STOP**). Détails des phases, rapports et dépendances : `PLANS.md` et skill `gate-protocol`.

---

## ✅ Checklist de maintenance

- Modifier un agent → incrémenter sa ligne `> **Version**` (corps de l'agent) + entrée `CHANGELOG.md`
- Version reportée uniquement dans `docs/ARCHITECTURE.md` (table des agents), vérifiée par `scripts/check-harness.ps1`
- Mettre à jour `docs/plans/README.md` à chaque nouveau Plan d'Action
<!-- claude-only -->
- Régénérer Copilot : `scripts/sync-claude-to-github.ps1`, puis `scripts/check-harness.ps1` (doit sortir en 0)
<!-- /claude-only -->

<!-- copilot-literal
## 🎯 Cible Copilot vérifiée

La projection cible **GitHub Copilot CLI uniquement** (dernière validation : `1.0.128-0`, 2026-12-15). VS Code et
cloud agent sont hors périmètre. Le mapping `scripts/copilot-mapping.psd1` dérive les outils du frontmatter
Claude (`Read` → `read`, `Grep`/`Glob` → `search`, `WebFetch`/`WebSearch` → `web`, `Edit`/`Write` → `edit`,
`Bash` → `execute`, `TodoWrite` → `todo`, `Agent` → `agent`) ; ARCos est projeté en lecture seule.

La CLI charge les skills selon la pertinence, sans sélection déterministe par rôle : chaque profil généré
demande donc explicitement le chargement de ses skills. Les comportements de garde, d'exclusion et de frontière
de rôle sont observés dans les scénarios de validation, pas garantis nativement par la CLI.
-->

---

## 📚 Ressources

- [`README.md`](../README.md) racine : présentation de PRisMe, installation, structure du dépôt
- `docs/ARCHITECTURE.md` : architecture transverse
- `.claude/PLANS.md` : format et exécution des Plans d'Action
- `.claude/CLAUDE.md` : instructions détaillées du dépôt
