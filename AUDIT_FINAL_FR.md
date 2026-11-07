# Debt Jokers 0.1.3 — Verdict final d'audit

7 novembre 2026 à 14:20 (Europe/Brussels), horodatage exact `2026-11-07T14:20:55.763760+01:00`.

**Statut : candidate à tester en jeu.** Elle n'est pas certifiée compatible BMP, et elle ne le sera jamais sur la seule base de cet audit.

## Réserves à garder en tête

- `buying_self` étant différé, il peut voir le portefeuille déjà débité. Ce timing n'est pas le même que dans le flux natif, qui n'est pas sérialisé.
- Les extensions qui remplacent ou enveloppent le handler après l'injection finale ne sont pas compatibles avec ce fonctionnement. Les autres limites liées aux wrappers sont celles du README.
- Les tests in game sont assez concluant en solo, aucun test n'a encore été fait en réseau, en lobby ou en reconnexion. BMP, la synchro réseau et le replay réel ne sont pas certifiés bien qu'une grande attention y ont été accordé dans cette version.
- Overdue Rent coûte 8$ pour l'instant. C'est provisoire et configurable, je n'ai pas encore validé ce prix.
- Les autres defaults non validés et les limites documentées ne changent pas.

Le rapport indépendant décrit la phase de préparation d'avant. Aucune snapshot et aucun code Lua/Lovely n'a bougé. C'est un drop-in pour le mod existant, pas un mod autonome.
