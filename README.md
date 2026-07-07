# soft-deletes-mac

Registro de dónde se acumula espacio en esta Mac y script para limpiarlo.
Origen: limpieza del 2026-07-06, que bajó el disco de 115 GB a 66 GB usados (~49 GB).

## Uso

```sh
./cleanup.sh          # solo reporta cuánto ocupa cada objetivo
./cleanup.sh --clean  # borra (pide confirmación)
```

## Qué limpia y por qué es seguro

| Objetivo | Qué es | Al borrarlo |
|---|---|---|
| `~/.cache` | Cachés de herramientas dev (uv, pip…) | Se regenera solo |
| `~/Library/Caches/{Google, ms-playwright*, node-gyp, pnpm}` | Cachés de apps | Se regeneran solos |
| Caché de Homebrew (`brew cleanup --prune=all`) | Descargas y versiones viejas | Se re-descarga si hace falta |
| Caché de Go (`go clean -cache`) | Objetos de compilación | Se recompila |
| Store de pnpm (`pnpm store prune`) | Paquetes sin referencias | Se re-descargan |
| Docker `system prune -a` + `builder prune` | Imágenes/contenedores detenidos sin usar y caché de build | Se re-descargan/reconstruyen. **Nunca usa `--volumes`** |
| `~/Library/Application Support/Claude/{vm_bundles, claude-code-vm, *Cache*}` | VMs del modo agente local y cachés de Claude Desktop | Se re-descargan al usar la función |
| `~/.claude-science` | Entorno conda de análisis científico de Claude | Se reinstala solo al usarlo |

## Qué NO toca (y por qué)

- **Volúmenes de Docker** — pueden contener bases de datos (pgdata, minio).
- **`~/.local`** — binarios y herramientas vivas: `claude`, Neovim con plugins, uv.
- **`~/Developer`** — proyectos.
- **`~/Library/Application Support`** de otras apps — configuraciones y sesiones.

## Lecciones de la limpieza original (2026-07-06)

- **`Docker.raw` engaña**: Finder muestra el tamaño *aparente* (era 228 GB); el real se ve con `du` (era 19 GB). Docker Desktop devuelve espacio a macOS automáticamente tras un prune.
- **Postgres con réplica rota infla `pg_wal`**: el cluster bmo acumuló 13 GB de WAL con solo 45 MB de datos reales. Si un nodo Patroni deja de sincronizar, el WAL crece sin límite (revisar replication slots huérfanos).
- **El espacio "invisible"** en el volumen de datos son zonas protegidas por privacidad (Fototeca, Mensajes, Mail, Papelera) — se ven en Ajustes → General → Almacenamiento, no con `du`.
- **"Other Volumes" en Utilidad de Discos** = los demás volúmenes APFS del mismo contenedor (Data, Preboot, VM, Recovery); no es espacio perdido.

## Chequeo rápido de dónde se fue el disco

```sh
df -h /System/Volumes/Data                          # cuánto hay usado
du -sh ~/* ~/.[!.]* 2>/dev/null | sort -rh | head   # top de la carpeta de usuario
du -sh ~/Library/* 2>/dev/null | sort -rh | head    # top de Library
docker system df                                    # cuánto ocupa Docker
tmutil listlocalsnapshots /                         # snapshots de Time Machine
```
