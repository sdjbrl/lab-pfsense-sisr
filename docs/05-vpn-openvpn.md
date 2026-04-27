# 05 — VPN OpenVPN "Road Warrior"

## 🎯 Objectif

Permettre à un utilisateur distant (ex: télétravail) de se connecter de façon **chiffrée** au réseau LAN de l'entreprise via Internet.

```
[Télétravailleur]  ←—— Tunnel chiffré OpenVPN ——→  [pfSense]  →  [LAN 10.0.1.0/24]
  IP publique                 TLS 1.3                WAN:1194        Accès réseau interne
```

---

## 🔑 Concepts clés

| Terme          | Définition                                                        |
|----------------|-------------------------------------------------------------------|
| PKI            | Infrastructure à clé publique — CA, certificats serveur et clients |
| CA             | Autorité de certification — signe les certificats OpenVPN         |
| TUN            | Mode tunnel (couche 3, IP) — recommandé pour Road Warrior         |
| TLS Auth       | Couche d'authentification supplémentaire avant le handshake TLS   |

---

## 📋 Étape 1 — Créer l'Autorité de Certification (CA)

`System → Cert. Manager → CAs → Add`

| Paramètre              | Valeur                        |
|------------------------|-------------------------------|
| Descriptive name       | VPN-CA-IRIS                   |
| Method                 | Create an internal Certificate Authority |
| Key type               | RSA 4096                      |
| Digest Algorithm       | SHA512                        |
| Lifetime               | 3650 (10 ans)                 |
| Common Name            | vpn-ca.iris.local             |
| Country Code           | FR                            |
| Organization           | IRIS Mediaschool              |

→ **Save**

---

## 📋 Étape 2 — Créer le Certificat Serveur

`System → Cert. Manager → Certificates → Add/Sign`

| Paramètre              | Valeur                        |
|------------------------|-------------------------------|
| Method                 | Create an internal Certificate |
| Descriptive name       | VPN-SRV-IRIS                  |
| Certificate authority  | VPN-CA-IRIS                   |
| Key type               | RSA 4096                      |
| Digest Algorithm       | SHA512                        |
| Lifetime               | 398 (13 mois — limite browsers)|
| Common Name            | vpn-srv.iris.local            |
| Certificate Type       | Server Certificate             |

→ **Save**

---

## 📋 Étape 3 — Créer un utilisateur VPN

`System → User Manager → Add`

| Paramètre       | Valeur             |
|-----------------|--------------------|
| Username        | vpn-user1          |
| Password        | (mot de passe fort)|
| Full name       | Utilisateur VPN 1  |

Dans la section **User Certificates** :
→ Click **Add**
→ Method : Create an internal certificate
→ CA : VPN-CA-IRIS
→ Common Name : vpn-user1
→ **Save**

---

## 📋 Étape 4 — Configurer le serveur OpenVPN

`VPN → OpenVPN → Servers → Add`

### Section General Information

| Paramètre          | Valeur          |
|--------------------|-----------------|
| Server mode        | Remote Access (SSL/TLS + User Auth) |
| Protocol           | UDP on IPv4     |
| Device mode        | tun             |
| Interface          | WAN             |
| Local port         | 1194            |
| Description        | VPN-ROAD-WARRIOR|

### Section Cryptographic Settings

| Paramètre          | Valeur           |
|--------------------|------------------|
| TLS Configuration  | ✅ Use a TLS Key  |
| TLS Key Usage Mode | TLS Authentication |
| Peer Certificate Auth | VPN-CA-IRIS   |
| Server certificate | VPN-SRV-IRIS     |
| DH Parameter Size  | 4096 bit         |
| ECDH Curve         | prime256v1       |
| Data Encryption    | AES-256-GCM      |
| Auth digest algorithm | SHA512        |

> ⚠️ Ne jamais utiliser DES, 3DES ou RC4 — algorithmes obsolètes et compromis.

### Section Tunnel Settings

| Paramètre              | Valeur                  |
|------------------------|-------------------------|
| IPv4 Tunnel Network    | 172.16.0.0/24           |
| IPv4 Local network(s)  | 10.0.1.0/24             |
| Concurrent connections | 10                      |
| Redirect IPv4 Gateway  | ❌ décoché (split tunnel)|

> 💡 **Split tunnel** : seul le trafic vers 10.0.1.0/24 passe par le VPN. Le reste va directement sur Internet. Plus performant, mais moins sécurisé. En entreprise, on préfère souvent tout faire passer par le VPN (cocher Redirect).

### Section Client Settings

```
DNS Default Domain : iris.local
DNS Server 1       : 10.0.1.1
```

→ **Save**

---

## 📋 Étape 5 — Règle Firewall WAN pour OpenVPN

`Firewall → Rules → WAN → Add`

```
Action      : Pass
Protocol    : UDP
Source      : any
Destination : WAN address
Dest Port   : 1194
Description : OpenVPN - Accès entrant
```

---

## 📋 Étape 6 — Règle Firewall sur l'interface OpenVPN

`Firewall → Rules → OpenVPN → Add`

```
Action      : Pass
Protocol    : *
Source      : OpenVPN net (172.16.0.0/24)
Destination : LAN net (10.0.1.0/24)
Description : VPN - Accès au LAN
```

---

## 📋 Étape 7 — Exporter la configuration client

Installer le package **openvpn-client-export** :

`System → Package Manager → Available Packages`
→ Chercher `openvpn-client-export` → Install

`VPN → OpenVPN → Client Export`

→ Sélectionner le serveur VPN-ROAD-WARRIOR
→ Choisir l'utilisateur `vpn-user1`
→ Télécharger le profil **"Most Clients" (.ovpn)**

---

## 🖥️ Test de connexion

### Sur ta machine hôte (simule le télétravailleur)

```bash
# Linux/macOS
sudo openvpn --config vpn-user1.ovpn

# Windows : OpenVPN GUI → Import → vpn-user1.ovpn → Connect
```

### Vérification

```bash
# Une fois connecté, vérifier que tu as une IP dans 172.16.0.x
ip addr show tun0
# → inet 172.16.0.x/24

# Tester l'accès au LAN
ping 10.0.1.10     # Client LAN
ping 10.0.1.1      # pfSense LAN
# → Doivent répondre

# L'accès Internet doit toujours fonctionner (split tunnel)
curl ifconfig.me   # Retourne ton IP publique réelle (pas l'IP WAN pfSense)
```

---

## 🔒 Sécurité du VPN — Points importants pour l'E5

| Bonne pratique           | Statut dans ce lab | Pourquoi c'est important            |
|--------------------------|--------------------|--------------------------------------|
| TLS Auth activé          | ✅                 | Bloque les scans de port sur 1194    |
| AES-256-GCM              | ✅                 | Chiffrement fort (pas AES-128)       |
| SHA512                   | ✅                 | Intégrité des données                |
| Certificat par utilisateur | ✅               | Révocation possible unitairement     |
| User Auth (login/pass)   | ✅                 | Double facteur : cert + password     |
| DH 4096 bits             | ✅                 | Protection contre Logjam Attack      |
| Split tunnel désactivable| ✅                 | Selon politique sécurité entreprise  |

---

## ➡️ Suite : `06-dhcp-dns.md`
