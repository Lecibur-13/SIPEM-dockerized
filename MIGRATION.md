# Guía de Migración: Eclipse a Docker + Maven

Esta guía explica cómo se migraron los proyectos JSP de Eclipse a un entorno Docker con Maven, manteniendo los proyectos en sus ubicaciones originales.

## Filosofía de la Migración

**Los proyectos NO se mueven** de sus ubicaciones originales (`D:\develop\`). Solo se agregan archivos de configuración:

- `pom.xml` en cada proyecto (para Maven)
- Infraestructura Docker en `SIPEM-SERVER/`
- Scripts de automatización

Esto permite:
- Continuar usando Eclipse si es necesario
- Migración gradual sin riesgo
- Mantener historial de Git intacto
- Flexibilidad durante la transición

## Mapeo de Configuraciones Eclipse → Maven

### Deployment Assembly → maven-war-plugin

**Eclipse:**
- Deployment Assembly configura qué directorios se incluyen en el WAR y dónde se colocan

**Maven:**
```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-war-plugin</artifactId>
    <configuration>
        <warSourceDirectory>WebContent</warSourceDirectory>
    </configuration>
</plugin>
```

Para proyectos con `WebContent/`, Maven usa ese directorio directamente como fuente del WAR.

### Java Build Path → pom.xml

**Eclipse:**
- `.classpath` lista todas las dependencias JAR

**Maven:**
```xml
<dependencies>
    <dependency>
        <groupId>grupo</groupId>
        <artifactId>artefacto</artifactId>
        <version>version</version>
    </dependency>
</dependencies>
```

Las dependencias se declaran en `pom.xml` y Maven las descarga automáticamente.

### Source Directories → sourceDirectory

**Eclipse:**
- Java Build Path define directorios fuente como `src/clases`, `src/main/java`

**Maven:**
```xml
<build>
    <sourceDirectory>src/clases</sourceDirectory>
</build>
```

Maven compila desde el directorio especificado y coloca las clases compiladas en `WEB-INF/classes` automáticamente.

### Project Facets → web.xml

**Eclipse:**
- Project Facets define la versión de Dynamic Web Module (2.4)

**Maven:**
- La versión del módulo web se refleja en el `web.xml` existente (ya está en versión 2.4)
- No se requiere configuración adicional

### Server Runtime → Docker

**Eclipse:**
- Configuración de servidor Tomcat 9 en Eclipse

**Maven/Docker:**
- Reemplazado por Docker Compose con Tomcat 9
- Configuración en `docker/docker-compose.yml`

## Configuración por Proyecto

### sipem_auditoria_medica

**Ubicación:** `D:\develop\sipem_auditoria_medica`

**Características:**
- Java 7
- Estructura `WebContent/` tradicional
- Usa `warSourceDirectory` apuntando a `WebContent/`

**Dependencias principales:**
- JasperReports 3.6.1
- iText 2.1.0
- Apache POI 3.12
- Spring 2.5.6
- Oracle JDBC (ojdbc6)

**Configuración Maven:**
- `source/target`: 1.7
- `warSourceDirectory`: `WebContent`
- Output WAR: `SIPEM-SERVER/deployments/sipem_auditoria_medica.war`

### trabajo_social_cem

**Ubicación:** `D:\develop\trabajo_social_cem`

**Características:**
- Java 8
- Estructura moderna `src/main/webapp/` (ya existe)
- No requiere `warSourceDirectory` personalizado

**Dependencias principales:**
- JasperReports 3.6.1
- Spring 2.0.8
- Hibernate 3.2.6
- Oracle JDBC (ojdbc6)
- SQL Server JDBC (sqljdbc4)

**Configuración Maven:**
- `source/target`: 1.8
- Usa estructura estándar Maven (`src/main/webapp`)
- Output WAR: `SIPEM-SERVER/deployments/trabajo_social_cem.war`

### trabajo_social_umf

**Ubicación:** `D:\develop\trabajo_social_umf`

**Características:**
- Java 7
- Estructura `WebContent/` tradicional
- Similar a trabajo_social_cem pero con Java 7

**Dependencias principales:**
- Similar a trabajo_social_cem
- Spring 2.0.8
- Hibernate 3.2.6

**Configuración Maven:**
- `source/target`: 1.7
- `warSourceDirectory`: `WebContent`
- Output WAR: `SIPEM-SERVER/deployments/trabajo_social_umf.war`

### seceisset

**Ubicación:** `D:\develop\seceisset`

**Características:**
- Java 8
- Estructura no estándar: `src/clases/` (en lugar de `src/main/java`)
- `WebContent/` como directorio web

**Dependencias principales:**
- JasperReports 3.6.1
- Spring 2.5.6
- ZXing (barcode/QR code)
- Gson

**Configuración Maven:**
- `source/target`: 1.8
- `sourceDirectory`: `src/clases` (equivalente a Deployment Assembly de Eclipse)
- `warSourceDirectory`: `WebContent`
- Output WAR: `SIPEM-SERVER/deployments/seceisset.war`

**Nota importante:** El proyecto tiene filtros personalizados en `web.xml` (`NoCacheFilter`, `StaticVersionFilter`) que se mantienen sin cambios.

## Manejo de Librerías Propias

### sipem.jar

La librería `sipem.jar` es compartida entre todos los proyectos. Se maneja como dependencia del sistema:

```xml
<dependency>
    <groupId>mx.gob.isset</groupId>
    <artifactId>sipem</artifactId>
    <version>1.0</version>
    <scope>system</scope>
    <systemPath>${project.basedir}/../SIPEM-SERVER/libs/sipem.jar</systemPath>
</dependency>
```

**Ubicación:** `SIPEM-SERVER/libs/sipem.jar`

**Origen:** Copiado desde `WebContent/WEB-INF/lib/sipem.jar` de uno de los proyectos.

## Configuración de Base de Datos

### DataSource Oracle

Los proyectos usan DataSource JNDI configurado en Tomcat:

**Eclipse:**
- Configuración en `server.xml` o `context.xml` del servidor Tomcat de Eclipse

**Docker:**
- Configuración en `docker/context.xml`
- Variables de entorno en `docker-compose.yml`:
  - `ORACLE_HOST`
  - `ORACLE_PORT`
  - `ORACLE_SID`
  - `ORACLE_USER`
  - `ORACLE_PASSWORD`

**Referencias en web.xml:**
- `sipem_auditoria_medica`: `jdbc/dbamedica`
- `trabajo_social_cem`: `jdbc/isset`
- `seceisset`: (verificar en web.xml del proyecto)

## Migración de Dependencias JAR → Maven

### Librerías Disponibles en Maven Central

La mayoría de las librerías están disponibles en Maven Central y se descargan automáticamente:

- JasperReports → `net.sf.jasperreports:jasperreports`
- Spring → `org.springframework:spring`
- Hibernate → `org.hibernate:hibernate3`
- Apache Commons → `commons-*`
- iText → `com.lowagie:itext`
- POI → `org.apache.poi:poi`
- Log4j → `log4j:log4j`

### Librerías que Requieren Atención Especial

1. **Oracle JDBC (`classes12.jar`, `ojdbc6.jar`)**
   - Se usa `com.oracle.database.jdbc:ojdbc6` de Maven Central
   - Si hay problemas, se puede mantener como dependencia del sistema

2. **SQL Server JDBC (`sqljdbc4.jar`)**
   - Se usa `com.microsoft.sqlserver:sqljdbc4`
   - Puede requerir instalación manual en repositorio local si no está disponible

3. **Librerías muy antiguas**
   - Algunas versiones muy antiguas pueden no estar en Maven Central
   - Se pueden mantener como dependencias del sistema o buscar alternativas

## Proceso de Build

### Flujo de Construcción

1. **Maven compila código Java**
   - Desde `src/clases/` o `src/main/java/`
   - Genera clases en `target/classes/`

2. **Maven empaqueta WAR**
   - Copia contenido de `WebContent/` o `src/main/webapp/`
   - Incluye clases compiladas en `WEB-INF/classes/`
   - Incluye dependencias en `WEB-INF/lib/`
   - Genera WAR en `SIPEM-SERVER/deployments/`

3. **Docker monta deployments/**
   - Tomcat detecta WARs nuevos automáticamente
   - Despliega aplicaciones en `http://localhost:8080/[nombre-proyecto]`

### Hot Reload

- **Código Java**: Requiere rebuild y redeploy
- **JSP/HTML/CSS/JS**: Puede requerir recarga del navegador o reinicio del contenedor
- **web.xml**: Requiere reinicio del contenedor

## Ventajas de la Migración

1. **Independencia de Eclipse**: Desarrollo posible con cualquier IDE o editor
2. **Build Reproducible**: Maven garantiza builds consistentes
3. **Gestión de Dependencias**: Maven maneja automáticamente las dependencias
4. **Docker**: Entorno aislado y reproducible
5. **Scripts Automatizados**: Build y deploy simplificados
6. **Sin Cambios Disruptivos**: Los proyectos permanecen en su lugar

## Solución de Problemas Comunes

### Error: "Cannot find symbol" en compilación

- Verifica que todas las dependencias estén en `pom.xml`
- Ejecuta `mvn dependency:resolve` para descargar dependencias
- Verifica que `sipem.jar` esté en `SIPEM-SERVER/libs/`

### Error: "ClassNotFoundException" en runtime

- Verifica que las dependencias estén en `WEB-INF/lib/` del WAR generado
- Revisa los logs de Tomcat para ver qué clase falta
- Verifica que `sipem.jar` esté incluido en el WAR

### Error: DataSource no encontrado

- Verifica que `docker/context.xml` esté montado correctamente
- Verifica variables de entorno en `docker-compose.yml`
- Revisa logs de Tomcat para errores de conexión

### WAR no se despliega automáticamente

- Verifica que el volumen esté montado correctamente
- Verifica permisos del directorio `deployments/`
- Revisa logs de Tomcat: `docker-compose logs -f`

## Próximos Pasos Recomendados

1. **Actualizar Dependencias**: Considerar actualizar librerías antiguas (JasperReports, Spring, etc.)
2. **Estandarizar Estructura**: Migrar proyectos con `WebContent/` a estructura Maven estándar (`src/main/webapp`)
3. **CI/CD**: Configurar pipeline de CI/CD para builds automáticos
4. **Testing**: Agregar tests unitarios e integración
5. **Documentación API**: Generar documentación de APIs si aplica

## Referencias

- [Maven War Plugin](https://maven.apache.org/plugins/maven-war-plugin/)
- [Docker Compose](https://docs.docker.com/compose/)
- [Apache Tomcat 9](https://tomcat.apache.org/tomcat-9.0-doc/)

