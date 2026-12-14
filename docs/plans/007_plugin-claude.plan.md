# Plan d'Action 007 — Distribution du harnais en plugin Claude Code

**Statut :** ✅ Complété (PR #21 et #22 fusionnées) · **Date :** 2026-12-14 · **ADR :** [006](../adr/006-distribution-plugin.md)

## Objectif

Rendre les 5 agents communs et leurs skills installables comme plugin Claude Code (`vzw-agents`, marketplace
`vzwingma`), en local et dans les sessions cloud, pour « Gestion de Budget » et « DomoticZ / Domotique mobile ».

## Critères d'acceptation

- `claude plugin validate .` passe ; une session `--plugin-dir` liste `vzw-agents:MAINa` … `vzw-agents:DOCly`.
- `scripts/check-harness.ps1`, `sync.tests.ps1` et `guard.tests.sh` passent.
- `PLUGIN.md` donne l'installation locale, le snippet `settings.json` et la procédure cloud.

## Tâches

| Tâche | Contenu | Statut |
|---|---|---|
| T1 | `.claude-plugin/plugin.json`, `marketplace.json`, `.claude/hooks/hooks.json` | ✅ |
| T2 | Agents : skills génériques préchargés aussi sous `vzw-agents:` ; MAINa : noms qualifiés | ✅ |
| T3 | `/arcos` `/devon` `/qalvin` `/docly` : délégation via l'outil `Agent` | ✅ |
| T4 | `guard.sh` : préfixe de plugin, `role-boundaries.conf` du plugin par défaut (+ tests) | ✅ |
| T5 | `/init-harness` : modèles lus depuis `${CLAUDE_PLUGIN_ROOT}` | ✅ |
| T6 | Docs : `PLUGIN.md`, ADR 006, CHANGELOG, README, quick start ; projection `.github/` régénérée | ✅ |

## Journal des gates

| Gate | Décision | Date |
|---|---|---|
| Nom du plugin | `vzw-agents` (choix 👤) | 2026-12-14 |
| Fusion PR | ✅ GO (#21 vers `main-ai`, #22 vers `main`) | 2026-12-14 |
