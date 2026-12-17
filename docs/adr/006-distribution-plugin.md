# ADR 006 — Distribution du harnais en plugin Claude Code

> **Template** : À partir de `docs/adr/ADR-TEMPLATE.md`.

---

**Date :** 2026-12-14
**Statut :** Acceptée (PR #21 et #22 fusionnées, 2026-12-14)
**Décideurs :** 👤 Développeur humain
**Amendement (2026-12-17) :** plugin renommé `vzw-agents` → `prisme` (suite **PRisMe**), choix du 👤 ; décision inchangée.

---

## Contexte

Les agents MAINa, ARCos, DEVon, QALvin et DOCly sont communs aux projets « Gestion de Budget » et
« DomoticZ / Domotique mobile ». Jusqu'ici, chaque projet en recevait une **copie** de `.claude/` (zip
`package-claude.ps1`), qui dérive dès que le dépôt transverse évolue. Le besoin : une configuration centrale,
versionnée, utilisable **en local et dans les sessions cloud**. La synchronisation Copilot `.github/` n'est
plus un besoin.

---

## Décision

**Nous avons décidé de** publier ce dépôt (branche `main-ai`) comme **plugin Claude Code `vzw-agents`** et
**marketplace `vzwingma`**, la racine du dépôt étant la racine du plugin :

- `.claude-plugin/plugin.json` pointe sur les sources existantes (`.claude/agents/*.agent.md`, skills génériques,
  `.claude/hooks/hooks.json`) : `.claude/` reste la source unique (ADR 003) ;
- skills `conventions-*` exclues du plugin : propres à chaque projet, copiées par `/vzw-agents:init-harness` ;
- pas de `version` dans le manifeste : chaque commit de `main-ai` est une version.

---

## Alternatives Considérées

### Option A : Copie de `.claude/` dans chaque projet (existant)

- Avantages : fonctionne partout (cloud inclus) sans configuration.
- Inconvénients : dérive des copies, mises à jour manuelles projet par projet.
- Raison du rejet : pas de configuration centrale.

### Option B : Dossier `plugins/vzw-agents/` séparé de `.claude/`

- Avantages : arborescence de plugin standard.
- Inconvénients : déplacement ou duplication des sources, scripts de contrôle et de projection à réécrire.
- Raison du rejet : coût sans bénéfice, le manifeste accepte des chemins personnalisés.

---

## Conséquences

### Positives
- Une installation par poste ; les dépôts consommateurs déclarent le plugin dans `.claude/settings.json`.
- Mises à jour par `claude plugin update` (ou auto-update de la marketplace).

### Négatives / Risques
- Noms préfixés en plugin (`vzw-agents:MAINa`, `/vzw-agents:maina`) : les agents préchargent les skills sous
  les deux noms ; `/arcos`, `/devon`, `/qalvin`, `/docly` délèguent via l'outil `Agent` plutôt que
  `context: fork` (résolution des agents de plugin dans `agent:` non documentée).
- Sessions cloud hébergées : `extraKnownMarketplaces` d'un dépôt n'y est pas appliqué ; la marketplace doit être
  ajoutée au compte claude.ai (Customize > Plugins), qui lit a priori la branche par défaut (`main`).

---

## Références

- Plan d'Action : [`docs/plans/007_plugin-claude.plan.md`](../plans/007_plugin-claude.plan.md)
- Guide : [`PLUGIN.md`](../../PLUGIN.md)
- Documentation : https://code.claude.com/docs/en/plugins/manifest-reference
