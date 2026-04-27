# -*- mode: ruby -*-
# vi: set ft=ruby :

# Lab pfSense SISR — 3 VMs : pfSense + Client LAN + Serveur DMZ
# Prérequis : VirtualBox 7.x + Vagrant 2.x
# pfSense doit être installé manuellement depuis l'ISO (voir docs/01-installation.md)

Vagrant.configure("2") do |config|

  # ──────────────────────────────────────────────
  # Réseau host-only simulant le WAN
  # ──────────────────────────────────────────────
  # VirtualBox crée automatiquement ces réseaux host-only.
  # WAN  : 192.168.56.0/24 (réseau host-only par défaut VirtualBox)
  # LAN  : 10.0.1.0/24
  # DMZ  : 10.0.2.0/24

  # ──────────────────────────────────────────────
  # VM 1 — pfSense Firewall
  # Installation manuelle depuis l'ISO pfSense CE
  # ──────────────────────────────────────────────
  config.vm.define "pfsense" do |pf|
    pf.vm.box = "generic/freebsd13"   # Base FreeBSD — remplace par l'ISO pfSense
    pf.vm.hostname = "pfsense"

    # Interface WAN (NAT vers Internet ou host-only simulant le WAN)
    pf.vm.network "private_network", ip: "192.168.56.254", virtualbox__intnet: "wan-net"

    # Interface LAN
    pf.vm.network "private_network", ip: "10.0.1.1", virtualbox__intnet: "lan-net"

    # Interface DMZ
    pf.vm.network "private_network", ip: "10.0.2.1", virtualbox__intnet: "dmz-net"

    pf.vm.provider "virtualbox" do |vb|
      vb.name   = "LAB-PFSENSE"
      vb.memory = 1024
      vb.cpus   = 1
      # Active le mode promiscuous pour que pfSense voit tout le trafic
      vb.customize ["modifyvm", :id, "--nicpromisc2", "allow-all"]
      vb.customize ["modifyvm", :id, "--nicpromisc3", "allow-all"]
      vb.customize ["modifyvm", :id, "--nicpromisc4", "allow-all"]
    end
  end

  # ──────────────────────────────────────────────
  # VM 2 — Client LAN (Debian 12)
  # Simule un poste utilisateur sur le réseau LAN
  # ──────────────────────────────────────────────
  config.vm.define "client-lan" do |cli|
    cli.vm.box      = "bento/debian-12"
    cli.vm.hostname = "client-lan"

    cli.vm.network "private_network", ip: "10.0.1.10", virtualbox__intnet: "lan-net"

    cli.vm.provider "virtualbox" do |vb|
      vb.name   = "LAB-CLIENT-LAN"
      vb.memory = 512
      vb.cpus   = 1
    end

    # Configure la gateway vers pfSense
    cli.vm.provision "shell", inline: <<-SHELL
      # 0. Fix DNS et miroir apt (VirtualBox NAT DNS = 10.0.2.3)
      echo "nameserver 10.0.2.3" > /etc/resolv.conf
      sed -i 's|httpredir.debian.org|deb.debian.org|g' /etc/apt/sources.list
      # 1. Packages via NAT (route par défaut préservée)
      apt-get update -qq && apt-get install -y -qq curl wget nmap tcpdump || true
      # 2. Ajouter route vers le LAN pfSense (sans toucher la route par défaut NAT)
      ip route add 10.0.1.0/24 via 10.0.1.1 dev eth1 2>/dev/null || true
      echo "✅ Client LAN prêt — IP: 10.0.1.10 | GW pfSense: 10.0.1.1"
    SHELL
  end

  # ──────────────────────────────────────────────
  # VM 3 — Serveur Web DMZ (Debian 12 + Apache)
  # Simule un serveur exposé en DMZ
  # ──────────────────────────────────────────────
  config.vm.define "srv-dmz" do |dmz|
    dmz.vm.box      = "bento/debian-12"
    dmz.vm.hostname = "srv-dmz"

    dmz.vm.network "private_network", ip: "10.0.2.10", virtualbox__intnet: "dmz-net"

    dmz.vm.provider "virtualbox" do |vb|
      vb.name   = "LAB-SRV-DMZ"
      vb.memory = 512
      vb.cpus   = 1
    end

    dmz.vm.provision "shell", inline: <<-SHELL
      # 0. Fix DNS et miroir apt (VirtualBox NAT DNS = 10.0.2.3)
      echo "nameserver 10.0.2.3" > /etc/resolv.conf
      sed -i 's|httpredir.debian.org|deb.debian.org|g' /etc/apt/sources.list
      # 1. Packages via NAT (route par défaut préservée)
      apt-get update -qq && apt-get install -y -qq apache2 curl || true
      # 2. Ajouter route vers la DMZ pfSense (sans toucher la route par défaut NAT)
      ip route add 10.0.2.0/24 via 10.0.2.1 dev eth1 2>/dev/null || true
      # Page de test personnalisée
      mkdir -p /var/www/html
      cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head><title>Serveur DMZ - LAB SISR</title></head>
<body>
  <h1>🟢 Serveur Web DMZ opérationnel</h1>
  <p>IP: 10.0.2.10 | Réseau: DMZ</p>
  <p>Si tu vois cette page depuis le LAN, le port forwarding fonctionne.</p>
</body>
</html>
EOF
      systemctl enable apache2 && systemctl start apache2
      echo "✅ Serveur DMZ prêt — Apache sur 10.0.2.10:80"
    SHELL

  end

end
