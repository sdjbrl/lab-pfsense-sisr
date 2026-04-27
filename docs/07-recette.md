# 07 — Protocole de Tests de Recette

> Ce document est à remplir et signer lors de la recette finale du lab.
> En E5, un protocole de tests prouve que tu valides ton travail de façon méthodique.

---

## Informations de recette

| Champ              | Valeur                  |
|--------------------|-------------------------|
| Projet             | lab-pfsense-sisr        |
| Version            | 1.0                     |
| Date de recette    | _____________________   |
| Réalisé par        | _____________________   |
| Environnement      | VirtualBox — Lab SISR   |

---

## Protocole de tests

### Module 1 — Connectivité de base

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 1.1 | pfSense répond sur LAN | `ping 10.0.1.1` depuis client-lan | TTL=64, 0% perte | |
| 1.2 | pfSense répond sur DMZ | `ping 10.0.2.1` depuis srv-dmz | TTL=64, 0% perte | |
| 1.3 | WAN reçoit une IP DHCP | `Status → Interfaces → WAN` | IP 192.168.56.x affichée | |
| 1.4 | pfSense ping Internet | `Diagnostics → Ping 8.8.8.8` | Réponse reçue | |

### Module 2 — NAT sortant

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 2.1 | LAN accède à Internet | `curl ifconfig.me` depuis client-lan | IP WAN pfSense | |
| 2.2 | DMZ accède à Internet | `curl ifconfig.me` depuis srv-dmz | IP WAN pfSense | |
| 2.3 | IP source NATée | Tcpdump sur WAN pfSense | Source = IP WAN, pas 10.0.x.x | |

### Module 3 — Règles Firewall

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 3.1 | LAN → DMZ port 80 autorisé | `curl http://10.0.2.10` depuis client-lan | Page HTML Apache | |
| 3.2 | LAN → DMZ port 22 bloqué | `nc -zv 10.0.2.10 22` depuis client-lan | Connection timeout | |
| 3.3 | DMZ → LAN bloqué (critique) | `ping 10.0.1.10` depuis srv-dmz | Request timeout | |
| 3.4 | DMZ → LAN port 80 bloqué | `curl http://10.0.1.10` depuis srv-dmz | Connection timeout | |
| 3.5 | WAN → LAN bloqué | `nmap -p 80 10.0.1.10` depuis hôte | Filtered | |

### Module 4 — Port Forwarding

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 4.1 | Port 80 WAN → DMZ | `curl http://192.168.56.x` depuis hôte | Page HTML Apache DMZ | |
| 4.2 | Port 443 WAN → DMZ | `curl -k https://192.168.56.x` depuis hôte | Réponse HTTPS | |
| 4.3 | Port 8080 WAN bloqué | `curl http://192.168.56.x:8080` depuis hôte | Connection refused | |

### Module 5 — DNS et DHCP

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 5.1 | DHCP LAN fonctionnel | `ip addr` sur client-lan | IP 10.0.1.100-200/24 | |
| 5.2 | DNS local résout | `nslookup www.iris.local 10.0.1.1` | 10.0.2.10 | |
| 5.3 | DNS externe résout | `nslookup google.com 10.0.1.1` | IP Google | |
| 5.4 | DNSSEC validé | `dig @10.0.1.1 google.com +dnssec` | Flag "ad" présent | |

### Module 6 — VPN OpenVPN

| # | Test | Commande | Résultat attendu | ✅/❌ |
|---|------|----------|------------------|-------|
| 6.1 | Connexion VPN s'établit | Connexion avec profil .ovpn | Interface tun0 apparaît | |
| 6.2 | IP tunnel attribuée | `ip addr show tun0` | IP 172.16.0.x/24 | |
| 6.3 | Accès LAN via VPN | `ping 10.0.1.10` depuis client VPN | Réponse reçue | |
| 6.4 | Internet fonctionnel via VPN | `curl ifconfig.me` depuis client VPN | IP WAN pfSense (full tunnel) | |
| 6.5 | Mauvais password refusé | Connexion avec mauvais mot de passe | Auth failed | |

---

## Résultat global

| Module | Tests | Réussis | Échoués |
|--------|-------|---------|---------|
| 1 — Connectivité | 4 | | |
| 2 — NAT sortant | 3 | | |
| 3 — Firewall | 5 | | |
| 4 — Port Forwarding | 3 | | |
| 5 — DNS/DHCP | 4 | | |
| 6 — VPN | 5 | | |
| **TOTAL** | **24** | | |

---

## Signature de recette

| Rôle              | Nom | Signature | Date |
|-------------------|-----|-----------|------|
| Technicien        |     |           |      |
| Responsable recette |   |           |      |

---

> 📌 Ce protocole complété + signé constitue un **livrable documentaire** de qualité professionnelle pour l'E5 SISR.
