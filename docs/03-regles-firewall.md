# 03 — Règles de Firewall par Interface

## 🎯 Principe fondamental : Deny All by Default

> pfSense applique les règles **dans l'ordre, de haut en bas**.
> La **première règle qui correspond** est appliquée.
> Si **aucune règle ne correspond** → le trafic est **bloqué** (implicit deny).

### ⚠️ Erreur classique à NE PAS faire

```
Source: any | Destination: any | Action: Pass  ← RÈGLE "ANY/ANY" = FAILLE CRITIQUE
```

Cette règle laisse passer TOUT le trafic. C'est la première chose qu'un jury E5 cherche à détecter.

---

## 🔒 Règles WAN

`Firewall → Rules → WAN`

**Politique : Tout bloquer sauf ce qui est explicitement autorisé.**

Par défaut, pfSense n'a aucune règle permissive sur le WAN → tout est bloqué.

Pour le lab, on autorisera l'accès entrant au serveur Web de la DMZ via NAT (voir `04-nat.md`). Les règles WAN correspondantes seront créées automatiquement.

| # | Action | Proto | Source | Dest       | Port    | Description                  |
|---|--------|-------|--------|------------|---------|------------------------------|
| 1 | Block  | *     | *      | *          | *       | Block all (implicit, par défaut) |

> ℹ️ La règle "Block all" n'apparaît pas dans l'interface — c'est le comportement implicite.

---

## 🟢 Règles LAN

`Firewall → Rules → LAN`

**Politique : Les utilisateurs LAN peuvent accéder à Internet et à la DMZ, mais pas initier de connexion vers le WAN vers des ports dangereux.**

### Créer les règles suivantes (dans cet ordre)

**Règle 1 — Autoriser DNS sortant (LAN → WAN)**
```
Action      : Pass
Interface   : LAN
Protocol    : TCP/UDP
Source      : LAN net
Destination : any
Dest Port   : 53 (DNS)
Description : LAN - Autoriser DNS
```

**Règle 2 — Autoriser HTTP/HTTPS sortant (LAN → WAN)**
```
Action      : Pass
Interface   : LAN
Protocol    : TCP
Source      : LAN net
Destination : any
Dest Port   : 80, 443
Description : LAN - Navigation web
```

**Règle 3 — Autoriser LAN → DMZ (consultation du serveur web)**
```
Action      : Pass
Interface   : LAN
Protocol    : TCP
Source      : LAN net
Destination : 10.0.2.10
Dest Port   : 80, 443
Description : LAN - Accès serveur DMZ
```

**Règle 4 — Bloquer LAN → DMZ autres ports**
```
Action      : Block
Interface   : LAN
Protocol    : *
Source      : LAN net
Destination : DMZ net
Dest Port   : *
Description : LAN - Bloquer accès admin DMZ
```

**Règle 5 — Autoriser ICMP (ping) pour diagnostic**
```
Action      : Pass
Interface   : LAN
Protocol    : ICMP
Source      : LAN net
Destination : any
Description : LAN - ICMP diagnostic
```

> 🔑 L'ordre est crucial : Règle 3 avant Règle 4. pfSense s'arrête à la première règle qui correspond.

---

## 🟡 Règles DMZ

`Firewall → Rules → DMZ`

**Politique : La DMZ peut uniquement répondre aux connexions établies. Elle ne peut JAMAIS initier vers le LAN.**

**Règle 1 — BLOQUER DMZ → LAN (règle critique)**
```
Action      : Block
Interface   : DMZ
Protocol    : *
Source      : DMZ net
Destination : LAN net
Dest Port   : *
Description : DMZ - Interdit vers LAN (CRITIQUE)
Log         : ✅ Activer le log
```

**Règle 2 — Autoriser DMZ → DNS (pour résoudre les noms)**
```
Action      : Pass
Interface   : DMZ
Protocol    : UDP
Source      : DMZ net
Destination : 10.0.2.1 (pfSense DMZ)
Dest Port   : 53
Description : DMZ - DNS vers pfSense
```

**Règle 3 — Autoriser DMZ → Internet (mises à jour serveur)**
```
Action      : Pass
Interface   : DMZ
Protocol    : TCP
Source      : DMZ net
Destination : !RFC1918 (toute IP non privée)
Dest Port   : 80, 443
Description : DMZ - MAJ packages
```

**Règle 4 — Bloquer tout le reste en DMZ**
```
Action      : Block
Interface   : DMZ
Protocol    : *
Source      : *
Destination : *
Description : DMZ - Deny all (explicit)
Log         : ✅ Activer le log
```

---

## 🔍 Vérification des règles

### Test 1 — LAN peut naviguer sur Internet
```bash
# Depuis client-lan (10.0.1.10)
curl -I https://www.google.com
# Attendu : HTTP/2 200
```

### Test 2 — LAN peut accéder au serveur DMZ
```bash
# Depuis client-lan
curl http://10.0.2.10
# Attendu : page HTML du serveur Apache DMZ
```

### Test 3 — DMZ ne peut PAS contacter le LAN (règle critique)
```bash
# Depuis srv-dmz (10.0.2.10)
ping 10.0.1.10
# Attendu : Request timeout (bloqué par pfSense)

curl http://10.0.1.10
# Attendu : Connection refused ou timeout
```

### Test 4 — Vérifier les logs de blocage
`Status → System Logs → Firewall`

Tu dois voir les tentatives bloquées de DMZ vers LAN avec la mention **"DMZ - Interdit vers LAN (CRITIQUE)"**.

---

## 📊 Matrice de flux résumée

| Source | Destination | Port     | Action   | Justification              |
|--------|-------------|----------|----------|----------------------------|
| LAN    | Internet    | 80, 443  | ✅ PASS  | Navigation utilisateurs    |
| LAN    | Internet    | 53       | ✅ PASS  | Résolution DNS             |
| LAN    | DMZ         | 80, 443  | ✅ PASS  | Consultation serveur web   |
| LAN    | DMZ         | *        | ❌ BLOCK | Pas d'accès admin depuis LAN|
| DMZ    | LAN         | *        | ❌ BLOCK | **ISOLATION DMZ critique** |
| DMZ    | Internet    | 80, 443  | ✅ PASS  | Mises à jour serveur       |
| WAN    | DMZ         | 80, 443  | ✅ PASS  | Via NAT (voir doc 04)      |
| WAN    | LAN         | *        | ❌ BLOCK | Jamais d'accès direct LAN  |

> 📄 Ce tableau est la **matrice de flux** à produire pour l'E5. Adapte-la avec tes vraies IPs et ports.

---

## ➡️ Suite : `04-nat.md`
