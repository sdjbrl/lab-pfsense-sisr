# 01 — Installation de pfSense CE

## 📥 Télécharger l'ISO

1. Aller sur [https://www.pfsense.org/download/](https://www.pfsense.org/download/)
2. Choisir :
   - **Architecture** : AMD64
   - **Installer** : DVD Image (ISO)
   - **Mirror** : n'importe lequel proche de toi
3. Télécharger le fichier `.iso.gz` et le décompresser

---

## ⚙️ Créer la VM pfSense dans VirtualBox

> Si tu utilises le Vagrantfile, les VMs `client-lan` et `srv-dmz` sont prêtes. Il te reste à créer pfSense manuellement.

### Paramètres de la VM

| Paramètre        | Valeur                        |
|------------------|-------------------------------|
| Nom              | LAB-PFSENSE                   |
| Type             | BSD → FreeBSD (64-bit)        |
| RAM              | 1024 Mo minimum               |
| Disque           | 8 Go (dynamique)              |
| Réseau carte 1   | Host-Only `vboxnet0` (WAN)    |
| Réseau carte 2   | Réseau interne `lan-net` (LAN)|
| Réseau carte 3   | Réseau interne `dmz-net` (DMZ)|

### Créer les réseaux internes dans VirtualBox

```
VirtualBox → Fichier → Gestionnaire de réseau host-only
→ Créer vboxnet0 : 192.168.56.1/24 (WAN simulé)

Les réseaux internes lan-net et dmz-net sont créés automatiquement
dès qu'une VM y est attachée.
```

---

## 🖥️ Installation de pfSense depuis l'ISO

### Étape 1 — Boot sur l'ISO

1. Dans les paramètres de la VM → Stockage → Ajouter l'ISO pfSense
2. Démarrer la VM → elle boot sur le programme d'installation

### Étape 2 — Séquence d'installation

```
Accept → Install pfSense
→ Auto (ZFS) ou UFS selon préférence
→ Stripe (une seule partition, c'est un lab)
→ Sélectionner le disque virtuel → OK
→ Confirmer l'effacement → YES
→ Installation en cours (~2 min)
→ Reboot (retirer l'ISO avant)
```

### Étape 3 — Premier démarrage : assignation des interfaces

Au boot, pfSense affiche un menu de configuration des interfaces.

```
Do you want to configure VLANs now? → n (pas maintenant)

Enter the WAN interface name → em0     (1ère carte réseau = Host-Only WAN)
Enter the LAN interface name → em1     (2ème carte = réseau interne LAN)
Enter the Optional 1 interface → em2   (3ème carte = réseau interne DMZ)
Enter the Optional 2 interface → (vide, Entrée pour terminer)

Do you want to proceed? → y
```

> 💡 `em0`, `em1`, `em2` sont les noms d'interfaces sous FreeBSD pour des cartes Intel virtuelles VirtualBox. Vérifie avec `ifconfig -a` si les noms diffèrent.

### Étape 4 — Accéder à l'interface Web

pfSense affiche à l'écran les adresses IP configurées :

```
WAN  (em0) : DHCP → 192.168.56.x (attribuée par VirtualBox)
LAN  (em1) : 192.168.1.1/24 (par défaut pfSense)
OPT1 (em2) : non configurée
```

Depuis ta machine hôte ou la VM `client-lan` :

```bash
# Modifier d'abord l'IP LAN via le menu pfSense (option 2)
# et choisir 10.0.1.1/24 pour correspondre au lab

# Accès WebUI depuis le client LAN
http://10.0.1.1
# Login par défaut :
# Utilisateur : admin
# Mot de passe : pfsense
```

> 🔒 **À faire immédiatement** : changer le mot de passe admin par défaut dans `System → User Manager`.

---

## ✅ Vérification post-installation

- [ ] pfSense accessible sur `http://10.0.1.1` depuis `client-lan`
- [ ] Wizard de configuration initial complété
- [ ] Mot de passe admin changé
- [ ] WAN reçoit une IP DHCP de VirtualBox
- [ ] LAN configuré sur 10.0.1.1/24
- [ ] Interface OPT1 (future DMZ) visible mais non configurée

---

## ➡️ Suite : `02-interfaces.md`
