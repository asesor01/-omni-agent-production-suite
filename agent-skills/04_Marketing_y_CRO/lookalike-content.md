---
name: lookalike-content
description: >
  Analiza un volcado de datos de publicaciones para encontrar patrones en lo que funciona, 
  crea un perfil de contenido ganador y genera 10 ideas de contenido que siguen esos patrones 
  usando investigaciÃ³n externa. Usa este skill cuando quieras encontrar patrones de contenido, 
  analizar quÃ© funciona en tu contenido, hacer ingenierÃ­a inversa de publicaciones exitosas, 
  encontrar ideas de contenido lookalike o generar ideas basadas en patrones probados. TambiÃ©n 
  se activa cuando mencionas "quÃ© funciona en mi contenido", "encontrar patrones", "contenido 
  lookalike", "ideas de contenido basadas en lo que funciona", "analizar mis publicaciones" 
  o "hacer ingenierÃ­a inversa de mi mejor contenido".
---

# Lookalike Content

## DescripciÃ³n general

Este skill toma un volcado de datos de publicaciones de cualquier plataforma, las analiza para encontrar patrones en lo que las hace exitosas, crea un perfil de contenido ganador y usa ese perfil para investigar y generar 10 ideas de contenido que siguen los mismos patrones.

Un skill, una ejecuciÃ³n, tres fases:

1. **Analizar** â€” leer el volcado de datos, encontrar patrones en estructura, temas, hooks, registro emocional, formato
2. **Perfilar** â€” crear un documento de ADN de contenido ganador
3. **Generar** â€” investigar temas en tendencia y producir 10 ideas que coincidan con los patrones ganadores

---

## Requisitos previos

### API Key

| Variable | PropÃ³sito |
|---|---|
| `PERPLEXITY_API_KEY` | InvestigaciÃ³n de temas en tendencia para la generaciÃ³n de ideas de contenido |

---

## Flujo de trabajo

### Paso 1: Obtener el volcado de datos

La persona sube archivos con sus publicaciones. Estos llegan en formatos desordenados â€” el skill se encarga de la conversiÃ³n. Formatos aceptados:

- Una carpeta de archivos HTML (ej. exportaciÃ³n de Substack)
- Una exportaciÃ³n CSV (de herramientas de analytics, plataformas de newsletter, etc.)
- Un archivo JSON (ej. exportaciÃ³n de datos de X)
- Un archivo markdown o de texto con publicaciones listadas
- MÃºltiples archivos subidos a la vez
- Texto pegado directamente

```
Sube tu volcado de datos de contenido. Puede ser:
  - Una carpeta de archivos HTML (exportaciÃ³n de Substack)
  - Una exportaciÃ³n CSV
  - Un archivo JSON (exportaciÃ³n de X)
  - Un archivo markdown o de texto
  - MÃºltiples archivos
  - O simplemente pega el contenido directamente

Â¿De quÃ© plataforma es este contenido?
  1. LinkedIn
  2. Substack / Newsletter
  3. X (Twitter)
  4. Blog
  5. Otra

Elige un nÃºmero:
```

Leer los archivos subidos desde `/mnt/user-data/uploads/` o donde la persona los proporcione.

---

### Paso 2: Obtener contexto de audiencia

Buscar en `./profiles/` archivos `.md` que contengan "profile" en el nombre.

**Si se encuentran perfiles de audiencia:**

```
EncontrÃ© estos perfiles de audiencia:
  1. [nombre-perfil-1.md]
  2. [nombre-perfil-2.md]

Â¿Uso alguno de estos como contexto de investigaciÃ³n o prefieres describir un espacio diferente?
  1. [nombre-perfil-1.md]
  2. [nombre-perfil-2.md]
  3. Prefiero describir el espacio yo mismo

Elige un nÃºmero:
```

Si elige un perfil, leerlo y extraer: la industria de la audiencia, el rol, los puntos de dolor y los temas con los que interactÃºan. Usar esto para guiar la investigaciÃ³n en la Fase 3.

Si elige "describir el espacio yo mismo", preguntar:

```
Â¿En quÃ© espacio o industria debo investigar ideas de contenido?
(ej. "Marketing B2B SaaS", "IA para desarrolladores", "crecimiento de startups")
```

**Si no se encuentran perfiles de audiencia:**

```
Â¿En quÃ© espacio o industria debo investigar ideas de contenido?
(ej. "Marketing B2B SaaS", "IA para desarrolladores", "crecimiento de startups")
```

---

### Paso 3: Convertir a Markdown limpio

Antes de analizar cualquier cosa, convertir los datos subidos en un solo archivo `.md` limpio. Esto normaliza todos los formatos para que la fase de anÃ¡lisis siempre lea la misma estructura.

```bash
mkdir -p ./data
```

Guardar en: `./data/[plataforma]_[AAAA-MM-DD].md`

Ejemplo: `./data/substack_2026-03-12.md`

**Reglas de conversiÃ³n por formato:**

**Archivos HTML (ej. exportaciÃ³n de Substack):**
- Leer cada archivo `.html`
- Eliminar todas las etiquetas HTML, conservar el contenido de texto
- Extraer el tÃ­tulo de las etiquetas `<title>` o `<h1>`
- Extraer la fecha de los metadatos, el nombre del archivo o el contenido si estÃ¡ disponible
- Extraer cualquier mÃ©trica de interacciÃ³n visible en la pÃ¡gina
- Convertir cada archivo en una entrada de publicaciÃ³n en el resultado

**Archivos CSV:**
- Analizar las columnas. Buscar columnas que contengan texto de la publicaciÃ³n, fecha y mÃ©tricas de interacciÃ³n
- Los nombres de columna varÃ­an â€” ser flexible (ej. "body", "content", "text" pueden ser el texto de la publicaciÃ³n; "likes", "reactions", "hearts" pueden ser interacciones)
- Cada fila se convierte en una entrada de publicaciÃ³n

**Archivos JSON (ej. exportaciÃ³n de X):**
- Analizar la estructura JSON
- Encontrar el array de publicaciones/tweets
- Extraer texto, fecha y mÃ©tricas de interacciÃ³n por publicaciÃ³n

**Archivos markdown o de texto:**
- Si ya estÃ¡n bien estructurados, usar tal cual
- Si estÃ¡n desordenados, dividir por separadores lÃ³gicos (encabezados, lÃ­neas horizontales, cortes claros)

**Texto pegado directamente:**
- Envolver en el formato estÃ¡ndar a continuaciÃ³n

**El archivo `.md` resultante debe seguir esta estructura exacta:**

```markdown
# Datos de contenido: [Plataforma]
## Publicaciones: [N]
## Rango de fechas: [mÃ¡s antigua] a [mÃ¡s reciente]
## Fuente: [DescripciÃ³n de lo que se subiÃ³]
## MÃ©tricas disponibles: [SÃ­/No]

---

## PublicaciÃ³n 1: [TÃ­tulo]
**Fecha:** [AAAA-MM-DD]
**MÃ©tricas:** [vistas: X, likes: X, comentarios: X â€” o "Sin mÃ©tricas disponibles"]

[Texto completo de la publicaciÃ³n, markdown limpio, sin etiquetas HTML]

---

## PublicaciÃ³n 2: [TÃ­tulo]
**Fecha:** [AAAA-MM-DD]
**MÃ©tricas:** [si estÃ¡n disponibles]

[Texto completo de la publicaciÃ³n]

---

[...repetir para todas las publicaciones]
```

**DespuÃ©s de la conversiÃ³n, indicar a la persona:**

```
[N] publicaciones convertidas en un archivo de datos limpio.

  Guardado en: ./data/[plataforma]_[fecha].md
  Rango de fechas: [mÃ¡s antigua] a [mÃ¡s reciente]
  MÃ©tricas encontradas: [SÃ­ â€” se ordenarÃ¡ por rendimiento / No â€” se analizarÃ¡n todas las publicaciones por igual]

Â¿Quieres revisar el archivo antes de que analice, o continÃºo?
```

Si la persona quiere revisar, mostrar las primeras 2-3 publicaciones para que confirme que no se perdiÃ³ nada.

---

## Fase 1: Analizar

### Paso 4: Analizar los datos limpios

Leer el archivo `.md` limpio desde `./data/`.

**Si existen mÃ©tricas:** Ordenar las publicaciones por la mÃ©trica de interacciÃ³n principal (impresiones para LinkedIn, vistas para Substack, vistas para X). Identificar el 30% superior como "publicaciones destacadas" y el 30% inferior como "publicaciones de bajo rendimiento". El 40% del medio es la lÃ­nea base.

**Si no existen mÃ©tricas:** Tratar todas las publicaciones por igual â€” analizar el conjunto completo buscando patrones recurrentes sin ranking de rendimiento.

**Patrones temÃ¡ticos:**
- Â¿QuÃ© temas aparecen de forma recurrente?
- Agrupar por tema (no por palabras clave exactas â€” "agentes de IA", "construir agentes de IA", "implementaciÃ³n de agentes de IA" son un solo tema)
- Â¿QuÃ© temas dominan entre las publicaciones destacadas vs. las de bajo rendimiento?

**Patrones estructurales:**
- Longitud promedio de publicaciÃ³n (corta <500 palabras, media 500-1000, larga 1000+)
- Â¿Las publicaciones destacadas usan listas, pasos numerados o prosa fluida?
- Â¿CuÃ¡ntas secciones/subtÃ­tulos tienen las publicaciones destacadas?
- Publicaciones de un solo punto vs. publicaciones de mÃºltiples puntos â€” Â¿cuÃ¡l rinde mejor?

**Patrones de hook:**
- Â¿CÃ³mo abren las publicaciones destacadas? (afirmaciÃ³n directa, pregunta, historia, dato, escena, declaraciÃ³n contraria al consenso)
- Â¿CuÃ¡l es la longitud promedio del hook?
- Â¿Los hooks se dirigen al lector directamente ("tÃº") o usan tercera persona?

**Patrones emocionales:**
- Â¿QuÃ© registro emocional domina? (frustraciÃ³n, aspiraciÃ³n, curiosidad, miedo, validaciÃ³n, urgencia)
- Â¿Las publicaciones destacadas reconocen el dolor antes de ofrecer soluciones?
- Encuadre positivo vs. encuadre negativo â€” Â¿cuÃ¡l rinde mejor?
- Mensajes de "permiso" ("estÃ¡ bien que...") vs. mensajes de "empuje" ("necesitas...")

**Patrones de formato:**
- Narrativo/basado en historias vs. tÃ¡ctico/how-to vs. opiniÃ³n/toma de posiciÃ³n vs. basado en datos
- Â¿Las publicaciones destacadas incluyen historias o ejemplos personales?
- Â¿Incluyen nÃºmeros especÃ­ficos, datos concretos o ejemplos con nombre?
- Â¿Incluyen citas de otras personas?

**Patrones de cierre:**
- Â¿CÃ³mo terminan las publicaciones destacadas? (CTA, pregunta, declaraciÃ³n directa, cierre emocional, resumen)
- Â¿QuÃ© tipo de CTA genera mÃ¡s interacciÃ³n en los comentarios?

**Nivel de especificidad:**
- Â¿Las publicaciones destacadas son reflexiones amplias de la industria o consejos tÃ¡cticos especÃ­ficos?
- Â¿Hacen referencia a herramientas, empresas o personas especÃ­ficas por nombre?

---

## Fase 2: Perfilar

### Paso 5: Crear el perfil de contenido ganador

Sintetizar el anÃ¡lisis en un documento de perfil estructurado.

**Guardar en:** `./profiles/winning-content-profile-[plataforma].md` y `.html`

Leer `references/winning-content-profile-template.md` para el formato exacto del resultado.

El perfil debe contener:

1. **Resumen** â€” un pÃ¡rrafo que resuma quÃ© hace que este contenido funcione
2. **Clusters temÃ¡ticos de mayor rendimiento** â€” lista ordenada de temas con evidencia
3. **ADN estructural** â€” cÃ³mo se ve estructuralmente la publicaciÃ³n ganadora tÃ­pica
4. **FÃ³rmula de hook** â€” los patrones de apertura que funcionan, con ejemplos de los datos
5. **Manual emocional** â€” quÃ© registro emocional resuena, con evidencia
6. **Formato que gana** â€” narrativo vs. tÃ¡ctico vs. opiniÃ³n vs. datos
7. **CalibraciÃ³n de especificidad** â€” quÃ© tan especÃ­fico o amplio debe ser el contenido
8. **Patrones de cierre** â€” cÃ³mo terminan las publicaciones ganadoras
9. **Lo que no funciona** â€” patrones de las publicaciones de bajo rendimiento (si hay mÃ©tricas) a evitar
10. **La fÃ³rmula ganadora** â€” un resumen conciso y verificable: "El contenido que funciona para esta audiencia es [formato] sobre [temas], abriendo con [estilo de hook], usando [registro emocional], a [longitud], con [nivel de especificidad]."

**Cada hallazgo debe hacer referencia a publicaciones especÃ­ficas de los datos como evidencia.** No hacer afirmaciones genÃ©ricas â€” seÃ±alar el contenido real que respalda el patrÃ³n.

DespuÃ©s de guardar el perfil, mostrar a la persona un resumen:

```
Perfil de contenido ganador creado.

Tu fÃ³rmula ganadora:
[El resumen de un pÃ¡rrafo de la secciÃ³n 10]

Hallazgos clave:
  - Tema: [tema principal]
  - Formato: [formato ganador]
  - Hook: [estilo de hook ganador]
  - EmociÃ³n: [registro dominante]
  - Longitud: [punto Ã³ptimo]

Guardado en: ./profiles/winning-content-profile-[plataforma].md

Investigando ideas de contenido que coincidan con estos patrones...
```

---

## Fase 3: Generar

### Paso 6: Investigar temas en tendencia

Usar Perplexity para encontrar temas en tendencia en el espacio del cliente que coincidan con los patrones ganadores.

**IMPORTANTE â€” usar exactamente este script. NO crear scripts nuevos:**

```bash
python scripts/perplexity_research.py --query "Â¿CuÃ¡les son los temas mÃ¡s discutidos y en tendencia en [espacio/industria] en este momento? EnfÃ³cate en temas que importan a [audiencia]. Â¿QuÃ© preguntas estÃ¡ haciendo la gente? Â¿QuÃ© debates estÃ¡n ocurriendo? Â¿QuÃ© nuevos desarrollos estÃ¡n generando conversaciÃ³n? Incluye ejemplos especÃ­ficos y fuentes."
```

Ejecutar una segunda consulta enfocada en los clusters temÃ¡ticos ganadores:

```bash
python scripts/perplexity_research.py --query "Â¿QuÃ© hay de nuevo y se estÃ¡ discutiendo sobre [cluster temÃ¡tico ganador principal] en [espacio/industria]? Â¿QuÃ© Ã¡ngulos no se han cubierto todavÃ­a? Â¿QuÃ© frustra o entusiasma a quienes trabajan en esto dÃ­a a dÃ­a? Incluye ejemplos especÃ­ficos."
```

---

### Paso 7: Filtrar a travÃ©s de los patrones ganadores

Tomar los resultados de la investigaciÃ³n y filtrarlos a travÃ©s del perfil de contenido ganador. Para cada tema potencial, preguntar:

- Â¿Coincide con alguno de los clusters temÃ¡ticos de mayor rendimiento?
- Â¿Se puede escribir en el formato ganador (narrativo, tÃ¡ctico, opiniÃ³n, datos)?
- Â¿Hay un hook natural que coincida con los patrones de hook ganadores?
- Â¿Conecta con el registro emocional que resuena?
- Â¿Se puede escribir con la longitud y el nivel de especificidad ganadores?

Descartar ideas que no cumplan al menos 3 de estos 5 criterios.

---

### Paso 8: Generar 10 ideas de contenido

Para cada una de las 10 mejores ideas, producir:

1. **TÃ­tulo** â€” un tÃ­tulo de trabajo para la pieza
2. **Tema** â€” de quÃ© trata en una oraciÃ³n
3. **Por quÃ© coincide** â€” quÃ© patrones ganadores sigue esta idea (referenciar el perfil)
4. **Ãngulo sugerido** â€” cÃ³mo abordarlo (la toma de posiciÃ³n o el encuadre especÃ­fico)
5. **Sugerencia de hook** â€” un borrador de lÃ­nea de apertura basado en la fÃ³rmula de hook ganadora
6. **Formato** â€” quÃ© formato usar (narrativo, how-to, opiniÃ³n, datos)
7. **Registro emocional** â€” quÃ© nota emocional tocar
8. **SeÃ±al de tendencia** â€” quÃ© de la investigaciÃ³n hace que esto sea oportuno

---

### Paso 9: Resultado

Guardar versiones en markdown y HTML:

```bash
mkdir -p ./content/content-ideas
```

**Nombres de archivo:**
- `./content/content-ideas/lookalike-ideas-AAAA-MM-DD-[plataforma].md`
- `./content/content-ideas/lookalike-ideas-AAAA-MM-DD-[plataforma].html`

Leer `references/html-lookalike-ideas-guide.md` para los requisitos de estilo del HTML.

**Formato del resultado en Markdown:**

```markdown
# Ideas de contenido lookalike â€” [Plataforma]
## Basado en: [N] publicaciones analizadas
## Espacio: [Industria/espacio usado para la investigaciÃ³n]
## Fecha: [Fecha de hoy]
## Perfil de contenido ganador: winning-content-profile-[plataforma].md

---

## La fÃ³rmula ganadora
[Resumen de un pÃ¡rrafo del perfil]

---

## Ideas de contenido

### 1. [TÃ­tulo]
**Tema:** [Una oraciÃ³n]
**Por quÃ© coincide:** [QuÃ© patrones del perfil sigue]
**Ãngulo:** [La toma de posiciÃ³n o el encuadre especÃ­fico]
**Hook:** "[Borrador de lÃ­nea de apertura]"
**Formato:** [Narrativo / How-to / OpiniÃ³n / Basado en datos]
**Registro emocional:** [ej. ValidaciÃ³n + curiosidad]
**SeÃ±al de tendencia:** [QuÃ© lo hace oportuno â€” de la investigaciÃ³n con Perplexity]

---

### 2. [TÃ­tulo]
[Misma estructura]

---

[Repetir para las 10 ideas]

---

## Resumen de ideas

| # | TÃ­tulo | Coincidencia de patrÃ³n | Formato | SeÃ±al de tendencia |
|---|---|---|---|---|
| 1 | [TÃ­tulo] | [PatrÃ³n clave] | [Formato] | [SeÃ±al] |
| 2 | [TÃ­tulo] | [PatrÃ³n clave] | [Formato] | [SeÃ±al] |
[... las 10]
```

Presentar ambos archivos y ofrecer siguientes pasos:

```
Listo. AquÃ­ tienes tus 10 ideas de contenido lookalike.

  Perfil de contenido ganador: ./profiles/winning-content-profile-[plataforma].md
  Ideas de contenido: ./content/content-ideas/lookalike-ideas-AAAA-MM-DD-[plataforma].md

Â¿QuÃ© quieres hacer?
  1. Convertir una de estas ideas en un talking point (alimenta el sistema de contenido)
  2. Generar mÃ¡s ideas
  3. Ajustar el perfil ganador y regenerar
  4. Listo por ahora
```

Si elige 1, dirigir al Talking Point Extractor con la idea seleccionada como entrada.

---

## Casos especiales

**Muy pocas publicaciones en el volcado de datos (menos de 10):** Ejecutar el anÃ¡lisis pero indicar que los patrones pueden no ser confiables. Reducir la confianza en los hallazgos del perfil.

**Todas las publicaciones tienen interacciÃ³n similar:** Si no hay diferenciaciÃ³n clara entre publicaciones destacadas y de bajo rendimiento, analizar todas por igual e indicar que no fue posible establecer un ranking basado en rendimiento.

**Formato del volcado de datos inesperado:** Si el archivo no se puede analizar correctamente, pedir a la persona que describa el formato: "Tengo problemas para procesar este archivo. Â¿Puedes indicarme quÃ© separa una publicaciÃ³n de otra? Â¿QuÃ© columna tiene el texto de la publicaciÃ³n? Â¿QuÃ© columna tiene los datos de interacciÃ³n?"

**Sin API key de Perplexity:** Omitir la fase de investigaciÃ³n. Generar ideas basadas Ãºnicamente en los patrones ganadores y el conocimiento de Claude. Indicar que las ideas pueden no reflejar las tendencias mÃ¡s actuales.

**El perfil de audiencia contradice los patrones de los datos:** Priorizar los datos. El perfil de contenido ganador se basa en lo que realmente funcionÃ³, que puede diferir de lo que el perfil de audiencia predecÃ­a. Indicar la discrepancia.

**La persona quiere ideas para una plataforma diferente a la analizada:** Los patrones ganadores (temas, emociÃ³n, formato) suelen transferirse entre plataformas. Indicar que los patrones estructurales (longitud, estilo de hook) pueden necesitar ajustes para la nueva plataforma.

---

## Estructura de archivos

```
lookalike-content/
â”œâ”€â”€ SKILL.md                              â† estÃ¡s aquÃ­
â”œâ”€â”€ scripts/
â”‚   â””â”€â”€ perplexity_research.py            â† para investigaciÃ³n de temas en tendencia
â””â”€â”€ references/
    â”œâ”€â”€ winning-content-profile-template.md  â† formato del perfil resultante
    â””â”€â”€ html-lookalike-ideas-guide.md        â† estilo HTML para el resultado de ideas
```

**Directorio de datos:** El skill crea `./data/` en la raÃ­z del proyecto para almacenar los archivos de datos de contenido convertidos. Son archivos intermedios â€” las versiones limpias en `.md` de cualquier formato desordenado que la persona subiÃ³.

```
./data/
â”œâ”€â”€ substack_2026-03-12.md    â† publicaciones de Substack limpias
â”œâ”€â”€ linkedin_2026-03-15.md    â† publicaciones de LinkedIn limpias
â””â”€â”€ x_2026-03-20.md           â† publicaciones de X limpias
```

**IMPORTANTE: Usar el script indicado arriba. NO crear scripts alternativos.**