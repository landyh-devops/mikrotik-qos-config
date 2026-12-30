# Vérifications

```
/ip firewall mangle print stats      # compteurs : chaque règle doit voir passer des paquets
/queue tree print stats              # débit et paquets par file
/queue tree print stats interval=1   # rafraîchi chaque seconde (Ctrl+C pour arrêter)
/ip firewall connection print where connection-mark=conn-visio
/tool torch interface=bridge         # trafic en temps réel par IP et par port
```

Test : lancer un appel Teams ou Zoom pendant un téléchargement lourd. La file VISIO doit montrer du trafic et l'appel doit rester fluide.
