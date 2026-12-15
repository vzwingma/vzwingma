---
name: maina
description: "Explique comment lancer ⚫ MAINa (orchestrateur) comme agent principal de session, sans l'invoquer. Déclenché par `/maina` ou `/maina : [prompt]`."
---

# Skill : Activation MAINa

L'agent MAINa tourne **uniquement comme agent principal** de session (`disable-model-invocation: true` dans
`Maina.agent.md`) : ses gates humains #0 → #4 exigent un échange direct avec 👤. Ne pas l'invoquer comme
sous-agent, ne pas faire son travail (ni cadrage, ni plan, ni délégation).

1. Extraire `[prompt]` : texte après `:` (ou après le nom du skill). Vide → demander quel besoin traiter.
2. Répondre à l'utilisateur avec les deux façons de lancer MAINa, en y insérant `[prompt]` tel quel :
   - **Session en cours** : `/agent MAINa`, puis envoyer le besoin.
   - **Nouvelle session** : `copilot --agent MAINa -i "[prompt]"`.
3. S'arrêter là.

Référence rôle complet : [`.claude/agents/Maina.agent.md`](../../agents/Maina.agent.md)
