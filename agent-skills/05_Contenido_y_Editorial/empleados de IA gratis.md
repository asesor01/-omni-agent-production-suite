# 3 empleados de IA gratis para Claude Code

# Guía de instalación, comandos y prompts del vídeo

**Creado por Migue Baena IA**

En esta guía encontrarás todo lo necesario para instalar y probar los tres “empleados de IA” utilizados en el vídeo:

1. **LLM Council:** un consejo de cinco asesores para tomar mejores decisiones.
2. **/last30days:** un investigador que analiza conversaciones y fuentes recientes.
3. **gstack:** un equipo especializado en producto, diseño y desarrollo.

En el ejemplo del vídeo los utilizamos de forma encadenada:

**Decidir una oportunidad → investigar si el problema es real → construir un prototipo para validarla**

> **Importante:** estos empleados no son modelos de IA independientes ni trabajan completamente solos. Son skills: conjuntos de instrucciones, criterios y procesos que amplían la forma de trabajar de Claude Code.
> 

---

# Antes de empezar

## Qué necesitas

- **Claude Code**, desde la aplicación de escritorio o desde el terminal.
- Una cuenta de Claude compatible con Claude Code.
- **Git** instalado en el ordenador.
- Para **gstack**, también necesitas **Bun 1.0 o posterior**. En Windows, su repositorio indica además **Node.js** y recomienda utilizar Git Bash o WSL.

## Dónde pegar los comandos

La forma más sencilla es:

1. Abre la aplicación de escritorio de Claude.
2. Entra en la pestaña **Code**.
3. Abre una tarea o selecciona una carpeta de trabajo.
4. Pega el comando de instalación.
5. Revisa la acción solicitada y pulsa **Permitir** únicamente si coincide con el repositorio oficial enlazado en esta guía.
6. Cuando termine, inicia una conversación nueva o reinicia Claude Code para que detecte las skills.

> **Seguridad:** los tres proyectos son repositorios de terceros. Antes de instalar cualquier skill, comprueba el autor, la actividad reciente, los archivos incluidos y los permisos que solicita. No instales copias procedentes de enlaces distintos a los repositorios oficiales.
> 

---

# 01 — LLM Council

## Tu consejo de cinco asesores

LLM Council analiza una decisión desde cinco perspectivas:

- **El Contrario:** busca por qué podría fracasar.
- **Primeros Principios:** cuestiona si estás resolviendo el problema correcto.
- **El Expansionista:** busca oportunidades que quizá estás ignorando.
- **El Forastero:** analiza la idea sin el contexto ni los sesgos del equipo.
- **El Ejecutor:** convierte la decisión en el siguiente paso más práctico.

Después, las respuestas se anonimizan, se revisan entre sí y un presidente sintetiza los acuerdos, desacuerdos, puntos ciegos, recomendación final y plan de acción.

**Repositorio oficial:** tenfoldmarc/llm-council-skill

## Instalación

Pega este comando en Claude Code:

```bash
git clone https://github.com/tenfoldmarc/llm-council-skill ~/.claude/skills/llm-council
```

Cuando termine, abre una conversación nueva o reinicia Claude Code.

## Cómo activarlo

Puedes iniciar el consejo con cualquiera de estas expresiones:

```
Council this:
Run the council:
Pressure-test this:
Debate this:
```

## Prompt exacto utilizado en el vídeo

```
Council this: Queremos crear una herramienta para negocios que trabajan con citas, como clínicas, centros de estética o talleres. Estamos valorando dos opciones:

1. Un asistente que recupere las llamadas y mensajes que el negocio no consigue responder.

2. Una herramienta que reduzca las citas vacías contactando con una lista de espera cuando se produzca una cancelación.

Solo podemos desarrollar una primera versión durante los próximos 30 días. Analizad qué problema representa una oportunidad más clara, cuál sería más fácil de vender y qué riesgos o suposiciones podríamos estar pasando por alto. Indicad también qué deberíamos validar antes de construir nada y terminad con un veredicto y un plan de acción concreto.
```

## Qué ocurrió en nuestra prueba

El consejo terminó priorizando la opción de rellenar huecos para una primera versión de 30 días, pero detectó tres condiciones importantes:

- Comprobar que los negocios realmente utilizan o aceptarían una lista de espera.
- Mantener supervisión humana antes de contactar automáticamente con los clientes.
- Mostrar desde el primer día cuánto dinero se ha recuperado.

El resultado no debe tomarse como una validación definitiva. Su función es revelar argumentos, riesgos y preguntas que conviene comprobar antes de invertir tiempo o dinero.

## Plantilla para tus propias decisiones

```
Council this:

Contexto: [explica brevemente la situación].

Estamos valorando estas opciones:
1. [opción A]
2. [opción B]

Restricciones: [tiempo, presupuesto, equipo, conocimientos o recursos disponibles].

Analizad cuál representa una oportunidad más clara, cuál sería más fácil de ejecutar o vender, y qué riesgos o suposiciones podríamos estar pasando por alto. Indicad qué deberíamos validar antes de tomar la decisión y terminad con un veredicto y un plan de acción concreto.
```

## Cuándo utilizarlo

Úsalo para comparar oportunidades, precios, posicionamientos, contrataciones, productos o decisiones con varias respuestas posibles.

No merece la pena activarlo para preguntas factuales, resúmenes o tareas sencillas con una única respuesta correcta.

---

# 02 — /last30days

## Investigación basada en conversaciones recientes

/last30days busca señales recientes en fuentes como Reddit, Hacker News, GitHub, YouTube, X, TikTok, Polymarket y la web, dependiendo de las fuentes que tengas configuradas.

Su utilidad no es simplemente resumir artículos: intenta encontrar qué está comentando la gente, qué problemas se repiten, qué soluciones están probando y qué publicaciones han generado más interés.

**Repositorio oficial:** mvanhorn/last30days-skill

## Instalación recomendada actualmente

Ejecuta estos dos comandos, uno después del otro, dentro de Claude Code:

```
/plugin marketplace add mvanhorn/last30days-skill
/plugin install last30days
```

Esta es la vía que recomienda actualmente el repositorio y permite recibir actualizaciones con mayor facilidad.

## Instalación manual mostrada en el vídeo

En macOS, Linux o WSL también puedes utilizar:

```bash
git clone https://github.com/mvanhorn/last30days-skill.git
ln -s "$(pwd)/last30days-skill/skills/last30days" ~/.claude/skills/last30days
```

Después, reinicia Claude Code.

## Fuentes disponibles

Reddit, Hacker News, GitHub, Polymarket y algunas fuentes adicionales pueden funcionar sin configuración. Otras requieren herramientas, claves o sesiones externas:

- **YouTube:** puede requerir `yt-dlp`.
- **X:** puede requerir una sesión iniciada en el navegador o una clave compatible.
- **TikTok, Instagram, LinkedIn y otras redes:** pueden requerir servicios o claves adicionales.
- **Búsqueda web:** puede depender de una clave del proveedor configurado.

La primera vez que ejecutes la skill puede aparecer un asistente de configuración. No pasa nada si no activas todas las fuentes: el informe indicará cuáles se han utilizado y cuáles no estaban disponibles.

## Cómo activarlo

```
/last30days [tema que quieres investigar]
```

## Prompt exacto utilizado en el vídeo

```
/last30days Investiga qué están diciendo los propietarios y trabajadores de clínicas, centros de estética y otros negocios con cita previa sobre las cancelaciones de última hora, los clientes que no se presentan y los huecos vacíos.

Identifica las quejas más repetidas, cómo intentan cubrir actualmente esos huecos, qué falla en las soluciones que ya utilizan y si existen señales de que pagarían por automatizar una lista de espera.

Prioriza testimonios reales de los últimos 30 días, incluye los enlaces originales y separa claramente los datos encontrados de tus propias conclusiones. Responde en español.
```

## Cómo interpretar el resultado

No te quedes únicamente con el resumen. Antes de utilizar los hallazgos para tomar una decisión:

1. Revisa qué fuentes han estado realmente disponibles.
2. Abre las publicaciones originales.
3. Comprueba las fechas y el contexto.
4. Distingue entre testimonios individuales y patrones repetidos.
5. Trata cualquier cifra sin una fuente directa como una pista, no como un dato validado.

En nuestra prueba aparecieron señales claras de que las cancelaciones y los clientes que no se presentan generan pérdidas, pero también limitaciones en la cobertura de algunas plataformas. Por eso utilizamos la investigación para orientar la validación, no para sustituir conversaciones reales con negocios.

## Plantilla para investigar cualquier mercado

```
/last30days Investiga qué están diciendo [tipo de persona o comunidad] sobre [problema, producto o tendencia].

Identifica:
- Las quejas y necesidades más repetidas.
- Las soluciones que utilizan actualmente.
- Qué falla en esas soluciones.
- Qué alternativas recomiendan.
- Señales de intención de compra o disposición a pagar.

Prioriza testimonios reales de los últimos 30 días, incluye los enlaces originales y separa claramente los datos encontrados de tus propias conclusiones. Responde en español.
```

---

# 03 — gstack

## Un equipo de producto, diseño y desarrollo

gstack reúne procesos especializados para definir productos, revisar decisiones, diseñar interfaces, construir software, buscar errores y preparar entregas.

No son agentes independientes. Son skills que permiten activar distintos criterios de trabajo dentro de Claude Code sin tener que explicar el proceso completo en cada prompt.

**Repositorio oficial:** garrytan/gstack

## Requisitos adicionales

Antes de instalarlo, comprueba que tienes:

- Claude Code.
- Git.
- Bun 1.0 o posterior.
- En Windows, también Node.js y Git Bash o WSL.

## Instalación

```bash
git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack && cd ~/.claude/skills/gstack && ./setup
```

Cuando finalice, escribe `/` en Claude Code para comprobar que aparecen las nuevas skills.

Dependiendo de la configuración, algunos comandos pueden mostrarse con un prefijo, por ejemplo `/gstack-office-hours`, en lugar de `/office-hours`.

## Comandos útiles para empezar

| Comando | Para qué sirve |
| --- | --- |
| `/office-hours` | Analiza el problema y ayuda a definir qué producto merece la pena construir. |
| `/plan-ceo-review` | Cuestiona la estrategia, las prioridades y el alcance. |
| `/plan-eng-review` | Revisa la estructura técnica, los posibles fallos y las decisiones de implementación. |
| `/plan-design-review` | Revisa la interfaz y la experiencia del usuario antes de construir. |
| `/review` | Busca problemas en el trabajo realizado. |
| `/autoplan` | Coordina varias revisiones para generar un plan de construcción. |
| `/gstack-upgrade` | Actualiza gstack a la versión más reciente. |

No necesitas memorizar todos los comandos. Escribe `/` y selecciona la skill que corresponda al trabajo que quieras realizar.

## Prompt exacto utilizado en el vídeo

```
Usa gstack para planificar, diseñar, construir y probar este proyecto.

Crea un prototipo web interactivo en español llamado ReTurno, para clínicas y centros de estética que quieren cubrir automáticamente sus cancelaciones.

Debe mostrar la agenda del día, una cancelación a las 16:30 y una lista de espera con varios candidatos. Añade un botón “Simular cancelación” que active una secuencia visual: detectar el hueco, seleccionar al cliente más compatible, enviarle un WhatsApp, recibir su confirmación y convertir el hueco rojo en una cita confirmada.

Incluye métricas de ingresos recuperados, citas cubiertas y tiempo medio de respuesta. Utiliza un diseño SaaS premium y muy visual, con fondo marfil, verde esmeralda y coral. Hazlo responsive, sin backend, pruébalo y ábrelo en el navegador.
```

## Qué construimos

El resultado fue **ReTurno**, un prototipo interactivo que mostraba:

- La agenda del día.
- Un hueco cancelado a las 16:30.
- Una lista de espera con candidatos compatibles.
- La selección de Lucía con un 98 % de coincidencia.
- El envío y la confirmación simulada por WhatsApp.
- La recuperación de una cita valorada en 90 €.

Al pulsar **“Simular cancelación”**, la interfaz representaba visualmente todo el proceso hasta volver a ocupar el hueco.

> **Importante:** ReTurno era un prototipo sin backend. No estaba conectado a una agenda real, no analizaba clientes reales y no enviaba mensajes de WhatsApp. Su objetivo era convertir una idea en algo visual e interactivo que pudiera enseñarse a posibles usuarios antes de construir el producto completo.
> 

## Plantilla para crear tu propio prototipo

```
Usa gstack para planificar, diseñar, construir y probar este proyecto.

Crea un prototipo web interactivo en español llamado [nombre], dirigido a [público objetivo] y pensado para resolver [problema].

Debe mostrar [pantallas, información o estados principales]. Añade una interacción principal que permita [acción que demuestra el valor del producto] y representa visualmente todo el proceso desde [estado inicial] hasta [resultado final].

Incluye [métricas, filtros, tablas, paneles o funciones importantes]. Utiliza un diseño [estilo visual], con [colores o referencias]. Hazlo responsive, sin backend, pruébalo y ábrelo en el navegador.
```

---

# Flujo recomendado: cómo combinar los tres empleados

## Paso 1 — Decide

Utiliza **LLM Council** cuando tengas varias oportunidades y quieras descubrir argumentos, riesgos y supuestos que no estás viendo.

**Resultado esperado:** una opción priorizada y una lista de preguntas que todavía debes validar.

## Paso 2 — Investiga

Utiliza **/last30days** para buscar conversaciones recientes relacionadas con el problema elegido.

**Resultado esperado:** testimonios, patrones, soluciones actuales, objeciones y enlaces originales.

## Paso 3 — Construye algo que puedas enseñar

Utiliza **gstack** para convertir la hipótesis en un prototipo visual que puedas presentar a usuarios potenciales.

**Resultado esperado:** una demostración interactiva para conseguir feedback antes de desarrollar un producto real.

## Paso 4 — Valida fuera de la IA

Habla con personas que sufran el problema. Enséñales el prototipo y comprueba:

- Si el problema ocurre con suficiente frecuencia.
- Cómo lo resuelven actualmente.
- Cuánto les cuesta no resolverlo.
- Qué parte del prototipo les resulta realmente útil.
- Si estarían dispuestos a probarlo o pagar por él.

La IA puede acelerar la decisión, la investigación y la construcción. La validación final sigue dependiendo de usuarios reales.

---

# Problemas frecuentes

## La skill no aparece

- Reinicia Claude Code o abre una conversación nueva.
- Comprueba que la instalación terminó sin errores.
- Escribe `/` y busca el nombre de la skill.
- Para gstack, ejecuta de nuevo:

```bash
cd ~/.claude/skills/gstack && ./setup
```

## La carpeta ya existe

Probablemente la skill ya está instalada. No vuelvas a clonarla ni borres la carpeta sin revisar su contenido. Consulta la sección de actualización del repositorio oficial.

Para gstack puedes probar:

```
/gstack-upgrade
```

## /last30days no busca en todas las plataformas

Es normal. Algunas fuentes requieren autenticación, herramientas externas o claves adicionales. Revisa al principio del informe qué fuentes estaban activas.

## Claude solicita permisos

Lee cada acción antes de aceptarla. Comprueba que utiliza las direcciones oficiales de GitHub incluidas en esta guía y no autorices accesos que no entiendas o que no sean necesarios para la tarea.

---

# Preguntas frecuentes

## ¿Las tres skills son gratuitas?

Los repositorios son gratuitos y de código abierto. Sin embargo, necesitas acceso a Claude Code y su uso consume la cuota de tu plan. Algunas fuentes opcionales de /last30days también pueden requerir servicios o API de pago.

## ¿Son realmente empleados autónomos?

No en sentido literal. Es una forma sencilla de describir procesos especializados que ayudan a Claude a trabajar con roles, criterios y pasos ya definidos.

## ¿Puedo utilizar solo una?

Sí. Cada skill funciona por separado. Instala únicamente las que vayas a utilizar.

## ¿Puedo cambiar los prompts?

Sí. Los prompts del vídeo son ejemplos. Sustituye el sector, el problema, las restricciones, las funciones y el estilo visual por los de tu proyecto.

## ¿El resultado puede cambiar?

Sí. LLM Council puede llegar a conclusiones distintas si cambia el contexto. /last30days analiza una ventana temporal móvil y depende de las fuentes disponibles. gstack construirá resultados diferentes según el proyecto, el modelo y las instrucciones.

---

# Enlaces oficiales

- Claude Code
- LLM Council
- /last30days
- gstack
- Git
- Bun
- Node.js

---

Si este recurso te ha resultado útil, guarda la página para tener los comandos y las plantillas siempre a mano.