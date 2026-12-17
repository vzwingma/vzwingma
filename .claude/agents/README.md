# 🤖 Agents Claude — PRisMe, architecture multi-agents

Système orchestré de 5 agents spécialisés pour structurer développement via Claude Code.

<!-- claude-only -->
## ⚙️ Configuration (frontmatter)

| Agent | Modèle | Outils | Skills préchargés |
|---|---|---|---|
| ⚫ MAINa | `opus` | AskUserQuestion, Agent, SendMessage, Read, Grep, Glob, Edit, Write, Bash, TodoWrite, Skill | `conventions-orchestrator`, `plan-creation`, `gate-protocol` |
| 🟠 ARCos | `opus` (`effort: high`) | Read, Grep, Glob, WebFetch, WebSearch, Skill — **lecture seule** | `conventions-architect`, `adr-writing`, `plan-phase-execution`, `principes-codage` |
| 🔵 DEVon | `sonnet` | Read, Edit, Write, Bash, Grep, Glob, TodoWrite, Skill | `conventions-dev`, `plan-phase-execution`, `principes-codage` |
| 🟢 QALvin | `sonnet` | Read, Edit, Write, Bash, Grep, Glob, TodoWrite, Skill | `conventions-qa`, `plan-phase-execution`, `principes-codage` |
| 🟣 DOCly | `sonnet` | Read, Edit, Write, Grep, Glob, Skill | `conventions-doc`, `plan-phase-execution`, `adr-writing` |

Sous-agents (ARCos, DEVon, QALvin, DOCly) : pas d'accès direct au 👤 → questions remontées dans une section `❓ Questions pour 👤`, relayées par MAINa au gate.

**Frontières de rôle appliquées** par le hook `.claude/hooks/guard.sh` (config `role-boundaries.conf`) : DEVon n'écrit ni tests ni docs, QALvin n'écrit que des tests et rapports, DOCly que de la documentation, MAINa que les plans et le statut des ADR ; ARCos est en lecture seule par ses outils.
<!-- /claude-only -->
<!-- copilot-only
## ⚙️ Configuration

Modèle, outils et skills préchargées : voir le frontmatter de chaque `*.agent.md`.

### Périmètre vérifié

Cible : GitHub Copilot CLI uniquement (vérifié avec `1.0.128-0`). VS Code et cloud agent sont hors périmètre ;
aucune affirmation de support ou de parité ne s'applique à ces surfaces.

| Agent | Modèle | Outils | Skills préchargées (`skills:`) |
|---|---|---|---|
| ⚫ MAINa | `claude-opus-5.5` | `agent, read, search, edit, execute, todo` | `plan-creation`, `gate-protocol` |
| 🟠 ARCos | `claude-opus-5.5` | `read, search, web` (lecture seule) | `adr-writing`, `plan-phase-execution`, `principes-codage` |
| 🔵 DEVon | `claude-sonnet-5.5` | `read, edit, execute, search, todo` | `plan-phase-execution`, `principes-codage` |
| 🟢 QALvin | `claude-sonnet-5.5` | `read, edit, execute, search, todo` | `plan-phase-execution`, `principes-codage` |
| 🟣 DOCly | `claude-sonnet-5.5` | `read, edit, search` | `plan-phase-execution`, `adr-writing` |

- **`skills:`** précharge le contenu des skills listées dans le contexte de l'agent ; les autres skills
  (`.github/skills/`) restent disponibles et chargées selon pertinence.
- **MAINa** porte `disable-model-invocation: true` : agent principal uniquement (`copilot --agent MAINa` ou
  `/agent MAINa`), jamais délégué comme sous-agent — ses gates exigent un échange direct avec 👤.
  `--agent` / `/agent` utilisent le champ `name` (sensible à la casse).
- **Conventions par rôle** : `.github/instructions/roles/<rôle>.md` (généré par `/init-harness` depuis
  `<rôle>.template.md`), lu uniquement par l'agent concerné — non chargé automatiquement par Copilot.
- **Garde-fou** : hook `preToolUse` `.github/hooks/guard.json` → `guard.ps1` (Windows) / `guard.sh` (macOS,
  Linux) ; refuse les commandes shell destructives listées dans `guard-patterns.txt`. Actif une fois le dossier
  approuvé (« trusted ») ; `/env` liste les hooks chargés.
-->

## 🎯 Agents

### ⚫ [MAINa](./Maina.agent.md) — Maître Orchestrateur

**Quand** : Point d'entrée pour tout travail complexe <!-- copilot-only — lancer `copilot --agent MAINa` ou `/agent MAINa` -->

Rôle : Comprendre besoin, créer le Plan d'Action, orchestrer workflow strict, imposer validations humaines entre phases.

**Workflow strict** :
1. Intake → Clarifier besoin
2. ARCos → Analyse solutions (≥2 options + reco)
3. Gate #0 → Choix solution par développeur
4. MAINa → Crée le Plan d'Action
5. Gate #1 → Validation plan
6. DEVon → Implémentation
7. Gate #2 → Validation code
8. QALvin → Tests
9. Gate #3 → Validation tests
10. DOCly → Documentation
11. Gate #4 → Clôture

---

### 🟠 [ARCos](./Arcos.agent.md) — Architecte (consulté par MAINa)

**Quand** : "Conçois une architecture pour", "Analyse les options pour"

Rôle : Analyse de solutions, conception, décisions architecturales. **MAINa** crée le Plan d'Action.

**Responsabilités** :
- Poser clarifications nécessaires
- Présenter ≥2 solutions alternatives + comparaison
- Fournir une recommandation motivée à MAINa
- Concevoir solution retenue + préparer contenu ADR
- Fournir le découpage candidat comme entrée au Plan d'Action de MAINa

**Points clés** :
- ✅ Pas coder — Réfléchir stratégiquement
- ✅ Proposer options, laisser choix au développeur
- ✅ Specs claires pour MAINa et agents en aval
- ❌ Pas créer le Plan d'Action (rôle MAINa)
- ❌ Pas présupposer détails implémentation

---

### 🔵 [DEVon](./Devon.agent.md) — Implémentateur

**Quand** : "Implémente cette fonctionnalité", "Code selon architecture"

Rôle : Implémentation code production.

**Responsabilités** :
- Traduire exigences en code qualité production
- Respecter patterns architecturaux + conventions projet
- Assurer code propre, testable, maintenable
- Identifier et gérer cas limites

**Points clés** :
- ✅ Implémenter exactement ce qui demandé, pas plus
- ✅ Étudier patterns existants
- ✅ Code compile, s'exécute, s'intègre correctement
- ❌ Pas de dérive périmètre
- ❌ Pas concevoir architecture
- ❌ Pas écrire tests

---

### 🟢 [QALvin](./Qalvin.agent.md) — Expert QA

**Quand** : "Écris des tests", "Ajoute tests unitaires"

Rôle : Tests unitaires, couverture qualité.

**Responsabilités** :
- Écrire tests unitaires complets (composants, services)
- Exécuter + vérifier passage avec couverture ≥80%
- Identifier cas limites, conditions erreur, scénarios frontières
- Mocker dépendances externes

**Points clés** :
- ✅ Minimum 80% couverture code
- ✅ Tests maintenables, lisibles
- ✅ Cas limites + erreurs couverts
- ❌ Pas écrire code implémentation
- ❌ Pas documenter

---

### 🟣 [DOCly](./Docly.agent.md) — Gardien Documentation

**Quand** : "Mets à jour doc", "Garde docs en sync"

Rôle : Documentation après code + tests validés.

**Responsabilités** :
- Mettre à jour README.md, `docs/ARCHITECTURE.md`
- Créer/maintenir ADRs dans `docs/adr/`
- Assurer cohérence terminologie, structure, qualité
- Identifier + corriger infos obsolètes

**Hiérarchie priorité** :
1. README.md (plus visible)
2. `docs/ARCHITECTURE.md` (**obligatoire**)
3. `docs/adr/` (décisions archi)
4. `docs/` guides détaillés
5. Instructions agents

**Points clés** :
- ✅ Tous exemples code vérifiés contre le code
- ✅ Liens valides, terminologie cohérente
- ✅ Aucune info obsolète
- ❌ Pas concevoir architecture
- ❌ Pas coder

---

## 📋 Workflow typique

```
👤 Développeur cadre besoin
    ↓
⚫ MAINa intake + clarification
    ↓
🟠 ARCos présente options → ✅ décision développeur (Gate #0)
    ↓
⚫ MAINa crée Plan d'Action → ✅ validation développeur (Gate #1)
    ↓
🔵 DEVon implémente → ✅ validation développeur (Gate #2)
    ↓
🟢 QALvin écrit tests → ✅ validation développeur (Gate #3)
    ↓
🟣 DOCly synchronise docs → ✅ validation développeur (Gate #4)
    ↓
✅ Clôture initiative
```

**Validation humaine obligatoire** à chaque étape avant progression.

---

## 🔐 Règles absolues

Tous agents respectent :
- ⛔ Ne JAMAIS supprimer fichiers/répertoires
- ⛔ Ne JAMAIS commandes SQL destructives
- ⛔ Ne JAMAIS `git clean`, `git reset --hard`
- ⛔ Ne JAMAIS modifier fichiers hors périmètre
- ⛔ Respect ABSOLU `.copilotignore` <!-- copilot-only (convention du harnais, non appliquée nativement par Copilot CLI) -->

<!-- copilot-only
Les commandes shell destructives sont refusées par le garde-fou `.github/hooks/guard.json`.
-->
En cas doute → demander confirmation développeur.

---

## 🚀 Démarrage

<!-- claude-only -->
```bash
# Pour projet simple ou décision rapide
@ARCos "Conçois architecture pour..."
```


```bash
# Pour initiative complète : MAINa en agent principal (gates interactifs)
claude --agent MAINa
```
<!-- /claude-only -->
<!-- copilot-only
```bash
# Initiative complète : MAINa comme agent principal de session
copilot --agent MAINa            # ou, dans une session ouverte : /agent MAINa
```

```text
# Agent ciblé depuis la session par défaut (délégation en sous-agent)
/arcos Conçois une architecture pour …
/devon Implémente la tâche T2.1 du plan docs/plans/001_….plan.md
/qalvin Teste le service …
/docly Mets à jour la doc après …
/maina-help
```
-->

<!-- claude-only -->
Chaque agent Claude lit ses instructions projet au démarrage si présentes.
<!-- /claude-only -->
<!-- copilot-only
Chaque agent précharge ses skills via `skills:` ; les autres skills restent chargées selon pertinence par la CLI.
-->
