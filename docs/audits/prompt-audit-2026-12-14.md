# Audit des prompts — 2026-12-14

## Hypothèses

- **Racine** : `C:\Users\vzwingma\IdeaProjects\vzwingma`.
- **Modèles cibles** (frontmatter des agents) : `opus` → Claude Opus 5.5 (MAINa, ARCos) ; `sonnet` → Claude Sonnet 5.5 (DEVon, QALvin, DOCly, skills et `CLAUDE.md` en session courante).
- **Historique git non consulté** : la commande de contrôle de `.git/config` a été refusée. Aucun finding ne s'appuie sur `git blame`.
- **Périmètre** : `.claude/` (agents, skills, `CLAUDE.md`, `CLAUDE.template.md`, `PLANS.md`, `README.md`).
- **Hors audit** :
  - `.github/` : généré depuis `.claude/` (ADR 003). Corriger la source puis resynchroniser.
  - `.claude/worktrees/` : autre checkout.
  - `.agents/skills/` (caveman) : code tiers, seulement cherché par motifs (majuscules impératives, « think step », « double-check »), pas lu ligne à ligne.
  - `tests/fixtures/` : données de test.
  - `.claude/CHANGELOG.md`, `docs/` : non chargés comme instructions.
  - Fichiers de configuration utilisateur hors dépôt.
- .env files, credential files, private keys, and a coding agent's settings and MCP files are outside this audit, so a prompt or model ID kept in one may not have been checked.

## Résumé

Trois problèmes principaux, tous des contradictions :

1. **QALvin doit casser le code de production pour le Gate #3, mais n'a pas le droit de le modifier** (hook de frontière de rôle).
2. **ARCos est censé « déléguer » l'ADR à DOCly** sans outil `Agent`.
3. **DOCly doit « tester » les exemples et « demander à l'utilisateur »** sans `Bash` ni accès au 👤.

Décompte : Groupe 1 (texte daté) 3 findings + 1 à signaler ; Groupe 2 (fichiers de config) 6 + 3 à signaler ; Groupe 3 (descriptions d'outils) 0 ; Groupe 4 (requêtes API) non applicable, redondance de sous-agents 0.

This audit did not run your code or prompts, so it has not measured what any change does on your project. Test each change before you rely on it.

## Findings

### Confiance haute

| # | Emplacement | Preuve | Motif | Pourquoi | Action |
|---|---|---|---|---|---|
| H1 | `.claude/agents/Qalvin.agent.md:159` ; `skills/conventions-qa/SKILL.md:47,51` ; `hooks/role-boundaries.conf:26-33` ; `skills/gate-protocol/SKILL.md:45` | « casser volontairement le comportement testé » vs « Modifier le code de production (hors fichiers de test) » interdit | G2 contradiction | Le hook bloque `Edit`/`Write` hors tests. QALvin doit alors s'arrêter, inventer la preuve, ou passer par `Bash` (non contrôlé) ; `git checkout --` et `git restore` sont bloqués pour rétablir. | **flag** |
| H2 | `skills/adr-writing/SKILL.md:50,56,115,136` | « délègue à DOCly » | G2 contradiction avec les outils | ARCos n'a pas `Agent` ; `Arcos.agent.md:36-37` dit que MAINa transmet. | rewrite |
| H3 | `agents/Docly.agent.md:83` | « demander user clarifier » vs l.35 « pas d'échange direct avec 👤 » | G2 contradiction | Un sous-agent ne peut pas interroger 👤. | rewrite |
| H4 | `agents/Docly.agent.md:68,99` ; `agents/README.md:131,148` | « exemples code exacts + testés » | G2 contradiction avec les outils | DOCly n'a pas `Bash`. | rewrite |
| H5 | `agents/README.md:94` | « Assurer code propre, testé » vs l.103 « Pas écrire tests » | G2 contradiction | Les deux ne peuvent pas être vrais. | rewrite |
| H6 | `skills/conventions-orchestrator/SKILL.md:51` | « sauf tâche triviale explicitement demandée » | G2 contradiction | Le hook limite MAINa à `docs/plans/` et `docs/adr/` ; `skills/maina/SKILL.md:16-17` interdit aussi. | **flag** (toucherait une interdiction) |
| H7 | `skills/parallel-guide/SKILL.md:33-34` vs `agents/Maina.agent.md:28` | « fusion à la charge de ⚫ MAINa » vs « jamais modifier le code » | G2 contradiction | Fusionner un worktree modifie le code. | **flag** |

### Confiance moyenne

| # | Emplacement | Preuve | Motif | Pourquoi | Action |
|---|---|---|---|---|---|
| M1 | `agents/Devon.agent.md:54-133` | « Noms explicites », « Code propre, lisible, maintenable ? » | G1 remplissage, checklist de vérification | Comportements déjà acquis par Sonnet 5.5. Les vérifications concrètes (build, lint, tests, périmètre) sont conservées. | rewrite |
| M2 | `agents/Qalvin.agent.md:48-140` | Tutoriel `describe()`, Arrange-Act-Assert, composants UI | G1 remplissage | Savoir général, orienté front JS dans un harnais générique. Les conventions de stack sont dans `conventions-qa`. | rewrite |
| M3 | `agents/Docly.agent.md:47-112` | « Auditer état actuel… », double checklist | G1 remplissage, chorégraphie | Même chose ; les règles propres au projet sont conservées. | rewrite |

### À signaler (aucune modification proposée)

- `.claude/CLAUDE.md:8` et `CLAUDE.template.md:8` (faible) : le mode caveman ne dit pas si les **fichiers persistés** (ADR, README, plans) sont exemptés. Plusieurs skills sont eux-mêmes en style télégraphique. Proposition : « Fichiers écrits : français normal. »
- `skills/plan-creation/templates/plan.template.md:36` et `plan-creation/SKILL.md:33` (faible) : exemple « ≥ 90 % » alors que le défaut est 80 % ; l'exemple peut être recopié.
- `skills/plan-phase-execution/SKILL.md:55` (faible) : conseil `/compact` préchargé dans des sous-agents, qui ne peuvent pas le lancer.
- `.claude/PLANS.md:117-118` (faible) : liens vers les AP 004 et 005, cassés une fois le fichier copié dans un autre projet.

### H6 et H7 — résolus

- H6 : exception « tâche triviale » supprimée de `conventions-orchestrator` ; MAINa délègue ou propose `/devon`, `/qalvin`, `/docly`.
- H7 : `parallel-guide` parallélise dans le même checkout sur fichiers disjoints, MAINa relance build et tests après le lot ; worktree seulement à la demande du 👤, qui fusionne.

### H1 — résolu (option A, appliquée)

QALvin prouve la détection en faussant un mock ou une fixture côté test, sans toucher au code de production (`Qalvin.agent.md` v4.6, `conventions-qa`). Preuve plus faible qu'une mutation du code : choix assumé.

## Diff proposé

**Appliqués : H1 à H5** (H2 étendu à `Docly.agent.md:40`) et **M1 à M3** (non testés sur tâches réelles). **H6 et H7** appliqués après arbitrage (voir ci-dessous). Plus rien en attente, hors points à signaler. Les numéros de ligne datent d'avant application.

Appliquer chaque fichier du bas vers le haut pour garder les numéros de ligne valides. M3 inclut H3 et H4 pour `Docly.agent.md` : prendre M3, ou seulement H3/H4.

### H2 — `.claude/skills/adr-writing/SKILL.md`

```diff
-**ARCos ne crée jamais le fichier ADR lui-même.** Produit contenu structuré, délègue à DOCly.
+**ARCos ne crée jamais le fichier ADR lui-même.** Il rend le contenu structuré à ⚫ MAINa, qui le transmet à 🟣 DOCly.

-Après décision humaine, ARCos produit bloc de délégation à DOCly structuré ainsi :
+Après décision humaine, ARCos inclut dans sa réponse à ⚫ MAINa le bloc suivant :

-Quand ARCos délègue rédaction ADR :
+Quand ⚫ MAINa transmet le contenu préparé par ARCos :

-## Exemple de prompt de délégation ARCos → DOCly
+## Exemple de prompt de délégation ⚫ MAINa → 🟣 DOCly
```

### H3 — `.claude/agents/Docly.agent.md:83`

```diff
-- **Changements ambigus**: Pas sûr ce qui changé/comment documenter → demander user clarifier fonctionnalité/comportement
+- **Changements ambigus**: Pas sûr ce qui changé/comment documenter → section `❓ Questions pour 👤`
```

### H4 — `Docly.agent.md:68,99` et `agents/README.md:131,148`

```diff
-- Tous exemples code exacts + testés (ou marqués pseudo-code)
+- Tous exemples code vérifiés contre le code source (ou marqués pseudo-code)

-- ✓ Tous exemples code testés ou marqués pseudo-code
+- ✓ Tous exemples code vérifiés contre le code ou marqués pseudo-code

-- ✅ Tous exemples code testés
+- ✅ Tous exemples code vérifiés contre le code
```

### H5 — `.claude/agents/README.md:94`

```diff
-- Assurer code propre, testé, maintenable
+- Assurer code propre, testable, maintenable
```

### M1 — `.claude/agents/Devon.agent.md`, remplacer L54–L133 par

```markdown
Attendu :

- Reprendre style, nommage, gestion d'erreurs et utilitaires du code existant ; détail non spécifié → aligner sur l'existant.
- Build, lint et tests existants verts (commandes : conventions projet). Code testable, sans écrire les tests.
- Bug préexistant : corriger seulement s'il bloque la tâche, sinon le signaler.
- Avant de rendre : relire le périmètre et les critères d'acceptation de la tâche.

Livrable : résumé, prérequis, hypothèses, preuves (commande + résultat).
```

### M2 — `.claude/agents/Qalvin.agent.md`, remplacer L48–L140 par

```markdown
Exigences de test :

- Tester le comportement observable, pas l'implémentation.
- Couvrir nominal, erreurs et limites (données vides / null, échecs d'appels externes, états transitoires).
- Mocker les dépendances externes avec des valeurs conformes aux contrats réels ; dépendance réelle sinon.
- Couverture ≥ 80 % (lignes, branches, fonctions) sur le code modifié, sauf seuil différent dans `conventions-qa` ; lister le code volontairement non testé.
- Tests indépendants, sans état partagé entre eux.
- Nommage et emplacement des fichiers de test : convention du projet.

Livrable : tests créés, résultats, couverture, tests en échec ou ignorés avec raison.
```

La section « Preuves obligatoires avant handoff » reste telle quelle (voir H1).

### M3 — `.claude/agents/Docly.agent.md`, remplacer L47–L112 par

```markdown
**Priorité** : README.md → `docs/ARCHITECTURE.md` (**obligatoire**) → `docs/adr/` → guides `docs/` → instructions agents (seulement si leur comportement change).

**Exigences** :
- Décrire le comportement réel, vérifié dans le code (Read/Grep) ; exemples non vérifiables marqués pseudo-code.
- README : aperçus courts ; détail dans `docs/`. Conflit : README fait foi pour l'API publique, `docs/` pour l'interne.
- Changement cassant : le marquer dans README + `docs/`, avec guide de migration.
- Fonction expérimentale ou sous flag : le dire.
- Supprimer la doc obsolète et les liens morts ; vérifier les liens ajoutés.
- Exemple de code cassé : le signaler, ne pas le documenter.

**Sortie** : fichiers mis à jour (et ce qui change), vérifications faites, points à revoir. Question ou blocage → `❓ Questions pour 👤`.
```

## Après application

1. Incrémenter `> **Version**` de DEVon, QALvin, DOCly, ajouter l'entrée `CHANGELOG.md`, reporter les versions dans `docs/ARCHITECTURE.md`.
2. Lancer `scripts/sync-claude-to-github.ps1` puis `scripts/check-harness.ps1`.
3. Tester M1–M3 sur quelques tâches réelles, un agent à la fois. Si le raisonnement paraît superficiel, monter `effort` plutôt que rajouter de la prose.
