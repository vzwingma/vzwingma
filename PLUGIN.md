# 🔌 PRisMe — plugin Claude Code `prisme`

> **PRisMe** : un prisme décompose la demande en couleurs, une par agent (⚫ MAINa, 🟠 ARCos…), et l'équipe peut
> grandir sans changer de nom. Lu « **PR is Me** » : la pull request, c'est moi, l'humain garde la main (gates #0→#4).

Ce dépôt (branche `main-ai`) est aussi un **plugin Claude Code** et une **marketplace** :

| Élément | Fichier | Nom |
|---|---|---|
| Marketplace | `.claude-plugin/marketplace.json` | `vzwingma` |
| Plugin | `.claude-plugin/plugin.json` | `prisme` |

Le plugin apporte, sans rien copier dans les projets :

- les 5 agents communs : `prisme:MAINa`, `prisme:ARCos`, `prisme:DEVon`, `prisme:QALvin`, `prisme:DOCly` ;
- les skills génériques (toutes sauf `conventions-*`) : `/prisme:maina`, `/prisme:arcos`, `/prisme:devon`, `/prisme:qalvin`, `/prisme:docly`,
  `/prisme:maina-help`, `/prisme:init-harness`, `/prisme:update-harness`, plus les procédures préchargées
  (`plan-creation`, `plan-phase-execution`, `gate-protocol`, `parallel-guide`, `adr-writing`,
  `principes-codage`) ;
- le garde-fou `PreToolUse` (`.claude/hooks/hooks.json` → `guard.sh`).

Restent **propres à chaque projet** (créés par `/prisme:init-harness`) : `.claude/CLAUDE.md`, les skills
`conventions-<rôle>`, `docs/ARCHITECTURE.md`, `docs/adr/`, `.claude/PLANS.md` et, si besoin d'adaptation,
`.claude/hooks/role-boundaries.conf` (sinon celui du plugin s'applique).

## Installer sur son poste (tous les dépôts)

```bash
claude plugin marketplace add vzwingma/vzwingma#main-ai
claude plugin install prisme@vzwingma
```

Installation en portée utilisateur : le plugin est actif dans tous les dépôts du poste. Mise à jour :
`claude plugin update prisme@vzwingma` (ou activer l'auto-update de la marketplace dans `/plugin`).

## Déclarer le plugin dans un dépôt consommateur

À fusionner dans le `.claude/settings.json` du dépôt :

```json
{
  "extraKnownMarketplaces": {
    "vzwingma": {
      "source": { "source": "github", "repo": "vzwingma/vzwingma", "ref": "main-ai" }
    }
  },
  "enabledPlugins": {
    "prisme@vzwingma": true
  }
}
```

Effet : à l'ouverture du dépôt (dossier approuvé), Claude Code propose la marketplace et active le plugin pour
tout poste qui l'a installé. Une fois par clone : `claude plugin install prisme@vzwingma --scope project`.

## Sessions cloud (claude.ai/code, projets)

Les sessions cloud hébergées par Anthropic **n'ajoutent pas** les marketplaces déclarées dans
`extraKnownMarketplaces` d'un dépôt. Pour le cloud, ajouter la marketplace au compte claude.ai :
[claude.ai/customize/plugins](https://claude.ai/customize/plugins) → **Add** → **Add marketplace** →
`vzwingma/vzwingma`, puis activer `prisme`. Le plugin est alors synchronisé dans chaque nouvelle session cloud.

## Lancer

- `claude --agent prisme:MAINa` (ou `claude --agent MAINa` s'il n'y a pas d'ambiguïté) ;
- ou `/prisme:maina <besoin>` dans une session ;
- travail ciblé : `/prisme:arcos`, `/prisme:devon`, `/prisme:qalvin`, `/prisme:docly` `<demande>` ;
- première fois dans un dépôt : `/prisme:init-harness`.

## Migrer depuis `vzw-agents` (renommé le 2026-12-17)

Le plugin s'appelait `vzw-agents`. Sur chaque poste et dans chaque projet consommateur :

```bash
claude plugin uninstall vzw-agents@vzwingma
claude plugin marketplace update vzwingma
claude plugin install prisme@vzwingma
```

- `.claude/settings.json` des projets : `"vzw-agents@vzwingma"` → `"prisme@vzwingma"` dans `enabledPlugins` ;
- commandes et agents : préfixe `/vzw-agents:` → `/prisme:` (`claude --agent prisme:MAINa`) ;
- cloud : dans [claude.ai/customize/plugins](https://claude.ai/customize/plugins), désactiver `vzw-agents` et activer `prisme`.

## Développer le plugin

- Sources : `.claude/agents/`, `.claude/skills/`, `.claude/hooks/` (le manifeste pointe dessus ; les skills
  `conventions-*` sont exclues du plugin).
- Tester sans installer : `claude --plugin-dir <chemin-du-clone>` depuis un autre dépôt.
- Valider : `claude plugin validate .`
- Version : aucune `version` dans `plugin.json` → chaque commit de `main-ai` est une nouvelle version.
