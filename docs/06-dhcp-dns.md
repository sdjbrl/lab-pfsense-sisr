# 06 — DHCP et DNS Resolver

## DHCP Server

### LAN — `Services → DHCP Server → LAN`

| Paramètre        | Valeur              |
|------------------|---------------------|
| Enable           | ✅                   |
| Range From       | 10.0.1.100          |
| Range To         | 10.0.1.200          |
| DNS servers      | 10.0.1.1            |
| Gateway          | 10.0.1.1            |
| Domain name      | iris.local          |
| Lease time       | 86400 (24h)         |

### DMZ — `Services → DHCP Server → DMZ`

| Paramètre        | Valeur              |
|------------------|---------------------|
| Enable           | ✅                   |
| Range From       | 10.0.2.100          |
| Range To         | 10.0.2.150          |
| DNS servers      | 10.0.2.1            |
| Gateway          | 10.0.2.1            |
| Domain name      | dmz.iris.local      |

### Baux DHCP statiques (réservations MAC)

`Services → DHCP Server → LAN → Static Mappings`

Pour le serveur DMZ, forcer une IP fixe via réservation :

| MAC Address           | IP         | Hostname   |
|-----------------------|------------|------------|
| (MAC de srv-dmz)      | 10.0.2.10  | srv-dmz    |

> Récupérer la MAC : `ip link show eth1` sur la VM srv-dmz.

---

## DNS Resolver (Unbound)

`Services → DNS Resolver`

| Paramètre                    | Valeur                 |
|------------------------------|------------------------|
| Enable                       | ✅                      |
| Network Interfaces           | LAN, DMZ               |
| Outgoing Network Interfaces  | WAN                    |
| DNSSEC                       | ✅ Enable               |
| DNS Query Forwarding         | ❌ (résolution récursive directe) |
| Register DHCP leases         | ✅                      |
| Register DHCP static mappings| ✅                      |

### Entrées DNS locales (Host Overrides)

`Services → DNS Resolver → Host Overrides → Add`

| Hostname | Domain       | IP         | Description       |
|----------|--------------|------------|-------------------|
| www      | iris.local   | 10.0.2.10  | Serveur Web DMZ   |
| pfsense  | iris.local   | 10.0.1.1   | Firewall pfSense  |
| client   | iris.local   | 10.0.1.10  | Poste client LAN  |

### Vérification DNS

```bash
# Depuis client-lan
nslookup www.iris.local 10.0.1.1
# → Address: 10.0.2.10

dig @10.0.1.1 pfsense.iris.local
# → 10.0.1.1

# Test DNSSEC
dig @10.0.1.1 google.com +dnssec
# → Doit afficher le flag "ad" (authenticated data)
```

---

## ➡️ Suite : `07-recette.md`
