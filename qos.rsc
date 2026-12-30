# QoS MikroTik RouterOS : partage équitable, limite par utilisateur, priorité visio
# Adresses fictives. Adapter le réseau LAN et les débits à votre lien Internet.
# Écrit pour RouterOS v7. À valider sur un routeur de test avant la production.

# --- 1. Listes d'adresses ---
/ip firewall address-list
add list=LAN address=10.0.0.0/24 comment="Réseau local"
add list=PC-PRIORITAIRE address=10.0.0.50 comment="PC prioritaire (ex. direction)"

# --- 2. Marquage du trafic (mangle) ---
/ip firewall mangle
# Visioconférence : Teams, Zoom et Google Meet (ports UDP des médias)
add chain=prerouting protocol=udp dst-port=3478-3481 src-address-list=LAN \
    action=mark-connection new-connection-mark=conn-visio passthrough=yes comment="Teams"
add chain=prerouting protocol=udp dst-port=8801-8810 src-address-list=LAN \
    action=mark-connection new-connection-mark=conn-visio passthrough=yes comment="Zoom"
add chain=prerouting protocol=udp dst-port=19302-19309 src-address-list=LAN \
    action=mark-connection new-connection-mark=conn-visio passthrough=yes comment="Google Meet"
add chain=prerouting connection-mark=conn-visio action=mark-packet \
    new-packet-mark=pkt-visio passthrough=no

# PC prioritaire (dans les deux sens)
add chain=prerouting src-address-list=PC-PRIORITAIRE action=mark-packet \
    new-packet-mark=pkt-prio passthrough=no comment="PC prioritaire - envoi"
add chain=prerouting dst-address-list=PC-PRIORITAIRE action=mark-packet \
    new-packet-mark=pkt-prio passthrough=no comment="PC prioritaire - réception"

# Tout le reste, séparé par sens pour appliquer la bonne limite PCQ
add chain=prerouting dst-address-list=LAN action=mark-packet new-packet-mark=pkt-normal-down \
    passthrough=no comment="Trafic normal - réception"
add chain=prerouting src-address-list=LAN action=mark-packet new-packet-mark=pkt-normal-up \
    passthrough=no comment="Trafic normal - envoi"

# --- 3. Types de file PCQ : partage équitable et limite par utilisateur ---
/queue type
add name=pcq-download kind=pcq pcq-classifier=dst-address pcq-rate=10M
add name=pcq-upload   kind=pcq pcq-classifier=src-address pcq-rate=5M

# --- 4. Arbre de files (exemple pour un lien 100M / 50M) ---
/queue tree
add name=TOTAL parent=global max-limit=150M comment="Lien Internet (download + upload)"
add name=VISIO  parent=TOTAL packet-mark=pkt-visio  priority=1 limit-at=20M max-limit=40M
add name=PRIO   parent=TOTAL packet-mark=pkt-prio   priority=2 limit-at=10M max-limit=50M
add name=NORMAL-DOWN parent=TOTAL packet-mark=pkt-normal-down priority=8 max-limit=100M queue=pcq-download
add name=NORMAL-UP   parent=TOTAL packet-mark=pkt-normal-up   priority=8 max-limit=50M  queue=pcq-upload
