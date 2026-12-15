# 🤖 Harnais multi-agents — GitHub Copilot CLI

Dépôt de **templates réutilisables** pour orchestrer le développement avec GitHub Copilot CLI : 5 agents
spécialisés, un workflow strict à gates humains, des Plans d'Action persistés et un garde-fou contre les
commandes destructives.

> 🚀 Installation pas à pas : [`QUICK_START_COPILOT.md`](QUICK_START_COPILOT.md) ·
> Agents : [`.github/agents/README.md`](.github/agents/README.md) ·
> Plans d'Action : [`.github/PLANS.md`](.github/PLANS.md)

Cible vérifiée : GitHub Copilot CLI (`1.0.128-0`). VS Code et cloud agent sont hors périmètre.

---

## 📚 Contenu

| Élément | Emplacement | Rôle |
|---|---|---|
| 5 agents | `.github/agents/*.agent.md` | ⚫ MAINa, 🟠 ARCos, 🔵 DEVon, 🟢 QALvin, 🟣 DOCly |
| Skills | `.github/skills/<nom>/SKILL.md` | Procédures partagées + commandes `/maina-help`, `/arcos`, `/devon`, `/qalvin`, `/docly`, `/init-harness`, `/update-harness` |
| Garde-fou | `.github/hooks/` | Hook `preToolUse` qui refuse les commandes shell destructives |
| Conventions par rôle | `.github/instructions/roles/<rôle>.template.md` | Remplies par `/init-harness` dans le projet cible (`<rôle>.md`) |
| Instructions globales | `.github/copilot-instructions.template.md` | Devient `.github/copilot-instructions.md` via `/init-harness` |
| Guides et modèles | `.github/PLANS.md`, `docs/ARCHITECTURE.template.md`, `docs/adr/ADR-TEMPLATE.md`, `docs/diagrams/` | Plans d'Action, architecture, ADR, diagrammes |

### 🤖 Agents

- **⚫ MAINa** — Orchestration maître du workflow (agent principal de session)
- **🟠 ARCos** — Analyse les options et conçoit l'architecture (lecture seule, consulté par MAINa)
- **🔵 DEVon** — Implémente le code
- **🟢 QALvin** — Écrit et exécute les tests
- **🟣 DOCly** — Maintient la documentation

---

## ⚡ Démarrage rapide

1. **Copier** le harnais dans votre projet : commandes à l'étape 1 de [`QUICK_START_COPILOT.md`](QUICK_START_COPILOT.md).
2. **Initialiser** : `/init-harness` — analyse le code, génère `.github/copilot-instructions.md`, les conventions
   par rôle et `docs/ARCHITECTURE.md`.
3. **Lancer MAINa** : `copilot --agent MAINa` (ou `/agent MAINa` dans une session ouverte), puis décrire le besoin.
   Aide : `/maina-help`.

Mise à jour après évolution du projet : `/update-harness`.

---

## 🎯 Workflow strict

```
1️⃣ Vous décrivez le besoin
   ↓
2️⃣ ⚫ MAINa consulte 🟠 ARCos → ≥2 options + recommandation
   ↓
3️⃣ ✅ Choix de la solution (Gate #0)
   ↓
4️⃣ ⚫ MAINa crée le Plan d'Action → ✅ validation (Gate #1)
   ↓
5️⃣ 🔵 DEVon implémente → ✅ validation (Gate #2)
   ↓
6️⃣ 🟢 QALvin écrit les tests → ✅ validation (Gate #3)
   ↓
7️⃣ 🟣 DOCly met à jour la doc → ✅ validation (Gate #4)
   ↓
8️⃣ ✅ Clôture de l'initiative
```

- Chaque gate : livrable + preuves, décision `GO` / `AJUSTER` / `STOP`, consignée dans le journal des gates du
  plan (skill `gate-protocol`).
- MAINa tourne uniquement comme **agent principal** : ses gates exigent un échange direct avec vous.
- Parallélisation **au sein** d'une phase uniquement (tâches indépendantes), jamais à travers un gate
  (skill `parallel-guide`).

---

## 🧭 Exemple de demande à MAINa

```
👤 "Besoin : [objectif].
Contexte : [code, métier, contrainte technique].
Contraintes : [délais, compatibilité, sécurité, tests].
Livrables attendus : [code, tests, documentation, ADR]."
```

Puis `Je valide l'option 2. Crée le Plan d'Action.` (Gate #0), `Plan validé.` (Gate #1), et validation du code,
des tests et de la documentation (Gates #2 → #4).

---

## ❓ FAQ

**Où stocker les Plans d'Action ?** `docs/plans/<NO>_<slug>.plan.md`, rapports dans `docs/plans/<NO>_reports/`,
index `docs/plans/README.md`.

**Les agents sont-ils customisables ?** Ils sont génériques ; la personnalisation passe par
`.github/copilot-instructions.md` (contexte global) et `.github/instructions/roles/<rôle>.md` (conventions par agent).

**Pourquoi pas de fichiers `.github/prompts/*.prompt.md` ?** Copilot CLI ne lit pas les prompt files VS Code :
l'initialisation passe par les skills `/init-harness` et `/update-harness`.

**Licence ?** Libre d'utilisation — dépôt de templates transverse.
