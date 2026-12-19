# EF 30627 — Programación Avanzada de Base de Datos
## Evaluación Final — Caso: Gestión de clientes, productos y operaciones en SQL Server

---

## 1. Integrantes

| N° | Nombre completo | Rol / Participación |
|----|-----------------|---------------------|
| 1 | [Victor Daniel Aguilar de la cruz] | Código: scripts de backup, restauración y contingencia |
| 2 | [Jhoel Leandro Henostroza Minaya] | Pruebas, diagnóstico de riesgos y validación y repositorio GitHub |
| 3 | [Espinoza Arenas erick Joseph] | Documentación, README, video|

---

## 2. Descripción

Una organización necesita administrar sus **clientes, productos y operaciones** mediante una base de datos Microsoft SQL Server. La base `CasoPractico_PA4` es crítica para la operación diaria. Se diseñó e implementó una estrategia integral de **copias de seguridad, modo de recuperación, simulación de contingencia, restauración y validación**, garantizando la continuidad de la información ante riesgos de hardware, software, errores de datos, virus o desastres.

---

## 3. Objetivo

Garantizar la administración, seguridad, respaldo y recuperación verificable de la base de datos organizacional mediante una solución SQL Server que demuestre:

- Identificación de riesgos operativos.
- Diseño de una estrategia de copias de seguridad adecuada.
- Selección y justificación del modo de recuperación.
- Ejecución y verificación de un proceso de restauración reproducible.
- Integración de controles de acceso, objetos del servidor, transacciones y consultas.

---

## 4. Desarrollo

### 4.1 Diagnóstico integral y riesgos organizacionales (Actividad 1)

**Información que necesita protección:**
- Datos maestros de clientes y productos.
- Registro histórico de operaciones (pedidos/ventas).
- Consistencia de relaciones (FK entre operaciones y clientes/productos).

**Riesgos identificados según el sílabo:**

| Riesgo | Descripción | Impacto | Mitigación |
|--------|-------------|---------|------------|
| Hardware | Fallo de disco o servidor | Pérdida total de datos | Backups FULL + DIFF + LOG en disco externo |
| Software | Corrupción de la BD o error de SQL Server | Inconsistencia | `DBCC CHECKDB` periódico + restauración desde backups |
| DELETE/UPDATE incorrecto | Borrado o modificación accidental | Pérdida parcial de datos | Restauración a punto en el tiempo con LOG (modo FULL) |
| Virus / ransomware | Cifrado o destrucción de archivos | Pérdida total | Copias offline + modo FULL + restauración verificada |
| Desastre | Incendio, inundación, fallo eléctrico | Pérdida del sitio | Copias en ubicación externa (nube/otra sede) |

**Mapa de componentes SQL Server utilizados:**

| Componente | Uso en la solución |
|------------|-------------------|
| Modelo físico | Tablas `Clientes`, `Productos`, `Operaciones` con PK y FK |
| Consultas SQL | `SELECT`, `COUNT`, `SUM` para validación de datos |
| Backups | `BACKUP DATABASE` (FULL, DIFFERENTIAL) y `BACKUP LOG` |
| Modo de recuperación | `ALTER DATABASE ... SET RECOVERY FULL` |
| Restauración | `RESTORE DATABASE` con `NORECOVERY` y `RECOVERY` |
| Validación | `DBCC CHECKDB` y consultas de conteo/suma |
| Seguridad | Restricción de permisos de backup y restauración (db_backupoperator, sysadmin) |

---

### 4.2 Estrategia de copias de seguridad (Actividad 2)

**¿Qué se respalda?**
La base de datos completa `CasoPractico_PA4` (tablas `Clientes`, `Productos`, `Operaciones` y la tabla de prueba de contingencia).

**¿Qué tipo de copia se utiliza y por qué?**

| Tipo de copia | Cuándo se ejecuta | Propósito |
|---------------|-------------------|-----------|
| **FULL** | Línea base (inicio) | Copia completa de la base; punto de partida de la cadena de restauración |
| **DIFFERENTIAL** | Después de cambios de datos | Captura solo los cambios desde la última FULL; reduce tiempo de restauración |
| **LOG** | Después de operaciones críticas | Captura transacciones para recuperación a punto en el tiempo (modo FULL) |

**¿Por qué responde a los riesgos identificados?**
- La FULL cubre pérdida total por hardware/desastre.
- La DIFF acelera la recuperación sin restaurar todos los logs.
- El LOG permite recuperar hasta el último instante antes de un DELETE/UPDATE incorrecto.
- La combinación FULL + DIFF + LOG es la estrategia recomendada para operaciones críticas.

**Evidencias de implementación:**
- Script `01_solucion_integral.sql` (sección de backups).
- Captura `prueba8_backups.png` (historial de backups en `msdb.dbo.backupset`).

---

### 4.3 Selección del modo de recuperación (Actividad 3)

**Cuadro comparativo:**

| Característica | Completa (FULL) | Registro masivo (BULK_LOGGED) | Sencilla (SIMPLE) |
|----------------|-----------------|-------------------------------|-------------------|
| Backup de registros (LOG) | Sí | Sí (limitado) | No |
| Recuperación a punto en el tiempo | Sí | Parcial (operaciones bulk no registradas) | No |
| Pérdida de datos posible | Mínima | Media | Hasta el último backup |
| Complejidad administrativa | Alta | Media | Baja |
| Crecimiento del log | Controlado con backups LOG | Medio | Se trunca automáticamente |
| Adecuado para el caso | **Sí** | No recomendado | No recomendado |

**Decisión:** **Modo de recuperación COMPLETA (FULL).**

**Justificación:** La organización no puede permitirse pérdida de datos en operaciones; se requiere recuperación a un punto en el tiempo y se cuenta con backups LOG periódicos. El modo FULL permite restaurar hasta el instante previo a un incidente.

**Evidencia de configuración:**
- Script `01_solucion_integral.sql`: `ALTER DATABASE [CasoPractico_PA4] SET RECOVERY FULL;`
- Captura `prueba1_modo_full.png`: `recovery_model_desc = FULL`.

---

### 4.4 Contingencia simulada, restauración y verificación (Actividad 4)

**Incidente simulado:** borrado accidental de los registros `ITEM-03` e `ITEM-04` de la tabla `Contingencia_Prueba_PA4`.

**Estado antes de la contingencia:**
- 4 registros, suma de montos = 796.00

**Estado después del incidente:**
- 2 registros, suma de montos = 390.50

**Procedimiento de restauración:**
1. `RESTORE DATABASE` desde `CasoPractico_PA4_FULL_PreContingencia.bak` con `NORECOVERY`.
2. `RESTORE LOG` desde `CasoPractico_PA4_LOG_PreContingencia.trn` con `RECOVERY`.
3. `ALTER DATABASE ... SET MULTI_USER`.

**Estado final recuperado:**
- 4 registros, suma de montos = 796.00
- `ITEM-03` e `ITEM-04` reaparecen.
- `DBCC CHECKDB` sin errores.
- Modo de recuperación: FULL.

**Consultas de validación:** ver `02_validacion.sql` y capturas en `/evidencias`.

---

## 5. Solución propuesta

| Archivo | Contenido |
|---------|-----------|
| `01_solucion_integral.sql` | Script único: crea la base, tablas, datos, configura modo FULL, ejecuta backups (FULL, DIFF, LOG), simula contingencia, restaura y valida. |
| `02_validacion.sql` | 8 consultas de validación (modo, integridad, conteos, contingencia, historial de backups). |
| `evidencias/` | Capturas de pantalla de cada prueba y de los estados antes/durante/después de la contingencia. |

**Objetos SQL Server creados:**
- Base de datos `CasoPractico_PA4`.
- Tablas `Clientes`, `Productos`, `Operaciones` (con PK y FK).
- Tabla `Contingencia_Prueba_PA4` (para simulación).
- Backups en `C:\SQLBackups\`.

---

## 6. Cómo ejecutar o revisar el proyecto

**Condiciones necesarias:**
- Microsoft SQL Server (cualquier edición) con SSMS.
- Carpeta `C:\SQLBackups` creada en el servidor (o cambiar la ruta en el script).
- Permisos de `sysadmin` o `db_backupoperator` para ejecutar backups y restauración.

**Orden de ejecución:**
1. Abrir SSMS y conectarse al servidor.
2. Ejecutar `01_solucion_integral.sql` completo (Ctrl+A → F5).
3. Ejecutar `02_validacion.sql` consulta por consulta (seleccionar cada una y F5).
4. Tomar capturas de cada resultado y compararlas con las de `/evidencias`.
5. Revisar este README y el video de exposición.

**Nota:** Si la base ya existe, el script usa `IF DB_ID(...) IS NULL` para no fallar. Si se ejecuta de nuevo, los backups se sobrescriben con `INIT`.

---

## 7. Evidencias

### 7.1 Capturas de validación

| Archivo | Qué muestra |
|---------|-------------|
| `prueba1_modo_full.png` | Modo de recuperación FULL |
| `prueba2_checkdb.png` | `DBCC CHECKDB` sin errores |
| `prueba3_clientes.png` | 3 clientes |
| `prueba4_productos.png` | 3 productos |
| `prueba5_operaciones.png` | 4 operaciones |
| `prueba6_contingencia.png` | 4 registros, suma 796.00 |
| `prueba7_items.png` | ITEM-03 e ITEM-04 recuperados |
| `prueba8_backups.png` | Historial de backups (FULL, DIFF, LOG) |

### 7.2 Capturas de contingencia y restauración

| Archivo | Qué muestra |
|---------|-------------|
| `evidencia_antes_contingencia.png` | Estado antes: 4 registros, 796.00 |
| `evidencia_despues_incidente.png` | Estado después del DELETE: 2 registros, 390.50 |
| `evidencia_despues_restauracion.png` | Estado final recuperado: 4 registros, 796.00 |

> Si alguna captura no está en el repositorio, agrégala en `/evidencias` con el nombre indicado.

### 7.3 Diagrama del modelo físico

*(Opcional: agregar imagen del diagrama de tablas Clientes, Productos, Operaciones con sus relaciones FK. Puedes generarlo desde SSMS → Database Diagrams).*

---

## 8. Conclusiones

1. La estrategia **FULL + DIFFERENTIAL + LOG** con modo de recuperación **COMPLETA** permite recuperar la base a un punto en el tiempo, reduciendo al mínimo el riesgo de pérdida de datos.
2. La simulación de contingencia (DELETE accidental) demostró que la restauración recupera los datos exactamente al estado previo al incidente.
3. La validación con `DBCC CHECKDB` y consultas de conteo/suma confirma la integridad de los datos recuperados.
4. La integración de contenidos de las sesiones 1–13 (modelo, restricciones, consultas, seguridad) aportó consistencia al modelo y a la validación.
5. El riesgo de pérdida de datos se reduce al mínimo mediante backups periódicos, modo FULL y restauración verificada.

---

## 9. Video de exposición

Video público de YouTube: [ https://youtu.be/CLkm8MqhZMk?si=VzThBXtILDtljJhd ]

