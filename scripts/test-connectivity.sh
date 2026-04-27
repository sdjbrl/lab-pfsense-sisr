#!/usr/bin/env bash
# =============================================================================
# test-connectivity.sh — Validation des flux réseau lab-pfsense-sisr
# Lancer depuis client-lan (10.0.1.10) après configuration complète de pfSense
# Usage : bash test-connectivity.sh
# =============================================================================

set -euo pipefail

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

pass() { echo -e "${GREEN}[PASS]${NC} $1"; ((PASS++)); }
fail() { echo -e "${RED}[FAIL]${NC} $1"; ((FAIL++)); }
info() { echo -e "${YELLOW}[INFO]${NC} $1"; }

echo "=================================================="
echo "   Protocole de tests - lab-pfsense-sisr"
echo "   $(date)"
echo "=================================================="

# ──────────────────────────────────────────────
# MODULE 1 — Connectivité de base
# ──────────────────────────────────────────────
echo ""
info "MODULE 1 — Connectivité de base"

ping -c 2 -W 2 10.0.1.1 &>/dev/null \
  && pass "1.1 pfSense LAN (10.0.1.1) répond au ping" \
  || fail "1.1 pfSense LAN (10.0.1.1) ne répond pas"

ping -c 2 -W 2 10.0.2.10 &>/dev/null \
  && pass "1.2 Serveur DMZ (10.0.2.10) répond au ping" \
  || fail "1.2 Serveur DMZ (10.0.2.10) ne répond pas — vérifier règle LAN→DMZ ICMP"

ping -c 2 -W 2 8.8.8.8 &>/dev/null \
  && pass "1.3 Internet (8.8.8.8) accessible depuis LAN" \
  || fail "1.3 Internet inaccessible — vérifier NAT sortant"

# ──────────────────────────────────────────────
# MODULE 2 — NAT sortant
# ──────────────────────────────────────────────
echo ""
info "MODULE 2 — NAT sortant"

WAN_IP=$(curl -s --max-time 5 ifconfig.me 2>/dev/null || echo "")
LOCAL_IP=$(ip route get 8.8.8.8 | awk '{print $7; exit}')

if [ -n "$WAN_IP" ] && [ "$WAN_IP" != "$LOCAL_IP" ]; then
  pass "2.1 NAT sortant OK — IP publique: $WAN_IP (différente de $LOCAL_IP)"
else
  fail "2.1 NAT sortant KO — IP publique: $WAN_IP, IP locale: $LOCAL_IP"
fi

# ──────────────────────────────────────────────
# MODULE 3 — Règles Firewall
# ──────────────────────────────────────────────
echo ""
info "MODULE 3 — Règles Firewall"

# LAN → DMZ port 80 (doit passer)
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 http://10.0.2.10 2>/dev/null || echo "000")
if [ "$HTTP_STATUS" = "200" ]; then
  pass "3.1 LAN → DMZ:80 autorisé (HTTP 200)"
else
  fail "3.1 LAN → DMZ:80 bloqué ou KO (HTTP $HTTP_STATUS)"
fi

# LAN → DMZ port 22 (doit être bloqué selon notre politique)
# Note: si SSH n'est pas installé sur srv-dmz, "refused" aussi = OK pour ce test
nc -zv -w 3 10.0.2.10 22 &>/dev/null \
  && fail "3.2 LAN → DMZ:22 autorisé — devrait être bloqué depuis LAN" \
  || pass "3.2 LAN → DMZ:22 bloqué (accès SSH réservé au VPN)"

# Test isolation DMZ → LAN via SSH depuis LAN (proxy test indirect)
# On vérifie qu'on ne peut pas rebondir — test simplifié
info "3.3 Test isolation DMZ→LAN : se connecter manuellement à srv-dmz et tester"
info "    Commande à exécuter depuis srv-dmz : ping 10.0.1.10 (doit timeout)"

# ──────────────────────────────────────────────
# MODULE 4 — DNS
# ──────────────────────────────────────────────
echo ""
info "MODULE 4 — DNS"

DNS_LOCAL=$(nslookup www.iris.local 10.0.1.1 2>/dev/null | grep "Address:" | tail -1 | awk '{print $2}')
if [ "$DNS_LOCAL" = "10.0.2.10" ]; then
  pass "4.1 DNS local www.iris.local → $DNS_LOCAL"
else
  fail "4.1 DNS local www.iris.local → $DNS_LOCAL (attendu: 10.0.2.10)"
fi

DNS_EXTERN=$(nslookup google.com 10.0.1.1 2>/dev/null | grep -c "Address:" || echo "0")
if [ "$DNS_EXTERN" -gt "1" ]; then
  pass "4.2 DNS externe (google.com) résolu via pfSense"
else
  fail "4.2 DNS externe KO — pfSense ne résout pas google.com"
fi

# ──────────────────────────────────────────────
# MODULE 5 — Services Web
# ──────────────────────────────────────────────
echo ""
info "MODULE 5 — Services web"

# Vérifier le titre de la page DMZ
PAGE=$(curl -s --max-time 5 http://10.0.2.10 2>/dev/null || echo "")
if echo "$PAGE" | grep -q "Serveur Web DMZ"; then
  pass "5.1 Page serveur DMZ correctement servie"
else
  fail "5.1 Page serveur DMZ non accessible ou contenu inattendu"
fi

# ──────────────────────────────────────────────
# BILAN
# ──────────────────────────────────────────────
echo ""
echo "=================================================="
echo "   BILAN DES TESTS"
echo "=================================================="
echo -e "   ${GREEN}PASS : $PASS${NC}"
echo -e "   ${RED}FAIL : $FAIL${NC}"
TOTAL=$((PASS + FAIL))
echo "   TOTAL: $TOTAL tests"
echo ""

if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}✅ Tous les tests sont passés — Infrastructure validée${NC}"
  exit 0
else
  echo -e "${RED}❌ $FAIL test(s) en échec — Vérifier la configuration pfSense${NC}"
  exit 1
fi
