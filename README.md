# SIPEM-SERVER

Infraestructura Docker y scripts de automatización para construir y desplegar los proyectos JSP de SIPEM. Este repositorio **no contiene código fuente** de las aplicaciones — solo la configuración de build, Docker y scripts.

## Proyectos Soportados

| Aplicación | Java | DataSource |
|---|---|---|
| `sipem_auditoria_medica` | 7 | `jdbc/dbamedica` (Oracle) |
| `trabajo_social_cem` | 8 | `jdbc/isset` (Oracle) |
| `trabajo_social_umf` | 7 | `jdbc/isset` (Oracle) |
| `seceisset` | 8 | Múltiples Oracle + SQL Server |

## Requisitos

- **Docker Desktop**
- **Maven 3.6+** ([Descargar](https://maven.apache.org/download.cgi))
- **Java JDK 8** ([Adoptium](https://adoptium.net/))

## Configuración Inicial

### 1. Clonar el repositorio

```bash
git clone <url-del-repo>
cd SIPEM-SERVER
```

### 2. Configurar rutas

```bash
copy .env.example .env
```

Edita `.env` y ajusta `SIPEM_BASE_DIR` a la ruta donde están tus proyectos JSP:

```env
SIPEM_BASE_DIR=D:\develop\SIPEM
```

Los proyectos JSP deben existir como directorios hermanos de `SIPEM-SERVER`:

```
SIPEM_BASE_DIR/
├── SIPEM-SERVER/          ← este repositorio
├── sipem_auditoria_medica/
├── trabajo_social_cem/
├── trabajo_social_umf/
└── seceisset/
```

### 3. Configurar base de datos

```bash
copy docker\context.xml.example docker\context.xml
```

Edita `docker/context.xml` con las credenciales reales de tus bases de datos Oracle y SQL Server.

> **Nota:** `context.xml` está en `.gitignore` y nunca se sube al repositorio.

### 4. Copiar sipem.jar

Copia `sipem.jar` desde cualquiera de los proyectos:

```bash
copy ..\sipem_auditoria_medica\WebContent\WEB-INF\lib\sipem.jar libs\
```

## Uso

### Construir todos los proyectos

```bash
.\scripts\build-all.bat
```

### Construir un proyecto individual

```bash
.\scripts\build-project.bat sipem_auditoria_medica
.\scripts\build-project.bat trabajo_social_cem
.\scripts\build-project.bat seceisset
```

Aliases disponibles: `auditoria`, `cem`, `umf`

### Iniciar Tomcat

```bash
.\scripts\start-tomcat.bat
```

### Build + Deploy completo

```bash
.\scripts\deploy.bat
```

### Modo desarrollo (Hot Reload)

```bash
.\scripts\dev-init.bat          # Primera vez / cambios en pom.xml
.\scripts\dev-compile.bat cem   # Recompilación rápida
```

### Tareas VSCode/Cursor

`Ctrl+Shift+P` → "Tasks: Run Task" para acceder a todas las tareas predefinidas.

## URLs de Acceso

| Aplicación | URL |
|---|---|
| Auditoría Médica | http://localhost:8080/sipem_auditoria_medica |
| Trabajo Social CEM | http://localhost:8080/trabajo_social_cem |
| Trabajo Social UMF | http://localhost:8080/trabajo_social_umf |
| SECEISSET | http://localhost:8080/seceisset |

## Estructura del Proyecto

```
SIPEM-SERVER/
├── docker/                      # Configuración Docker
│   ├── Dockerfile.tomcat        # Imagen Tomcat 9 + JDK 8
│   ├── docker-compose.yml       # Producción
│   ├── docker-compose.dev.yml   # Desarrollo (hot reload)
│   ├── context.xml.example      # Template de DataSources
│   └── context.xml              # ← TU config local (gitignored)
├── scripts/                     # Scripts de automatización
│   ├── build-all.bat
│   ├── build-project.bat
│   ├── deploy.bat
│   ├── start-tomcat.bat
│   ├── dev-init.bat
│   ├── dev-compile.bat
│   └── check-maven.bat
├── deployments/                 # WARs generados (gitignored)
├── libs/                        # sipem.jar (gitignored)
├── .env.example                 # Template de configuración
└── MIGRATION.md                 # Guía de migración Eclipse → Maven
```

## Comandos Docker

```bash
# Ver logs
docker-compose -f docker/docker-compose.yml logs -f

# Detener
docker-compose -f docker/docker-compose.yml stop

# Reiniciar
docker-compose -f docker/docker-compose.yml restart
```

## Troubleshooting

| Problema | Solución |
|---|---|
| Maven no encontrado | Instalar Maven 3.6+ y agregar al PATH |
| Docker no está corriendo | Iniciar Docker Desktop |
| sipem.jar no encontrado | Copiar desde `WebContent/WEB-INF/lib/` de cualquier proyecto |
| WAR no se despliega | Verificar volumen montado y logs de Tomcat |
| DataSource no encontrado | Verificar `docker/context.xml` esté configurado |

## Migración desde Eclipse

Ver [MIGRATION.md](MIGRATION.md) para detalles sobre la migración desde Eclipse y configuración específica de cada proyecto.
