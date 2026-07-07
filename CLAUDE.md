# CLAUDE.md

Herramienta de limpieza de disco para la Mac de Marco. Un solo script (`cleanup.sh`,
zsh) con dos modos: sin argumentos reporta tamaños, con `--clean` borra previa
confirmación. El README documenta cada ubicación y las lecciones de la limpieza
original (2026-07-06, ~49 GB recuperados).

## Reglas de seguridad — NO negociables

Al modificar `cleanup.sh` o proponer nuevos objetivos de limpieza:

- **Nunca agregar `--volumes` al prune de Docker.** Los volúmenes contienen bases
  de datos (pgdata, minio). Es la regla más importante del repo.
- Solo se agregan objetivos **regenerables o re-descargables** (cachés, VMs,
  paquetes). Nada que contenga estado único: proyectos, configuraciones,
  sesiones, datos de usuario.
- No tocar `~/.local` (binarios de `claude`, Neovim, uv), `~/Developer`,
  ni `~/Library/Application Support` de apps ajenas al script.
- Todo `rm -rf` nuevo va precedido de verificación `[[ -e ... ]]` y dentro de la
  confirmación única del modo `--clean`. El modo reporte jamás borra nada.

## Convenciones

- Idioma del repo: español (comentarios, README, salida del script).
- El script debe funcionar aunque falte una herramienta (`command -v` antes de
  usar brew/go/pnpm/docker) y aunque un objetivo ya no exista.
- Si se agrega un objetivo nuevo, actualizar también la tabla del README
  ("Qué limpia y por qué es seguro").

## Contexto útil

- `du` no puede medir zonas protegidas por privacidad (Fototeca, Mensajes, Mail,
  Papelera) ni con sudo; no intentar "arreglarlo" — se consulta en
  Ajustes → General → Almacenamiento.
- `Docker.raw` es un archivo sparse: Finder muestra el tamaño aparente, `du` el
  real. Docker Desktop devuelve espacio a macOS solo tras un prune.
- Verificación manual del script: correr `./cleanup.sh` (modo reporte) y revisar
  que no liste nada fuera de los objetivos declarados.
