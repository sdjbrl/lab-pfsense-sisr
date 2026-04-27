# 🔥 lab-pfsense-sisr

> Lab pédagogique BTS SIO SISR — Déploiement et configuration d'un firewall pfSense avec architecture WAN / LAN / DMZ, règles de filtrage, NAT et VPN OpenVPN.

---

## 🎯 Objectifs pédagogiques

À l'issue de ce lab, tu sauras :

- Déployer pfSense dans VirtualBox avec 3 interfaces réseau
- Configurer les règles de firewall par interface (politique **deny-all par défaut**)
- Mettre en place le NAT (PAT sortant + port forwarding entrant)
- Créer une **DMZ** correctement isolée
- Déployer un VPN OpenVPN "Road Warrior" pour l'accès distant
- Produire une **matrice de flux** documentée (exigée en E5 SISR)

---

## 🗺️ Architecture du lab

```
Internet (simulé)
      │
  [em0 - WAN]
  192.168.1.0/24 (réseau host-only "WAN")
      │
  ┌───┴───────────────┐
  │    pfSense         │
  │  Firewall / Router │
  └───┬───────────┬───┘
      │           │
  [em1 - LAN]  [em2 - DMZ]
  10.0.1.0/24  10.0.2.0/24
      │           │
  ┌───┴──┐    ┌───┴──────────┐
  │  PC  │    │  Serveur Web │
  │Client│    │  (Apache)    │
  └──────┘    └──────────────┘
```

| Interface | Rôle       | Réseau         | IP pfSense   |
|-----------|------------|----------------|--------------|
| em0       | WAN        | 192.168.1.0/24 | DHCP         |
| em1       | LAN        | 10.0.1.0/24    | 10.0.1.1/24  |
| em2       | DMZ        | 10.0.2.0/24    | 10.0.2.1/24  |

---

## 📁 Structure du repo

```
lab-pfsense-sisr/
├── README.md                      ← Ce fichier (vue d'ensemble)
├── Vagrantfile                    ← Démarrage automatique du lab
├── docs/
│   ├── 01-installation.md         ← Téléchargement et install pfSense
│   ├── 02-interfaces.md           ← Configuration WAN / LAN / DMZ
│   ├── 03-regles-firewall.md      ← Règles de filtrage par interface
│   ├── 04-nat.md                  ← NAT sortant + port forwarding
│   ├── 05-vpn-openvpn.md          ← VPN Road Warrior OpenVPN
│   ├── 06-dhcp-dns.md             ← DHCP + DNS Resolver
│   └── 07-recette.md              ← Protocole de tests de recette
├── configs/
│   ├── matrice-de-flux.md         ← Tableau source/dest/port/action
│   └── config-export-example.xml  ← Export XML pfSense de référence
└── scripts/
    └── test-connectivity.sh       ← Script de validation des flux
```

---

## 🚀 Démarrage rapide

### Prérequis

- [VirtualBox 7.x](https://www.virtualbox.org/)
- [Vagrant 2.x](https://www.vagrantup.com/)
- Image ISO pfSense CE 2.7.x : [Télécharger](https://www.pfsense.org/download/)

### Lancer le lab

```bash
git clone https://github.com/sdjbrl/lab-pfsense-sisr.git
cd lab-pfsense-sisr
vagrant up
```

> ⚠️ pfSense nécessite une installation manuelle depuis l'ISO. Le Vagrantfile prépare les VMs, mais tu dois installer pfSense toi-même (voir `docs/01-installation.md`).

---

## 📚 Ordre de lecture recommandé

1. `docs/01-installation.md` — Installation de pfSense
2. `docs/02-interfaces.md` — Configuration WAN/LAN/DMZ
3. `docs/06-dhcp-dns.md` — DHCP + DNS
4. `docs/03-regles-firewall.md` — **Cœur du lab**
5. `docs/04-nat.md` — NAT / Port forwarding
6. `docs/05-vpn-openvpn.md` — VPN OpenVPN
7. `docs/07-recette.md` — Validation finale
8. `configs/matrice-de-flux.md` — Document E5 à produire

---

## 🔗 Compétences BTS SIO SISR couvertes

| Compétence | Description                                    |
|------------|------------------------------------------------|
| B2.1       | Conception d'une solution d'infrastructure réseau |
| B2.2       | Installation et déploiement                   |
| B2.3       | Exploitation et dépannage                     |
| B3.2       | Préserver l'identité numérique (VPN, filtrage) |
| B3.3       | Sécuriser les équipements et les usages       |
| B3.4       | Garantir disponibilité et confidentialité     |
