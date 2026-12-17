# Agents — Historique des versions

> Ce fichier centralise l'historique des changements de tous les agents.
> Chaque agent référence ce fichier à la place du bloc inline `> **Changements...`.

---

## Renommage PRisMe — 2026-12-17

- Le harnais s'appelle désormais **PRisMe** et le plugin `vzw-agents` devient `prisme` : préfixes `/prisme:…` et
  `prisme:<Agent>`, installation `prisme@vzwingma`. Migration : [`PLUGIN.md`](../PLUGIN.md). Aucun changement de
  comportement des agents.
- README racine réécrit (présentation de PRisMe) ; `.claude/README.md` corrigé (source de vérité, structure,
  cible Copilot). Le guide Copilot est généré en `.github/README.copilot.md` : un `.github/README.md` masquait le
  README racine sur GitHub.

---

<!-- claude-only -->
## Synchronisation GitHub Copilot — 2026-12-15

- Aucun changement de comportement côté Claude. Blocs `copilot-only` des agents, skills et docs alignés sur la cible
  GitHub Copilot CLI validée (branche `fix/revalidate_gh_copilot`) ; variantes `SKILL.copilot.md` pour `init-harness`
  et `maina` ; versions des agents incrémentées (source partagée).
- Générateur `scripts/sync-claude-to-github.ps1` : champ Copilot `skills:`, MAINa `disable-model-invocation: true`
  (plus de champ `agents:`), conventions en `.github/instructions/roles/<rôle>.template.md` sans `applyTo`, hook
  garde-fou Copilot copié depuis `scripts/copilot-assets/hooks/`, marqueur `copilot-literal` (texte non substitué).

---

<!-- /claude-only -->
<!-- copilot-literal
## Migration GitHub Copilot CLI — 2026-12-15

Audit de compatibilité du harnais (porté depuis Claude Code) avec GitHub Copilot CLI `1.0.128-0`, puis correction.

- **Agents** : champ `agents:` de MAINa retiré (ignoré avec avertissement par la CLI) ; MAINa en
  `disable-model-invocation: true` (agent principal uniquement : `copilot --agent MAINa` / `/agent MAINa`) ;
  préchargement des skills par le champ `skills:` (vérifié : précharge, ne restreint pas) ; liens
  `.github/README.md` (inexistant) → `.github/agents/README.md`.
- **Conventions par rôle** : `.github/instructions/<rôle>.instructions.template.md` →
  `.github/instructions/roles/<rôle>.template.md`, sans `applyTo` ; fichiers générés `roles/<rôle>.md`, lus
  uniquement par l'agent concerné (le motif `*.instructions.md` les aurait chargés dans toutes les sessions).
  Références aux skills `conventions-*` (supprimées) corrigées.
- **Skills** : `/init-harness` réparé (modèles requis inexistants, source plugin `${CLAUDE_PLUGIN_ROOT}`,
  contradiction « ancien format », étape manquante) ; `/update-harness` aligné ; `/maina` n'invoque plus MAINa en
  sous-agent et rappelle comment le lancer (`/agent MAINa`, `copilot --agent MAINa -i "…"`).
- **Garde-fou** : hook `preToolUse` `.github/hooks/guard.json` (`guard.ps1` / `guard.sh`, motifs partagés
  `guard-patterns.txt`) qui refuse les commandes shell destructives des règles absolues ; `.gitattributes`
  (`*.sh` en LF).
- **Retraits** : skills Claude non portables (`cavecrew`, suite `caveman*`) ; références aux scripts
  `sync-claude-to-github.ps1`, `check-harness.ps1`, `copilot-mapping.psd1` et au plugin `vzw-agents`.
- **Docs** : `README.md` réaligné sur `QUICK_START_COPILOT.md` (plus de prompt files VS Code, `SETUP_CHECKLIST.md`,
  `.github/plans/`) ; section « Mode communication » du template neutre (mode concis) ; `.claude/CLAUDE.md` et
  `claude --agent` remplacés ; exemples de plans inexistants retirés de `PLANS.md`.

---
-->

## Mode « dev senior paresseux » (Ponytail) — 2026-12-15

- DEVon adopte le plus petit changement complet : périmètre et impacts listés avant d'écrire, échelle de
  réutilisation (existant → standard → dépendance installée → minimum de code), règles de raccourci et liste de ce
  qu'il ne faut jamais sacrifier. Tests et fixtures cassés restent à 🟢 QALvin (frontière de rôle).

---

## Principes de codage — 2026-12-14

- Nouveau skill `principes-codage`, adapté des Karpathy Guidelines (MIT) : hypothèses explicites avant d'agir,
  simplicité d'abord, modifications chirurgicales, exécution pilotée par des critères vérifiables. Préchargé par
  ARCos, DEVon et QALvin ; ajouté au plugin `vzw-agents`.
- `plan-creation` : critères et tâches vérifiables (`→ vérif : …`). `gate-protocol` : contrôle du diff avant Gate #2.

---

## Plugin `vzw-agents` — 2026-12-14

- Le dépôt devient un **plugin Claude Code** (`.claude-plugin/plugin.json`) et une **marketplace** (`vzwingma`,
  `.claude-plugin/marketplace.json`) : 5 agents, les skills génériques et le garde-fou `PreToolUse`
  (`.claude/hooks/hooks.json`). Les skills `conventions-*` restent propres à chaque projet (copiées par `/init-harness`).
- En plugin, agents et skills sont préfixés : `vzw-agents:MAINa`, `/vzw-agents:maina`… Les agents préchargent les skills
  génériques sous les deux noms (`plan-creation` et `vzw-agents:plan-creation`) ; le nom absent est ignoré.
- `/arcos`, `/devon`, `/qalvin`, `/docly` : délégation par l'outil `Agent` (nom court ou `vzw-agents:<Agent>`) au lieu de
  `context: fork` + `agent:`, dont la résolution des agents de plugin n'est pas documentée.
- `guard.sh` : préfixe de plugin ignoré dans `agent_type` ; `role-boundaries.conf` lu dans le projet, sinon dans le plugin.
- `/init-harness` : copie les modèles depuis le plugin (`${CLAUDE_PLUGIN_ROOT}`) ; ne recopie plus agents, skills ni hook.

---

## Audit des prompts — 2026-12-14 (skills)

- `conventions-orchestrator` : suppression de l'exception « tâche triviale » (contredisait la frontière de rôle de MAINa).
- `parallel-guide` : parallélisation dans le même checkout sur fichiers disjoints ; worktree seulement à la demande
  du 👤, qui fusionne (MAINa ne modifie pas le code). Aucune version d'agent modifiée.

---

## AP 006 — 2026-10-15

- Documentation alignée sur la projection vérifiée vers GitHub Copilot CLI uniquement.
- Limites observées, mapping des outils/modèles, chargement des skills, contrôles, packages et scénarios
  documentés ; aucune version d'agent modifiée.

---

## ⚫ MAINa

- **v1.0** : Création nouvel agent maitre-orchestrateur. Point d'entrée principal, support `/help` et `@MAINa /help`, orchestration stricte ARCos → DEVon → QALvin → DOCly avec validations humaines entre phases.
- **v1.1** : Renommage commande `/help` → `/maina-help`. Création Skill `maina-help` (applyTo: **) pour aide orchestration. Version MAINa passe à v1.1.
- **v1.2** : MAINa prend responsabilité création Plan d'Action (skill plan-creation). Peut consulter ARCos (et autres agents) pour analyse solutions + recommandation avant rédiger le plan. ARCos redevient expert consulté — ne crée plus le plan. Workflow mis à jour : consultation ARCos → MAINa produit plan en mode PLAN → validation humaine obligatoire → implémentation.
- **v1.2 → v1.3** : Bloc sécurité allégé — opérations destructives + `.copilotignore` externalisés vers skills `safety-rules` et `copilotignore` (`applyTo: **`). Règle MAINa-spécifique (pas de clôture sans validations 👤) conservée.
- **v1.3 → v1.4** : Ajout lecture `.claude/instructions/orchestrator.instructions.md` au démarrage pour appliquer les spécificités projet MAINa.
- **v1.4 → v1.5** (AP 005 P2-P8) : Frontmatter natif (`model: opus`, `tools` explicites dont `AskUserQuestion`/`Agent`/`SendMessage`, `skills: [plan-creation]`, `color`) ; retrait `applyTo`/`agents`. Conçu pour tourner en **agent principal** de session : un sous-agent n'a pas `AskUserQuestion` → gates impossibles. Gates numérotés #0→#4 et consignés dans le « Journal des gates » ; questions des sous-agents relayées via section `❓ Questions pour 👤` ; plus de parallélisation entre phases séparées par un gate. Version sortie de la description. P3 : préchargement skill `conventions-orchestrator` (remplace la lecture de `.claude/instructions/orchestrator.instructions.md`). P5 : skill `gate-protocol` préchargé (preuves par gate, revue `/code-review` + `/security-review` avant Gate #2, GO/AJUSTER/STOP, journal) ; délégations exigeant le bloc `handoff` ; ADR `Proposée` avant Gate #1, `Acceptée` au GO. P8 : Plans d'Action dans `docs/plans/` (ADR 004).
- **v1.5 → v1.6** (plugin `vzw-agents`, 2026-12-14) : Lancement et délégation documentés en plugin (`claude --agent vzw-agents:MAINa`, `subagent_type` `vzw-agents:<Agent>`) ; skills génériques préchargés aussi sous leur nom qualifié `vzw-agents:`.
- **v1.6 → v1.7** (principes de codage, 2026-12-14) : Intake : critères d'acceptation vérifiables, hypothèses et interprétations explicitées (skill `principes-codage`).
- **v1.7 → v1.8** (migration Copilot CLI, 2026-12-15) : <!-- claude-only -->aucun changement côté Claude (projection Copilot uniquement).<!-- /claude-only --><!-- copilot-literal `agents:` retiré, `disable-model-invocation: true` (agent principal uniquement), `skills: [plan-creation, gate-protocol]`, conventions `.github/instructions/roles/orchestrator.md`, délégation par l'outil `agent`. -->

---

## 🟠 ARCos

- **v2.0 → v2.1** : Migration wiki → `/docs`. Ajout responsabilité ADR dans `docs/adr/`.
- **v2.1 → v2.2** : Ajout lecture obligatoire `docs/ARCHITECTURE.md` au démarrage.
- **v2.2 → v2.3** : Index plans simplifié (sans phases) + màj obligatoire `.claude/plans/README.md` lors changement statut plan.
- **v2.3 → v2.4** : Ajout étape obligatoire présentation ≥2 solutions avec analyse avantages/inconvénients/risques/impacts + recommandation, avant décision humaine.
- **v2.4 → v2.5** : Extraction procédures Plans Action et /fleet en skills partagés (`.claude/skills/`). Sections AP et /fleet réduites aux spécificités ARCos (orchestration, création plan).
- **v2.5 → v2.6** : Alignement sur nouvelle arborescence vrais skills (`.claude/skills/<nom>/SKILL.md`).
- **v2.6 → v2.7** : Ajout skill `adr-writing` (`.claude/skills/adr-writing/SKILL.md`). ARCos prépare contenu ADR, DOCly rédige fichier. Référence explicite skill après accord humain sur solution.
- **v2.7 → v2.8** : Ajout interdictions opérations destructives.
- **v2.8 → v2.9** : Ajout règle absolue respect `.copilotignore`.
- **v2.9 → v2.10** : Migration vers Sonnet 4.6 pour capacités planification/architecture améliorées.
- **v2.10 → v3.0** : Ajout instruction globale activation/usage du skill `caveman` et compression des consignes.
- **v3.0 → v3.1** : Suppression instruction globale caveman (déplacée vers skill `caveman-default`, `applyTo: "**"`). Évite chargements multiples par session.
- **v3.1 → v4.0** : Sync depuis OpenCode v4.0. Corps mis à jour. Frontmatter Claude conservé (model, tools). Chemins `.claude/` conservés.
- **v4.0 → v4.1** : Externalisation changelog dans ce fichier. Réduction taille agent ~2KB.
- **v4.1 → v4.2** : Descriptions frontmatter raccourcies. Relations inter-agents externalisées vers `.claude/README.md`.
- **v4.2 → v4.3** : ARCos recentré sur architecture/planification. MAINa devient point d'entrée orchestration.
- **v4.3 → v4.4** : Retrait responsabilité création Plan d'Action. MAINa crée le plan après consultation ARCos. ARCos = expert archi consulté, exécute tâches T*.* assignées. Section "Créer et Exécuter un Plan d'Action" remplacée par "Exécuter les tâches assignées".
- **v4.4 → v4.5** : Suppression contradictions résiduelles du modèle pré-MAINa (création WBS, orchestration inter-agents, « format sortie = plan »). ARCos recentré sur analyse & conception : propose un découpage candidat en entrée, MAINa crée et orchestre le Plan d'Action.
- **v4.5 → v4.6** : Suppression des blocs inline « opérations destructives » + « `.copilotignore` » (désormais couverts par skills `safety-rules` + `copilotignore`, `applyTo: **`). Remplacés par un rappel d'une ligne.
- **v4.6 → v4.7** : Élagage (214 → ~110 lignes) — fusion des 5 restatements du workflow (Coordination/Séquencement/Points contrôle/Cas limites), suppression des sections « Découpage travail » + « Tâches DEVon/QALvin/DOCly » du format de sortie (résidu du modèle créateur-de-plan). Corps aligné sur le frontmatter : ARCos = analyse + conception + découpage candidat en entrée à MAINa. Workflow global renvoyé à `.claude/README.md` (source unique).
- **v4.7 → v4.8** (AP 005 P2-P8) : Frontmatter natif (`model: opus`, `effort: high`, outils **lecture seule** `Read, Grep, Glob, WebFetch, WebSearch, Skill`, `skills: [adr-writing, plan-phase-execution]`) ; retrait `applyTo`/`agents`. Pas de `memory` (activerait Write/Edit). Pas d'échange direct avec 👤 : questions + point de décision rendus à MAINa (Gate #0). Rapport de phase rendu à MAINa qui l'écrit. P3 : préchargement skill `conventions-architect` (remplace la lecture de `.claude/instructions/architect.instructions.md`), section parallélisation → skill `parallel-guide`. P5 : bloc `handoff` en fin de réponse. P8 : Plans d'Action dans `docs/plans/` (ADR 004).
- **v4.8 → v4.9** (plugin `vzw-agents`, 2026-12-14) : Skills génériques préchargés aussi sous leur nom qualifié `vzw-agents:` (plugin).
- **v4.9 → v4.10** (principes de codage, 2026-12-14) : Skill `principes-codage` préchargé ; interprétations et hypothèses explicitées ; option la plus simple toujours comparée ; flexibilité seulement si demandée.
- **v4.10 → v4.11** (2026-12-15) : Construire vs acheter : ordre de réutilisation explicite (projet → standard → dépendance installée → nouvelle dépendance).
- **v4.11 → v4.12** (migration Copilot CLI, 2026-12-15) : <!-- claude-only -->aucun changement côté Claude (projection Copilot uniquement).<!-- /claude-only --><!-- copilot-literal `skills: [adr-writing, plan-phase-execution, principes-codage]` ; conventions `.github/instructions/roles/architect.md`. -->

---

## 🔵 DEVon

- **v1.9 → v2.0** : Ajout instruction parallélisation avec /fleet.
- **v2.0 → v2.1** : Ajout règle synchro obligatoire `.claude/plans/README.md` (index plans + statut global uniquement).
- **v2.1 → v2.2** : Extraction procédures Plans Action et /fleet en skills partagés (`.claude/skills/`). Section AP réduite aux spécificités DEVon.
- **v2.2 → v2.3** : Alignement sur nouvelle arborescence vrais skills (`.claude/skills/<nom>/SKILL.md`).
- **v2.3 → v2.4** : Ajout interdictions opérations destructives.
- **v2.4 → v2.5** : Ajout règle absolue respect `.copilotignore`.
- **v2.5 → v2.6** : Confirmation modèle Claude Sonnet 4.6 pour développement optimal.
- **v2.6 → v3.0** : Ajout instruction globale activation/usage du skill `caveman` et compression des consignes.
- **v3.0 → v3.1** : Suppression instruction globale caveman (déplacée vers skill `caveman-default`, `applyTo: "**"`). Évite chargements multiples par session.
- **v3.1 → v4.0** : Sync depuis OpenCode v4.0. Corps mis à jour. Frontmatter Claude conservé (model, tools). Chemins `.claude/` conservés.
- **v4.0 → v4.1** : Externalisation changelog dans ce fichier. Réduction taille agent ~2KB.
- **v4.1 → v4.2** : Description réduite. Delegation gardee concise ; workflow global deplace vers `.claude/README.md`.
- **v4.2 → v4.3** : Suppression des blocs inline « opérations destructives » + « `.copilotignore` » (couverts par skills `safety-rules` + `copilotignore`, `applyTo: **`).
- **v4.3 → v4.4** (AP 005 P2-P5) : Frontmatter natif (`model: sonnet`, `tools: Read, Edit, Write, Bash, Grep, Glob, TodoWrite, Skill`, `skills: [plan-phase-execution]`) ; retrait `applyTo`/`agents`. Tâches reçues du Plan d'Action (MAINa) ; preuve exigée (build + lint + tests existants) ; relais DOCly après Gate #3 uniquement ; questions via `❓ Questions pour 👤`. P3 : préchargement skill `conventions-dev` (remplace la lecture de `.claude/instructions/dev.instructions.md`), section parallélisation → skill `parallel-guide`. P5 : relais via bloc `handoff` (preuves build/lint/tests).
- **v4.4 → v4.5** (audit des prompts du 2026-12-14) : méthodologie, checklists et cas génériques condensés en une liste d'attendus et le livrable.
- **v4.5 → v4.6** (plugin `vzw-agents`, 2026-12-14) : Skills génériques préchargés aussi sous leur nom qualifié `vzw-agents:` (plugin).
- **v4.6 → v4.7** (principes de codage, 2026-12-14) : Skill `principes-codage` préchargé : minimum de code, diff chirurgical rattaché aux tâches, plan `étape → vérif`.
- **v4.7 → v4.8** (2026-12-15) : Mode « dev senior paresseux » (inspiré de Ponytail) : périmètre + impacts avant d'écrire, plus petit changement complet par ordre de réutilisation, correctif à la cause racine après recherche des appelants, raccourcis commentés, garde-fous jamais sacrifiés ; livrable terminé par ce qui est écarté ou non vérifié et les risques.
- **v4.8 → v4.9** (migration Copilot CLI, 2026-12-15) : <!-- claude-only -->aucun changement côté Claude (projection Copilot uniquement).<!-- /claude-only --><!-- copilot-literal `skills: [plan-phase-execution, principes-codage]` ; conventions `.github/instructions/roles/dev.md`. -->

---

## 🟢 QALvin

- **v1.9 → v2.0** : Ajout instruction parallélisation avec /fleet.
- **v2.1 → v2.2** : Déplacement validations QA spécifiques projet vers `.claude/instructions/qa.instructions.md`.
- **v2.2 → v2.3** : Ajout synchronisation obligatoire `.claude/plans/README.md` lors changements statut plan.
- **v2.3 → v2.4** : Extraction procédures Plans d'Action et /fleet en skills partagés (`.claude/skills/`). Section AP réduite aux spécificités QALvin.
- **v2.4 → v2.5** : Alignement sur nouvelle arborescence vrais skills (`.claude/skills/<nom>/SKILL.md`).
- **v2.5 → v2.6** : Ajout interdictions opérations destructives.
- **v2.6 → v2.7** : Ajout règle absolue respect `.copilotignore`.
- **v2.7 → v2.8** : Migration vers Claude Haiku 4.5 pour exécution rapide efficace tests.
- **v2.8 → v3.0** : Ajout instruction globale activation/usage du skill `caveman` et compression des consignes.
- **v3.0 → v3.1** : Suppression instruction globale caveman (déplacée vers skill `caveman-default`, `applyTo: "**"`). Évite chargements multiples par session.
- **v3.1 → v4.0** : Sync depuis OpenCode v4.0. Corps mis à jour. Frontmatter Claude conservé (model, tools). Chemins `.claude/` conservés.
- **v4.0 → v4.1** : Externalisation changelog dans ce fichier. Réduction taille agent ~2KB.
- **v4.1 → v4.2** : Description réduite. Section relations retiree au profit de `.claude/README.md`.
- **v4.2 → v4.3** : Suppression des blocs inline « opérations destructives » + « `.copilotignore` » (couverts par skills `safety-rules` + `copilotignore`, `applyTo: **`).
- **v4.3 → v4.4** : Agent rendu stack-neutre — React/Jest retirés du corps générique au profit de principes de test framework-agnostiques. Concret React/Testing Library conservé en exemples/placeholders dans `qa.instructions.template.md`.
- **v4.4 → v4.5** (AP 005 P2-P5) : Frontmatter natif (`model: sonnet`, `tools: Read, Edit, Write, Bash, Grep, Glob, TodoWrite, Skill`, `skills: [plan-phase-execution]`) ; retrait `applyTo`/`agents`. Intervient après Gate #2, relais DOCly après Gate #3 ; questions via `❓ Questions pour 👤` ; séparateur parasite retiré. P3 : préchargement skill `conventions-qa` (remplace la lecture de `.claude/instructions/qa.instructions.md`), section parallélisation → skill `parallel-guide`. P5 : preuves obligatoires (résultats, couverture vs seuil, détection de régression) + bloc `handoff`.
- **v4.5 → v4.6** (audit des prompts 2026-12-14) : détection de régression prouvée en faussant un mock ou une fixture côté test ; l'ancienne consigne (casser le code de production) contredisait la frontière de rôle de QALvin.
- **v4.6 → v4.7** (audit des prompts du 2026-12-14) : tutoriel de test générique (orienté front) condensé en exigences de test ; preuves avant handoff inchangées.
- **v4.7 → v4.8** (plugin `vzw-agents`, 2026-12-14) : Skills génériques préchargés aussi sous leur nom qualifié `vzw-agents:` (plugin).
- **v4.8 → v4.9** (principes de codage, 2026-12-14) : Skill `principes-codage` préchargé : un test par critère d'acceptation, test qui reproduit le bug, pas de tests spéculatifs.
- **v4.9 → v4.10** (migration Copilot CLI, 2026-12-15) : <!-- claude-only -->aucun changement côté Claude (projection Copilot uniquement).<!-- /claude-only --><!-- copilot-literal `skills: [plan-phase-execution, principes-codage]` ; seuil de couverture lu dans `.github/instructions/roles/qa.md` (ex-skill `conventions-qa`). -->

---

## 🟣 DOCly

- **v2.0 → v2.1** : Migration wiki → `/docs`. Ajout `docs/ARCHITECTURE.md` obligatoire + `docs/adr/`.
- **v2.1 → v2.2** : Ajout règle maintenance `.claude/plans/README.md` (index plans + statut global seulement).
- **v2.2 → v2.3** : Extraction procédures Plans d'Action + /fleet en skills partagés (`.claude/skills/`). Section AP réduite aux spécificités DOCly.
- **v2.3 → v2.4** : Alignement nouvelle arbo vrais skills (`.claude/skills/<nom>/SKILL.md`).
- **v2.4 → v2.5** : Ajout interdictions opérations destructives.
- **v2.5 → v2.6** : Ajout règle absolue respect `.copilotignore`.
- **v2.6 → v2.7** : Migration vers Claude Sonnet 4.6 pour amélioration qualité doc.
- **v2.7 → v3.0** : Ajout instruction globale activation/usage du skill `caveman` et compression des consignes.
- **v3.0 → v3.1** : Suppression instruction globale caveman (déplacée vers skill `caveman-default`, `applyTo: "**"`). Évite chargements multiples par session.
- **v3.1 → v4.0** : Sync depuis OpenCode v4.0. Corps mis à jour. Frontmatter Claude conservé (model, tools). Chemins `.claude/` conservés.
- **v4.0 → v4.1** : Externalisation changelog dans ce fichier. Réduction taille agent ~2KB.
- **v4.1 → v4.2** : Description réduite. Vue transverse centralisee dans `.claude/README.md`.
- **v4.2 → v4.3** : Suppression des blocs inline « opérations destructives » + « `.copilotignore` » (couverts par skills `safety-rules` + `copilotignore`, `applyTo: **`).
- **v4.3 → v4.4** (AP 005 P2-P5) : Frontmatter natif (`model: sonnet`, `tools: Read, Edit, Write, Grep, Glob, Skill`, `skills: [plan-phase-execution, adr-writing]`) ; retrait `applyTo`/`agents`. Intervient après Gate #3 ; questions via `❓ Questions pour 👤`. P3 : préchargement skill `conventions-doc` (remplace la lecture de `.claude/instructions/doc.instructions.md`), section parallélisation → skill `parallel-guide`. P5 : bloc `handoff` ; exception : rédaction ADR `Proposée` entre Gate #0 et Gate #1.
- **v4.4 → v4.5** (audit des prompts 2026-12-14) : exemples de code vérifiés contre le code (DOCly n'exécute rien) ; ambiguïtés remontées via `❓ Questions pour 👤` ; contenu ADR reçu de MAINa (skill `adr-writing` aligné).
- **v4.5 → v4.6** (audit des prompts du 2026-12-14) : méthodologie, double checklist et cas génériques condensés en priorité, exigences et sortie.
- **v4.6 → v4.7** (plugin `vzw-agents`, 2026-12-14) : Skills génériques préchargés aussi sous leur nom qualifié `vzw-agents:` (plugin).
- **v4.7 → v4.8** (migration Copilot CLI, 2026-12-15) : <!-- claude-only -->aucun changement côté Claude (projection Copilot uniquement).<!-- /claude-only --><!-- copilot-literal `skills: [plan-phase-execution, adr-writing]` ; conventions `.github/instructions/roles/doc.md`. -->

