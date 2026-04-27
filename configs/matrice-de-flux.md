# Matrice de Flux — lab-pfsense-sisr

> Document à adapter avec tes vraies IPs et à inclure dans ton dossier E5.
> La matrice de flux prouve que tu maîtrises la politique de sécurité réseau.

---

## Informations du réseau

| Zone       | Réseau         | IP Gateway  | Rôle                        |
|------------|----------------|-------------|-----------------------------|
| WAN        | 192.168.56.0/24| —           | Accès Internet (simulé)     |
| LAN        | 10.0.1.0/24    | 10.0.1.1    | Postes utilisateurs         |
| DMZ        | 10.0.2.0/24    | 10.0.2.1    | Serveurs exposés publiquement|
| VPN Tunnel | 172.16.0.0/24  | —           | Clients VPN distants        |

---

## Matrice de flux complète

| # | Source         | Destination     | Proto | Port(s)    | Action   | Règle pfSense              | Justification                          |
|---|----------------|-----------------|-------|------------|----------|----------------------------|----------------------------------------|
| 1 | LAN            | WAN (Internet)  | TCP   | 80, 443    | ✅ PASS  | LAN → Internet Web         | Navigation utilisateurs                |
| 2 | LAN            | WAN (Internet)  | UDP   | 53         | ✅ PASS  | LAN → DNS                  | Résolution DNS externe                 |
| 3 | LAN            | DMZ (10.0.2.10) | TCP   | 80, 443    | ✅ PASS  | LAN → DMZ Web              | Consultation serveur web interne       |
| 4 | LAN            | DMZ             | *     | *          | ❌ BLOCK | LAN → DMZ Deny rest        | Pas d'accès admin depuis LAN           |
| 5 | LAN            | LAN             | *     | *          | ✅ PASS  | LAN → LAN (implicit)       | Communications intra-LAN               |
| 6 | **DMZ**        | **LAN**         | ***** | *****      | **❌ BLOCK** | **DMZ → LAN CRITIQUE** | **Isolation DMZ — règle fondamentale** |
| 7 | DMZ            | WAN (Internet)  | TCP   | 80, 443    | ✅ PASS  | DMZ → Internet MAJ         | Mises à jour packages serveur          |
| 8 | DMZ            | pfSense (DMZ GW)| UDP   | 53         | ✅ PASS  | DMZ → DNS pfSense          | Résolution DNS                         |
| 9 | DMZ            | WAN / LAN       | *     | *          | ❌ BLOCK | DMZ → Deny all             | Isoler la DMZ                          |
| 10| WAN (Internet) | DMZ (10.0.2.10) | TCP   | 80         | ✅ PASS  | WAN → DMZ Port Fwd :80     | Accès public au serveur web            |
| 11| WAN (Internet) | DMZ (10.0.2.10) | TCP   | 443        | ✅ PASS  | WAN → DMZ Port Fwd :443    | Accès public HTTPS                     |
| 12| WAN (Internet) | LAN             | *     | *          | ❌ BLOCK | WAN → LAN Deny (implicit)  | LAN jamais exposé directement          |
| 13| WAN (Internet) | pfSense WAN     | UDP   | 1194       | ✅ PASS  | WAN → OpenVPN              | Connexions VPN entrantes               |
| 14| VPN (172.16.x) | LAN             | *     | *          | ✅ PASS  | VPN → LAN                  | Accès télétravailleurs au LAN          |
| 15| VPN (172.16.x) | DMZ             | TCP   | 80, 443    | ✅ PASS  | VPN → DMZ Web              | Admin distant serveur DMZ              |
| 16| VPN (172.16.x) | DMZ             | TCP   | 22         | ✅ PASS  | VPN → DMZ SSH admin        | Admin SSH depuis VPN uniquement        |

---

## Règles implicites pfSense (non visibles dans l'interface)

| Règle implicite                    | Comportement                                           |
|------------------------------------|--------------------------------------------------------|
| Anti-lockout rule                  | Toujours : LAN → pfSense WebUI (port 443/80) autorisé |
| Stateful firewall                  | Réponses aux connexions établies toujours autorisées   |
| Implicit deny                      | Tout trafic sans règle correspondante = bloqué         |

---

## Légende

| Symbole | Signification                   |
|---------|---------------------------------|
| ✅ PASS  | Trafic autorisé                 |
| ❌ BLOCK | Trafic bloqué                   |
| *       | Tous protocoles / tous ports    |
| 🔑      | Règle de sécurité critique      |

---

> **Note E5** : Lors de la présentation, sois capable d'expliquer chaque ligne de cette matrice.
> Le jury peut te demander : "Pourquoi la règle 6 est-elle critique ?"
> Réponse attendue : "Si la DMZ est compromise, cette règle empêche l'attaquant de pivoter vers le LAN et d'accéder aux données sensibles des utilisateurs."
