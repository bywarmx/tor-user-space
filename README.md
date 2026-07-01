# Tor User-Space Proxy for Shared Hosting (IONOS & Others)

Este proyecto proporciona un instalador automatizado y scripts de administración para ejecutar un proxy local **Tor en espacio de usuario** (User-Space) en servidores de hosting compartido (como **IONOS**, GoDaddy, Hostinger, etc.) donde no se cuenta con privilegios de `root` o acceso `sudo`.

Este método es idóneo para enrutar peticiones de scripts de PHP, Python o comandos cURL a nivel de aplicación, evitando bloqueos de red y evadiendo firewalls que restrinjan conexiones directas o UDP (como Wireguard/WARP).

---

## 🚀 Características Clave

* **Cero Root:** No requiere permisos de administrador (`sudo`). Se instala por completo en tu directorio `home` (`~/tor-bin`).
* **Optimizado para IONOS:** Resuelve dependencias dinámicas ausentes (como `libevent-2.1.so.7`) de forma autónoma. Compatible con entornos Debian Bullseye y GLIBC 2.31+.
* **Doble Interfaz de Proxy:**
  * **Puerto 40001:** Proxy SOCKS5 convencional (`socks5h://127.0.0.1:40001`).
  * **Puerto 40002:** Proxy HTTP Tunnel compatible con scripts antiguos de cURL PHP/Python (`http://127.0.0.1:40002`).
* **Optimizado para Velocidad (EE.UU. Only):**
  * Configurado para enrutar el tráfico de salida a través de nodos rápidos de EE.UU. (`ExitNodes {us}`).
  * Descarte automático de circuitos lentos (`CircuitBuildTimeout 5`).
  * Habilitación de multiprocesamiento (`NumCPUs 4`) para acelerar la criptografía de paquetes.

---

## 📦 Métodos de Instalación Rápida

Conéctate por SSH a tu servidor remoto y ejecuta cualquiera de los siguientes métodos:

### Método 1: Instalar vía cURL
```bash
curl -sSL https://raw.githubusercontent.com/bywarmx/tor-user-space/main/install.sh | bash
```

### Método 2: Instalar vía Wget
```bash
wget -qO- https://raw.githubusercontent.com/bywarmx/tor-user-space/main/install.sh | bash
```

### Método 3: Instalar vía Git
```bash
git clone https://github.com/bywarmx/tor-user-space.git
cd tor-user-space
chmod +x install.sh
./install.sh
```

---

## 🛠️ Administración del Servicio

Una vez instalado, se generará el script de control en `~/tor-bin/manage_tor.sh`. Úsalo para controlar el servicio:

```bash
# Iniciar el proxy Tor en segundo plano
~/tor-bin/manage_tor.sh start

# Detener el proxy
~/tor-bin/manage_tor.sh stop

# Ver si está activo, los puertos y el log de bootstrap
~/tor-bin/manage_tor.sh status

# Reiniciar
~/tor-bin/manage_tor.sh restart

# Limpiar cache y forzar un cambio de IP inmediata
~/tor-bin/manage_tor.sh clean
```

---

## 💻 Integración con Scripts

### En tus scripts de PHP (cURL):
Ideal para integraciones Rapidleech/Vinaget. Apunta tus proxies a:
```text
127.0.0.1:40002
```
Tus scripts se conectarán por HTTP tunnel y saldrán a internet con la IP enmascarada de Tor.

### En tus scripts de Python:
```python
import requests

proxies = {
    "http": "http://127.0.0.1:40002",
    "https": "http://127.0.0.1:40002"
}

response = requests.get("https://checkip.amazonaws.com", proxies=proxies)
print("IP enmascarada:", response.text.strip())
```

### En consola de comandos (cURL):
```bash
curl -x http://127.0.0.1:40002 https://checkip.amazonaws.com
```

---

## 📄 Licencia
Este proyecto es libre y de código abierto bajo la Licencia MIT.
