# 02 — Configuration des Interfaces WAN / LAN / DMZ

## 🎯 Objectif

Configurer les 3 interfaces réseau de pfSense :
- **WAN** : connexion vers Internet (simulée)
- **LAN** : réseau des postes utilisateurs (zone de confiance)
- **DMZ** : réseau des serveurs exposés (zone semi-sécurisée)

---

## 📍 Plan d'adressage

| Interface | Nom pfSense | Réseau         | IP pfSense   | Rôle                  |
|-----------|-------------|----------------|--------------|-----------------------|
| em0       | WAN         | 192.168.56.0/24| DHCP         | Accès Internet simulé |
| em1       | LAN         | 10.0.1.0/24    | 10.0.1.1/24  | Postes utilisateurs   |
| em2       | DMZ         | 10.0.2.0/24    | 10.0.2.1/24  | Serveurs exposés      |

---

## ⚙️ 1. Configurer l'interface LAN

`Interfaces → LAN`

| Paramètre              | Valeur              |
|------------------------|---------------------|
| Enable                 | ✅ coché             |
| IPv4 Configuration Type| Static IPv4         |
| IPv4 Address           | 10.0.1.1 / 24       |
| IPv6 Configuration Type| None                |

→ **Save** → **Apply Changes**

---

## ⚙️ 2. Configurer l'interface DMZ (OPT1)

`Interfaces → OPT1`

| Paramètre              | Valeur              |
|------------------------|---------------------|
| Enable                 | ✅ coché             |
| Description            | DMZ                 |
| IPv4 Configuration Type| Static IPv4         |
| IPv4 Address           | 10.0.2.1 / 24       |
| IPv6 Configuration Type| None                |

→ **Save** → **Apply Changes**

> 💡 Après avoir renommé OPT1 en "DMZ", l'interface apparaît comme **DMZ** dans tous les menus pfSense.

---

## ⚙️ 3. Vérifier l'interface WAN

`Interfaces → WAN`

| Paramètre              | Valeur              |
|------------------------|---------------------|
| Enable                 | ✅ coché             |
| IPv4 Configuration Type| DHCP                |
| Block private networks | ✅ coché (bonne pratique) |
| Block bogon networks   | ✅ coché             |

> ℹ️ "Block private networks" empêche que des IPs privées arrivent sur le WAN — en lab VirtualBox ça peut poser problème si VirtualBox attribue une IP privée sur l'interface host-only. Dans ce cas, **décocher** cette option pour le lab.

---

## 🔍 Vérification dans pfSense

`Status → Interfaces`

Tu dois voir :
```
WAN   : UP — 192.168.56.x/24 (DHCP)
LAN   : UP — 10.0.1.1/24
DMZ   : UP — 10.0.2.1/24
```

`Diagnostics → Ping`
- Depuis pfSense → pinger `8.8.8.8` → doit répondre (WAN OK)
- Depuis pfSense → pinger `10.0.1.10` → doit répondre si `client-lan` est démarré
- Depuis pfSense → pinger `10.0.2.10` → doit répondre si `srv-dmz` est démarré

---

## ❓ Pourquoi une DMZ ?

### Sans DMZ (mauvaise architecture)

```
Internet → Firewall → LAN [PC + Serveur Web]
```
Si le serveur Web est compromis, l'attaquant est **directement sur le LAN** avec les postes utilisateurs. Il peut pivoter vers les données sensibles.

### Avec DMZ (architecture correcte)

```
Internet → Firewall → DMZ [Serveur Web]
                    → LAN [PC utilisateurs]
```

Le serveur Web est isolé. Même compromis, l'attaquant ne peut **pas atteindre le LAN** (les règles firewall bloquent DMZ → LAN). C'est l'isolation par zone de sécurité.

### Matrice de confiance

| Depuis \ Vers | WAN      | LAN      | DMZ      |
|---------------|----------|----------|----------|
| **WAN**       | —        | ❌ Bloqué | ✅ Port 80/443 uniquement |
| **LAN**       | ✅ Autorisé | —     | ✅ Autorisé (consultation) |
| **DMZ**       | ❌ Bloqué | ❌ **BLOQUÉ** | — |

> 🔑 La règle critique : **DMZ ne peut JAMAIS initier une connexion vers le LAN**.

---

## ➡️ Suite : `03-regles-firewall.md`
