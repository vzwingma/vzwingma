# 🔌 Plugin Claude Code `vzw-agents`

Ce dépôt (branche `main-ai`) est aussi un **plugin Claude Code** et une **marketplace** :

| Élément | Fichier | Nom |
|---|---|---|
| Marketplace | `.claude-plugin/marketplace.json` | `vzwingma` |
| Plugin | `.claude-plugin/plugin.json` | `vzw-agents` |

Le plugin apporte, sans rien copier dans les projets :

- les 5 agents communs : `vzw-agents:MAINa`, `vzw-agents:ARCos`, `vzw-agents:DEVon`, `vzw-agents:QALvin`, `vzw-agents:DOCly` ;
- les skills génériques (toutes sauf `conventions-*`) : `/vzw-agents:maina`, `/vzw-agents:arcos`, `/vzw-agents:devon`, `/vzw-agents:qalvin`, `/vzw-agents:docly`,
  `/vzw-agents:maina-help`, `/vzw-agents:init-harness`, `/vzw-agents:update-harness`, plus les procédures préchargées
  (`plan-creation`, `plan-phase-execution`, `gate-protocol`, `parallel-guide`, `adr-writing`,
  `principes-codage`) ;
- le garde-fou `PreToolUse` (`.claude/hooks/hooks.json` → `guard.sh`).

Restent **propres à chaque projet** (créés par `/vzw-agents:init-harness`) : `.claude/CLAUDE.md`, les skills
`conventions-<rôle>`, `docs/ARCHITECTURE.md`, `docs/adr/`, `.claude/PLANS.md` et, si besoin d'adaptation,
`.claude/hooks/role-boundaries.conf` (sinon celui du plugin s'applique).

## Installer sur son poste (tous les dépôts)

```bash
claude plugin marketplace add vzwingma/vzwingma#main-ai
claude plugin install vzw-agents@vzwingma
```

Installation en portée utilisateur : le plugin est actif dans tous les dépôts du poste. Mise à jour :
`claude plugin update vzw-agents@vzwingma` (ou activer l'auto-update de la marketplace dans `/plugin`).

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
    "vzw-agents@vzwingma": true
  }
}
```

Effet : à l'ouverture du dépôt (dossier approuvé), Claude Code propose la marketplace et active le plugin pour
tout poste qui l'a installé. Une fois par clone : `claude plugin install vzw-agents@vzwingma --scope project`.

## Sessions cloud (claude.ai/code, projets)

Les sessions cloud hébergées par Anthropic **n'ajoutent pas** les marketplaces déclarées dans
`extraKnownMarketplaces` d'un dépôt. Pour le cloud, ajouter la marketplace au compte claude.ai :
[claude.ai/customize/plugins](https://claude.ai/customize/plugins) → **Add** → **Add marketplace** →
`vzwingma/vzwingma`, puis activer `vzw-agents`. Le plugin est alors synchronisé dans chaque nouvelle session cloud.

## Lancer

- `claude --agent vzw-agents:MAINa` (ou `claude --agent MAINa` s'il n'y a pas d'ambiguïté) ;
- ou `/vzw-agents:maina <besoin>` dans une session ;
- travail ciblé : `/vzw-agents:arcos`, `/vzw-agents:devon`, `/vzw-agents:qalvin`, `/vzw-agents:docly` `<demande>` ;
- première fois dans un dépôt : `/vzw-agents:init-harness`.

## Développer le plugin

- Sources : `.claude/agents/`, `.claude/skills/`, `.claude/hooks/` (le manifeste pointe dessus ; les skills
  `conventions-*` sont exclues du plugin).
- Tester sans installer : `claude --plugin-dir <chemin-du-clone>` depuis un autre dépôt.
- Valider : `claude plugin validate .`
- Version : aucune `version` dans `plugin.json` → chaque commit de `main-ai` est une nouvelle version.
