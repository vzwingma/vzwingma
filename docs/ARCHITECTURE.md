# 🏗️ Architecture — PRisMe, dépôt transverse multi-agents

> Architecture et principes de ce dépôt de templates multi-agents (harnais Claude Code, Copilot généré).

---

## 🎯 Vue d'ensemble

Ensemble réutilisable d'agents, skills et templates pour orchestrer le développement avec des assistants IA
via une architecture **multi-agents coordonnée** et des **gates humains** stricts.

| Propriété | Valeur |
|---|---|
| **Type** | Dépôt de templates / harnais multi-agents |
| **Stack principale** | Markdown + frontmatter YAML ; tooling PowerShell (5.1 / 7) |
| **Plateforme source** | Claude Code (`.claude/`) |
| **Cible Copilot vérifiée** | GitHub Copilot CLI (`1.0.99-0`, puis `1.0.99-1`) |
| **Cibles hors périmètre** | VS Code et cloud agent ; aucune parité annoncée |
| **Langue** | Français (contenu), anglais (code, scripts) |
| **Distribution** | ZIP (`scripts/package-*.ps1`) + copie manuelle |

**Philosophie :** *« Écrire une fois, réutiliser partout »*
- 🎯 **Généricité** : agents stables d'un projet à l'autre ; spécificités dans les conventions par rôle
- 🔧 **Customisation minimale** : placeholders `[...]` remplis par `/init-harness`
- 🔄 **Versionnage** : chaque agent porte une version (corps + CHANGELOG)
- 🛡️ **Traçabilité** : Plan d'Action persisté + journal des gates pour toute initiative

---

## 🏢 Architecture Globale

### Séparation des responsabilités

```
.claude/
├── agents/        # Comportements génériques (frontmatter natif : model, tools, skills)
├── skills/        # Procédures partagées · conventions projet par rôle · commandes
├── hooks/         # Garde Claude Code et frontières de rôle
├── settings*.json # Permissions Claude Code
├── CLAUDE.md      # Instructions de ce dépôt (maintenu à la main)
└── CLAUDE.template.md
docs/plans/        # Plans d'Action + rapports de phase + archive
docs/              # Documentation du dépôt + templates (ARCHITECTURE, ADR)
scripts/           # Génération Copilot + packaging
.github/           # GÉNÉRÉ depuis .claude/ (Copilot)
```

### Flux d'utilisation (projet consommateur)

```
Nouveau projet
    → copier .claude/agents, .claude/skills, PLANS.md, CLAUDE.template.md, templates docs/
    → /init-harness
        → .claude/CLAUDE.md + conventions-<rôle> remplis depuis le code
    → claude --agent MAINa   (ou /maina <besoin>)
        → ⚫ MAINa orchestre ; chaque agent précharge ses conventions :
            ├── 🟠 ARCos  ← conventions-architect + docs/ARCHITECTURE.md
            ├── 🔵 DEVon  ← conventions-dev
            ├── 🟢 QALvin ← conventions-qa
            └── 🟣 DOCly  ← conventions-doc
```

### Principes architecturaux

| Principe | Description |
|---|---|
| **Réutilisabilité** | Agents et procédures génériques, prêts à l'emploi |
| **Séparation des préoccupations** | Agents = comportement · Conventions = valeurs projet · Commandes = automatisation |
| **Chargement par plateforme** | Claude : skills préchargées par agent ; Copilot CLI : skills chargées selon pertinence, consigne explicite dans chaque profil |
| **Gates humains** | Gate #0 → #4 ; seul l'agent principal (MAINa) peut interroger 👤 |
| **Source unique** | `.claude/` ; Copilot généré et vérifié (`-Check`) |
| **Garde-fous par plateforme** | Claude : `settings.json` + hook ; Copilot CLI : hook `preToolUse` `.github/hooks/guard.json` (commandes shell destructives) + contrôles de projection |

### Modèle Claude-first : source unique + génération Copilot

Les agents, skills et templates sont **écrits une seule fois** dans `.claude/` (source de vérité, optimisée
Claude Code), puis **générés** vers `.github/` pour GitHub Copilot CLI par
`scripts/sync-claude-to-github.ps1` : frontmatter dérivé (`scripts/copilot-mapping.psd1`), substitution de
chemins/termes, blocs `claude-only` / `copilot-only` / `copilot-literal`, variantes `SKILL.copilot.md`,
conventions → `.github/instructions/roles/<role>.template.md`, fichiers propres à Copilot copiés depuis
`scripts/copilot-assets/` (hook garde-fou `.github/hooks/`). La génération est idempotente et `-Check` détecte la
dérive. VS Code et cloud agent sont hors périmètre de cette vérification. Voir
[ADR 003](adr/003-claude-first-copilot-genere.md) (remplace [ADR 002](adr/002-claude-miroir-genere.md)).

> Ne jamais éditer `.github/` à la main : `sync-claude-to-github.ps1 -Check` échoue si `.github/` diverge.

### Contrat de projection Copilot CLI

Le mapping dérive `Read` → `read`, `Grep`/`Glob` → `search`, `WebFetch`/`WebSearch` → `web`, `Edit`/`Write`
→ `edit`, `Bash` → `execute`, `TodoWrite` → `todo` et `Agent` → `agent`. `AskUserQuestion`, `SendMessage`
et `Skill` sont signalés et non projetés. ARCos reçoit `[read, search, web]`. Les alias source donnent
`opus` → `claude-opus-5.5` et `sonnet` → `claude-sonnet-5.5`; un modèle inconnu peut avertir, revenir au
défaut et conserver un code `0`.

Le champ Claude `skills:` devient le champ Copilot `skills:` (préchargement vérifié avec la CLI `1.0.128-0`,
sans restriction des autres skills), sans les skills `conventions-<role>` : celles-ci deviennent
`.github/instructions/roles/<role>.template.md`, sans `applyTo`, lues uniquement par l'agent du rôle. MAINa
reçoit `disable-model-invocation: true` (agent principal uniquement, jamais délégué) et aucun champ `agents`
(inexistant côté Copilot).

---

## 📂 Structure des Dossiers

```
.
├── README.md                     # Présentation de PRisMe (le profil GitHub est sur la branche main)
├── PLUGIN.md                     # Plugin prisme : installation, cloud, migration
├── .claude-plugin/               # plugin.json + marketplace.json
├── QUICK_START_CLAUDE.md         # Démarrage rapide Claude Code (source)
├── QUICK_START_COPILOT.md        # Démarrage rapide Copilot (généré)
├── docs/
│   ├── ARCHITECTURE.md           # Ce fichier
│   ├── ARCHITECTURE.template.md  # Template à copier dans les projets (Claude)
│   ├── ARCHITECTURE.copilot.template.md  # Même template, généré pour Copilot
│   ├── adr/                      # ADR + ADR-TEMPLATE.md
│   ├── diagrams/                 # Diagrammes d'orchestration (Mermaid, PlantUML)
│   └── plans/                    # Plans d'Action, rapports, archive/ (ADR 004)
├── scripts/                      # sync-claude-to-github, check-harness, package-*, tests/
├── tests/fixtures/sample-app/    # Projet fixture des scénarios d'évaluation (eval-scenarios.ps1)
├── .claude/
│   ├── agents/                   # 5 agents + README (configuration)
│   ├── skills/                   # voir « Skills » ci-dessous
│   ├── hooks/                    # guard.sh (PreToolUse) + role-boundaries.conf
│   ├── settings.json             # Permissions + hooks de ce dépôt (template : settings.template.json)
│   ├── CHANGELOG.md · PLANS.md · README.md
│   └── CLAUDE.md · CLAUDE.template.md
└── .github/                      # GÉNÉRÉ (agents, skills, instructions, hooks, copilot-instructions*.md, README.copilot.md) ; workflows/ écrits à la main
```

---

## 🔧 Composants Principaux

### 🤖 Agents (`.claude/agents/`)

| Agent | Fichier | Version | Modèle | Rôle |
|---|---|---|---|---|
| ⚫ MAINa | `Maina.agent.md` | v1.8 | `opus` | Maître orchestrateur — agent principal de session, crée le Plan d'Action, tient les gates |
| 🟠 ARCos | `Arcos.agent.md` | v4.12 | `opus` | Architecte en lecture seule : ≥ 2 options + recommandation |
| 🔵 DEVon | `Devon.agent.md` | v4.9 | `sonnet` | Implémentation + preuves (build, lint, tests existants) |
| 🟢 QALvin | `Qalvin.agent.md` | v4.10 | `sonnet` | Tests et couverture |
| 🟣 DOCly | `Docly.agent.md` | v4.8 | `sonnet` | Documentation, ADR |

Outils et skills Claude préchargés par agent : [`.claude/agents/README.md`](../.claude/agents/README.md).
Les sous-agents n'ont pas accès à `AskUserQuestion` : ils remontent leurs questions (`❓ Questions pour 👤`)
à MAINa, qui les pose au gate.

### 🛠️ Skills (`.claude/skills/`)

| Catégorie | Skills | Chargement |
|---|---|---|
| Procédures | `plan-creation`, `plan-phase-execution`, `gate-protocol`, `adr-writing`, `parallel-guide`, `principes-codage` | Claude : préchargées par les agents concernés ; Copilot CLI : chargement selon pertinence + consigne explicite |
| Conventions projet | `conventions-orchestrator`, `-architect`, `-dev`, `-qa`, `-doc` | Claude : préchargées par le rôle ; Copilot CLI : templates projetés par `/init-harness` |
| Commandes | `/maina`, `/arcos`, `/devon`, `/qalvin`, `/docly`, `/maina-help`, `/init-harness`, `/update-harness` | Utilisateur uniquement (`disable-model-invocation: true`) |

`/arcos`, `/devon`, `/qalvin`, `/docly` s'exécutent en sous-agent forké (`context: fork`) ; `/maina`
s'exécute dans la session courante (gates interactifs).

### 🛡️ Garde-fous déterministes

Les règles absolues de `CLAUDE.md` sont **appliquées par l'outil**, pas seulement rappelées au modèle :

| Mécanisme | Fichier | Couvre |
|---|---|---|
| `permissions.deny` / `ask` | `.claude/settings.json` (template : `settings.template.json`) | Commandes destructives Bash/PowerShell, fichiers sensibles (`.env*`), chemins `.copilotignore` (`Read()`/`Edit()`, best-effort sur Grep/Glob) ; `git rm` → confirmation |
| Hook `PreToolUse` | `.claude/hooks/guard.sh` | Formes invisibles aux règles (`sh -c "rm …"`, `/bin/rm`, `git -C . reset --hard`, SQL `DROP`/`TRUNCATE`/`DELETE` sans `WHERE`), commandes et écritures visant `.copilotignore` |
| Frontières de rôle | `.claude/hooks/role-boundaries.conf` (lu par le hook) | DEVon ≠ tests/docs, QALvin = tests seulement, DOCly = docs seulement, MAINa = plans + statut ADR (champ `agent_type`) |

Hook en bash pur (aucun sous-processus, ~0,2 s par appel sous Git Bash), limité à Bash/PowerShell/Edit/Write/NotebookEdit ;
tests : `bash scripts/tests/guard.tests.sh`. Côté Copilot CLI, aucune garde native déterministe n'est annoncée :
les refus, exclusions et frontières observés reposent sur la prose, l'approbation interactive ou les contrôles
du harnais. `.copilotignore` n'est pas documenté comme mécanisme CLI ; `/dist/` n'est donc pas garanti par la CLI.

### 📄 Templates

| Fichier | Rôle |
|---|---|
| `.claude/CLAUDE.template.md` | Template de `CLAUDE.md` projet |
| `.claude/skills/conventions-*/SKILL.md` | Conventions par rôle (placeholders) |
| `.claude/skills/plan-creation/templates/plan.template.md` | Modèle de Plan d'Action (avec journal des gates) |
| `.claude/skills/plan-phase-execution/templates/phase-report.template.md` | Modèle de rapport de phase |
| `docs/ARCHITECTURE.template.md` | Template `docs/ARCHITECTURE.md` (source, chemins Claude) |
| `docs/ARCHITECTURE.copilot.template.md` | Même template généré pour Copilot CLI (chemins `.github/`) — ne pas éditer |
| `docs/adr/ADR-TEMPLATE.md` | Template ADR |
| `.claude/settings.template.json` | Permissions + hook de garde à fusionner dans `.claude/settings.json` |

---

## 📐 Conventions et Invariants

### Agents — génériques
- Aucune référence à un projet spécifique dans les `*.agent.md`
- Frontmatter natif Claude Code uniquement (`name`, `description`, `model`, `tools`, `skills`, `color`, …)
- Incrémenter la version à chaque modification comportementale

### Conventions projet — spécifiques
- Remplies projet par projet (`/init-harness`), maintenues via `/update-harness`
- Refléter les conventions réelles du code (pas d'hypothèse)

### Templates — placeholders clairs
- Format : `[DESCRIPTION_DE_CE_QUI_MANQUE]` (ex. `[NOM_DU_PROJET]`, `[COMMANDE_TEST]`)
- Exemples illustratifs en commentaire, jamais de valeurs d'un projet réel

### Plateformes
- Contenu propre à Claude : `<!-- claude-only -->…<!-- /claude-only -->` ; propre à Copilot : `<!-- copilot-only … -->`
- Skill dont la version Copilot diffère : `SKILL.copilot.md` à côté de `SKILL.md`

---

## 🗺️ Décisions Architecturales (ADR)

> Les décisions architecturales majeures sont documentées dans `docs/adr/`.  
> Format : `docs/adr/NNN-titre-court.md` — utiliser `docs/adr/ADR-TEMPLATE.md` comme base.

| # | Décision | Statut | Date |
|---|---|---|---|
| 001 | [Ajouter MAINa comme orchestrateur principal](adr/001-maina-orchestrateur.md) | Acceptée | 2026-06-25 |
| 002 | [`.claude/` = miroir généré de `.github/`](adr/002-claude-miroir-genere.md) | Remplacée par 003 | 2026-06-29 |
| 003 | [Claude-first : `.claude/` source unique, Copilot généré, OpenCode retiré](adr/003-claude-first-copilot-genere.md) | Acceptée | 2026-10-12 |
| 004 | [Plans d'Action dans `docs/plans/` (hors chemin protégé `.claude/`)](adr/004-plans-hors-chemin-protege.md) | Acceptée | 2026-10-12 |
| 005 | [Projection Copilot ciblée et vérifiée](adr/005-projection-copilot-verifiee.md) | Acceptée | 2026-10-13 |

> 💡 Chaque nouvelle décision majeure sur ce dépôt transverse doit faire l'objet d'un ADR.

---

## 🔄 Maintenance

### Mise à jour d'un agent ou d'un skill

1. Modifier `.claude/agents/<Agent>.agent.md` ou `.claude/skills/<nom>/SKILL.md` (jamais `.github/`)
2. Agent : incrémenter la version (ligne `> **Version**`) et documenter dans `.claude/CHANGELOG.md`
3. Régénérer Copilot : `scripts/sync-claude-to-github.ps1`, puis `-Check` (doit sortir en 0)

### Contrôles automatiques

- `scripts/check-harness.ps1` : cohérence (frontmatter, versions agent = CHANGELOG = ce document, liens,
  compteurs, taille de `CLAUDE.md`, settings/hooks, index des plans, génération Copilot)
- `scripts/tests/sync.tests.ps1` (générateur) · `scripts/tests/guard.tests.sh` (hook de garde)
- `scripts/tests/eval-scenarios.ps1` : scénarios comportementaux `claude -p` sur le fixture `tests/fixtures/sample-app/`
  (gates, lecture seule ARCos, frontières de rôle, garde-fous)
- `scripts/tests/eval-copilot-scenarios.ps1` : scénarios réels Copilot CLI S1–S7, appels payants plafonnés,
  `-DryRun`, `-Only`, `SELFTEST`
- Routine avant release : voir [`scripts/README.md`](../scripts/README.md) (+ `/doctor prompt-audit`)
- CI : `.github/workflows/harness-check.yml` sur PR et push `main` / `main-ai` (harnais sur `main-ai`)

### Mapping Copilot CLI

Modèles, outils et sous-agents Copilot CLI : `scripts/copilot-mapping.psd1` (voir
[`scripts/README.md`](../scripts/README.md)). `check-harness.ps1` valide indépendamment les outils autorisés,
ARCos en lecture seule, modèles au format identifiant de catalogue, parité des skills, présence de `tools` et
consigne de chargement. `scripts/Harness-Paths.psm1` applique les exclusions avant récursion. Les packages
bloquent si ce contrôle échoue, refusent l'écrasement et publient via `.partial` puis renommage.

---

## 📝 Historique des Versions

| Version | Date | Changements majeurs |
|---|---|---|
| v5.0 | 2026-10-12 | Claude-first (ADR 003) : `.claude/` source, Copilot généré, OpenCode retiré ; agents à frontmatter natif ; conventions par rôle en skills préchargés ; commandes `/init-harness`, `/update-harness` ; garde-fous déterministes (`settings.json` + hook `guard.sh`, frontières de rôle) ; gates outillés (`gate-protocol`, handoff) ; contrôles automatiques (`check-harness`, CI) |
| AP 006 | 2026-10-15 | Projection documentée et vérifiée pour GitHub Copilot CLI uniquement ; limites de guards, exclusions, rôles, skills, modèles et gates explicitées ; versions d'agents inchangées |
| v4.0 | 2026-06-29 | Modèle miroir : `.github/` source → `.claude/` généré (sync) ; ADR 002 ; ARCos recentré (MAINa crée le plan) |
| v3.2 | 2026-06-25 | Ajout MAINa (maître-orchestrateur) ; rationalisation agents ; skills `maina-help`, `compact-context` |
| v3.1 | 2026-06-11 | Suppression agent FINNops ; ajout skills `adr-writing` et `caveman-default` |
| v3.0 | 2026-05-28 | Activation globale du mode `caveman` dans tous les agents + compression des instructions |
| v2.1 | 2026-05-07 | Migration wiki → `/docs` ; ajout templates ARCHITECTURE.md et ADR |
| v2.0 | 2026-05-05 | Ajout parallélisation `/fleet` dans tous les agents |

---

## 🔗 Ressources

- **Guide `.claude/`** : [`.claude/README.md`](../.claude/README.md)
- **Guide Plans d'Action** : [`.claude/PLANS.md`](../.claude/PLANS.md)
- **Scripts** : [`scripts/README.md`](../scripts/README.md)
- **Diagrammes** : [`docs/diagrams/`](diagrams/) (séquence, activité, flux Mermaid)
- **Guides de démarrage** : [`QUICK_START_CLAUDE.md`](../QUICK_START_CLAUDE.md) · [`QUICK_START_COPILOT.md`](../QUICK_START_COPILOT.md)
- **ADRs** : [`docs/adr/`](./adr/)
