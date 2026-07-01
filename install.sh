#!/bin/bash
set -e

echo "=== INICIANDO INSTALADOR DE PROXY TOR USER-SPACE ==="
echo "Optimizado para servidores compartidos (ej. IONOS Hosting) y Debian-based."
echo "Este script instalara Tor en espacio de usuario en ~/tor-bin"
echo ""

# 1. Crear directorios
mkdir -p ~/tor-bin/data
cd ~/tor-bin

# 2. Descargar paquetes Debian (versión compatible con Debian 11 Bullseye / GLIBC 2.31)
echo "Descargando binario de Tor..."
wget -q --show-progress https://deb.debian.org/debian/pool/main/t/tor/tor_0.4.5.16-1_amd64.deb

echo "Descargando dependencias (libevent)..."
wget -q --show-progress https://deb.debian.org/debian/pool/main/libe/libevent/libevent-2.1-7_2.1.12-stable-1_amd64.deb

echo "Descargando base de datos GeoIP..."
wget -q --show-progress https://deb.debian.org/debian/pool/main/t/tor/tor-geoipdb_0.4.5.16-1_all.deb

# 3. Extraer paquetes en el directorio de usuario
echo "Extrayendo archivos..."
dpkg-deb -x tor_0.4.5.16-1_amd64.deb .
dpkg-deb -x libevent-2.1-7_2.1.12-stable-1_amd64.deb .
dpkg-deb -x tor-geoipdb_0.4.5.16-1_all.deb .

# Limpiar archivos .deb temporales
rm -f *.deb

# 4. Crear archivo torrc optimizado para EE.UU. y velocidad
echo "Creando configuracion torrc..."
cat << 'EOF' > ~/tor-bin/torrc
SocksPort 127.0.0.1:40001
HTTPTunnelPort 127.0.0.1:40002
DataDirectory ~/tor-bin/data
Log notice file ~/tor-bin/tor.log
GeoIPFile ~/tor-bin/usr/share/tor/geoip
GeoIPv6File ~/tor-bin/usr/share/tor/geoip6
ExitNodes {us}
StrictNodes 0
NumCPUs 4
CircuitBuildTimeout 5
NewCircuitPeriod 15
MaxCircuitDirtiness 120
EOF

# Convertir ruta relativa a absoluta en torrc para evitar fallos si cambia el CWD
sed -i "s|~/|$HOME/|g" ~/tor-bin/torrc

# 5. Crear el script administrador de Tor (manage_tor.sh)
echo "Creando script administrador manage_tor.sh..."
cat << 'EOF' > ~/tor-bin/manage_tor.sh
#!/bin/bash

TOR_DIR="$HOME/tor-bin"
TOR_BIN="$TOR_DIR/usr/bin/tor"
TORRC="$TOR_DIR/torrc"
export LD_LIBRARY_PATH="$TOR_DIR/usr/lib/x86_64-linux-gnu:$TOR_DIR/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"

start() {
    if pgrep -f "$TOR_BIN" > /dev/null; then
        echo "Tor ya se esta ejecutando."
        return
    fi
    echo "Iniciando Tor..."
    nohup "$TOR_BIN" -f "$TORRC" > "$TOR_DIR/tor_init.log" 2>&1 < /dev/null &
    sleep 3
    if pgrep -f "$TOR_BIN" > /dev/null; then
        echo "Tor iniciado con exito."
    else
        echo "Error al iniciar Tor. Revisa $TOR_DIR/tor_init.log"
    fi
}

stop() {
    if ! pgrep -f "$TOR_BIN" > /dev/null; then
        echo "Tor no se esta ejecutando."
        return
    fi
    echo "Deteniendo Tor..."
    killall -9 tor || pkill -9 -f "$TOR_BIN"
    echo "Tor detenido."
}

status() {
    if pgrep -f "$TOR_BIN" > /dev/null; then
        echo "Tor esta ACTIVO."
        echo ""
        echo "--- Puertos en escucha ---"
        netstat -tuln 2>/dev/null | grep -E '40001|40002' || ss -tuln 2>/dev/null | grep -E '40001|40002' || echo "Puertos: 40001 (SOCKS5) y 40002 (HTTP)"
        echo ""
        echo "--- Progreso/Estado de Conexion ---"
        tail -n 15 "$TOR_DIR/tor.log"
    else
        echo "Tor esta INACTIVO."
    fi
}

restart() {
    stop
    sleep 1
    start
}

clean_restart() {
    stop
    echo "Borrando cache de circuitos antiguos..."
    rm -rf "$TOR_DIR/data/*"
    sleep 1
    start
}

case "$1" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    status)
        status
        ;;
    restart)
        restart
        ;;
    clean)
        clean_restart
        ;;
    *)
        echo "Uso: $0 {start|stop|status|restart|clean}"
        exit 1
        ;;
esac
EOF

chmod +x ~/tor-bin/manage_tor.sh

echo ""
echo "=================================================="
echo "¡Instalacion completada con exito!"
echo "Usa: ~/tor-bin/manage_tor.sh start para iniciar."
echo "Proxy HTTP Tunnel en escucha en: 127.0.0.1:40002"
echo "=================================================="
