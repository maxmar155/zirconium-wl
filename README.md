# zirconium-wl

[Zirconium](https://github.com/zirconium-dev/zirconium) con el driver WiFi Broadcom `wl` (BCM4360, MacBook Air 2015) ya incluido.

GitHub Actions la reconstruye cada día sobre `ghcr.io/zirconium-dev/zirconium:latest`, compilando `wl` para el kernel exacto de esa versión. Si una compilación falla, no se publica nada y los equipos siguen con la última imagen buena.

Usarla en un equipo con Zirconium:

```bash
sudo bootc switch ghcr.io/maxmar155/zirconium-wl:latest
```
