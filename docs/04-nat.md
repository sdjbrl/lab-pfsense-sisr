# 04 — NAT : Sortant (PAT) et Port Forwarding

## 🎯 Les deux types de NAT dans pfSense

| Type          | Direction       | Usage                                              |
|---------------|-----------------|-----------------------------------------------------|
| **Outbound NAT** (PAT) | LAN/DMZ → WAN | Permet aux VMs internes d'accéder à Internet en masquant leur IP privée |
| **Port Forwarding** | WAN → DMZ | Permet à Internet d'accéder à un service spécifique dans la DMZ |

---

## 🌐 1. NAT Sortant (PAT — Port Address Translation)

`Firewall → NAT → Outbound`

### Configuration recommandée : Mode automatique

Par défaut, pfSense est en mode **"Automatic outbound NAT"**. Cela signifie que toutes les connexions depuis LAN et DMZ vers WAN sont automatiquement NATées avec l'IP du WAN pfSense.

**Vérification** :

```
Mode sélectionné : Automatic outbound NAT rule generation
```

Tu verras les règles automatiques :
```
Interface : WAN | Source : 10.0.1.0/24 → Translation : WAN address
Interface : WAN | Source : 10.0.2.0/24 → Translation : WAN address
```

> ✅ Si ces deux règles sont présentes, le NAT sortant est fonctionnel.

### Test NAT sortant

```bash
# Depuis client-lan (10.0.1.10)
curl ifconfig.me
# Doit retourner l'IP WAN de pfSense (192.168.56.x), PAS 10.0.1.10
# C'est la preuve que le NAT fonctionne
```

---

## 🔁 2. Port Forwarding (NAT Entrant vers DMZ)

> **Objectif** : Quand quelqu'un arrive sur l'IP WAN de pfSense sur le port 80, pfSense redirige vers le serveur Apache en DMZ (10.0.2.10:80).

`Firewall → NAT → Port Forward`

### Créer une règle de port forwarding

Cliquer sur **"Add"** et remplir :

| Paramètre              | Valeur                    |
|------------------------|---------------------------|
| Interface              | WAN                       |
| Protocol               | TCP                       |
| Destination            | WAN address               |
| Destination Port Range | HTTP (80)                 |
| Redirect Target IP     | 10.0.2.10                 |
| Redirect Target Port   | HTTP (80)                 |
| Description            | WAN:80 → Serveur Web DMZ  |
| Filter rule association| Add associated filter rule|

→ **Save** → **Apply Changes**

> 💡 L'option **"Add associated filter rule"** crée automatiquement la règle de firewall WAN correspondante. Tu n'as pas besoin de la créer manuellement.

### Répéter pour HTTPS (port 443)

Même chose avec :
- Destination Port Range : HTTPS (443)
- Redirect Target Port : HTTPS (443)
- Description : WAN:443 → Serveur Web DMZ

---

## 🔍 Vérification du Port Forwarding

### Test depuis la machine hôte (simule Internet)

```bash
# Sur ta machine hôte Windows/Linux, récupère l'IP WAN de pfSense
# (visible dans Status → Interfaces → WAN)
# Exemple : 192.168.56.101

curl http://192.168.56.101
# Attendu : page HTML du serveur Apache DMZ
# "Serveur Web DMZ opérationnel"
```

### Vérifier le flux dans les logs

`Status → System Logs → Firewall`

Tu dois voir :
```
Pass | WAN | src: 192.168.56.1:xxxx → dst: 192.168.56.101:80
     | NAT: → 10.0.2.10:80
```

---

## 🧠 Comprendre le flux complet

```
[Machine Hôte]                [pfSense]              [srv-dmz]
192.168.56.1                192.168.56.101           10.0.2.10

GET http://192.168.56.101 →  Port Forwarding       → GET http://10.0.2.10
                              WAN:80 → DMZ:80
                              (NAT DNAT)

                              Réponse ← Apache      ← HTTP 200 OK
HTTP 200 OK ←                 (NAT inversé)
```

Le client ne voit que l'IP WAN de pfSense. L'IP privée du serveur DMZ est masquée.

---

## ⚠️ Erreur classique : Port Forwarding vers le LAN

```
❌ JAMAIS faire : WAN:80 → 10.0.1.x (réseau LAN)
```

Exposer un service du LAN directement sur Internet détruit le principe de DMZ. Tous les services publics doivent être en **DMZ**, jamais en LAN.

---

## 📊 Tableau NAT récapitulatif

| Type      | Interface | Source IP  | Dest IP        | Port | Redirigé vers    |
|-----------|-----------|------------|----------------|------|------------------|
| Outbound  | WAN       | 10.0.1.0/24| Internet       | *    | IP WAN pfSense   |
| Outbound  | WAN       | 10.0.2.0/24| Internet       | *    | IP WAN pfSense   |
| Port Fwd  | WAN       | *          | IP WAN pfSense | 80   | 10.0.2.10:80     |
| Port Fwd  | WAN       | *          | IP WAN pfSense | 443  | 10.0.2.10:443    |

---

## ➡️ Suite : `05-vpn-openvpn.md`
