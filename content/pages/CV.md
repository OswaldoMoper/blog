---
title: "CV — Oscar Oswaldo Moya Pérez"
description: "CV de Oscar Oswaldo Moya Pérez: ingeniero de software e infraestructura en Haskell, NixOS y PostgreSQL, con experiencia en desarrollo Android."
---

# Oscar Oswaldo Moya Pérez

**Ingeniero de software e infraestructura** · Querétaro, México ·
[oswaldomoyap@gmail.com](mailto:oswaldomoyap@gmail.com) ·
[linkedin.com/in/oswaldomoper](https://www.linkedin.com/in/oswaldomoper/) ·
[github.com/OswaldoMoper](https://github.com/OswaldoMoper) ·
[oswaldomoper.com](https://oswaldomoper.com)

<button type="button" class="btn btn-info no-print" onclick="window.print()">Descargar PDF</button>

## Perfil

Ingeniero de software e infraestructura con 4 años y medio en una plataforma web en producción: backend, autenticación,
bases de datos, despliegue y operación de servidores. Diseño la infraestructura para que un servidor se
reconstruya y se despliegue con un comando, y para que los fallos avisen antes de que los note un usuario.
Coordino el trabajo técnico de un equipo pequeño con planes que ya traen las decisiones tomadas.
Experiencia previa en desarrollo Android nativo con una app publicada.

## Experiencia

### Rdataa — XPS Oasis · remoto · mayo 2022 – actualidad

Plataforma científica con **3,005 usuarios registrados** y dos sitios en producción.

**Software Engineer y DevOps Developer** · sept. 2024 – actualidad

- Diseñé y opero la infraestructura de los dos servidores de producción y de un servidor de CI propio,
  declarada en NixOS: un servidor se reconstruye desde el repositorio en minutos, no en horas de pasos a mano.
- Construí un gate de despliegue que compila y prueba antes de desplegar, verifica que cada servicio quedó
  vivo y se detiene si una dependencia cambió sin declararse.
- Creé el monitoreo con avisos por correo: disponibilidad de cada sitio, DNS, respaldos, bases de datos y
  cambios inesperados en el sistema de archivos.
- Migré PostgreSQL de versión mayor, de esquema y de servidor con los datos de producción.
- Participé en la migración de la plataforma de Yesod a un backend Servant con una SPA en Reflex, sobre la
  misma base de datos: autenticación, sesiones, roles, verificación de correo y recuperación de contraseña
  con cola de envío; notificaciones push; pruebas de API, *golden* y end-to-end con Playwright.
- Llevé un motor de cálculo heredado en C++ a una compilación reproducible, con una prueba diferencial que
  lo compara celda por celda contra el código de referencia.
- Restablecí un servidor de producción que había perdido la red (~2.5 h, desde la consola del proveedor y
  con las generaciones de NixOS como respaldo) y dejé su configuración de red declarada.
- Cuando el registrador retuvo los dominios, preparé en 2 días el servicio en dominios nuevos detrás de
  Cloudflare y la vuelta a los originales con un cambio de una línea. El sitio volvió en cuanto se compraron
  y apuntaron los dominios nuevos, y quedó igual que antes el mismo día en que se liberaron los originales.
- Resolví vulnerabilidades y añadí comprobaciones que verifican en cada despliegue las reglas de seguridad
  de cada servidor.
- Escribo los planes de trabajo de dos desarrolladores del equipo, con las decisiones técnicas ya tomadas, y
  reviso sus cambios por pull request en GitHub.

**DevOps Engineer** · oct. 2023 – nov. 2024 · medio tiempo

- Participé ampliamente en la mudanza del sitio a un servidor nuevo (dic. 2023).
- Escribí [cattleServer](https://github.com/OswaldoMoper/cattleServer), un servicio de respaldos automáticos
  de PostgreSQL y archivos para varias aplicaciones, cada una con su propio horario.

**Full Stack Developer** · jul. 2023 – sept. 2024 · medio tiempo

- Mantenimiento, refactorización y nuevos endpoints REST del sitio en Haskell/Yesod con PostgreSQL;
  rediseño del módulo de correos.

**Junior Software Developer** · may. 2022 – jul. 2023 · medio tiempo

- Mejoras de interfaz y funcionalidad en el sitio Haskell/Yesod.

### Facultad de Ingeniería, UAQ · becario en proyecto de investigación (Android) · 2018 – 2019

- Participé ampliamente en el desarrollo en Java de **SIMOT**, una app de Google Play que mostraba en tiempo
  casi real dónde iban los camiones de transporte público de Querétaro, a partir de la ubicación que
  compartían los propios usuarios. **463 instalaciones en 30 días** (feb. 2019).
- Trabajé con Google Maps, un servidor remoto de la Facultad de Ingeniería que recibía y servía las
  ubicaciones, y Crashlytics para el seguimiento de fallos.
- Hice pruebas alfa y beta antes, durante y después de la publicación, con emulador y depuración en
  dispositivo físico en Android Studio. La app salió en medios locales de Querétaro.

## Proyectos

- **[NixosConfig](https://github.com/OswaldoMoper/NixosConfig)** — librería de módulos de NixOS para
  varios usuarios, máquinas y aplicaciones: despliegue con gate, PostgreSQL, monitoreo y alertas.
  Es la base de la infraestructura de producción de Rdataa.
- **[dashboardF1](https://github.com/OswaldoMoper/dashboardF1)** — dashboard de Fórmula 1 en vivo: backend
  Servant con REST y WebSockets, frontend Reflex, microservicio Python de telemetría y entorno Nix.
- **[blog](https://github.com/OswaldoMoper/blog)** — este sitio: generador estático propio en Haskell
  con Lucid, construido con Nix y desplegado con GitHub Actions.
- **[Análisis de datos de F1](https://github.com/OswaldoMoper/Mathematical_Data_Analysis)** — integración de
  más de 10 tablas, ingeniería de variables y modelos de regresión (R² = 0.97) para predecir posiciones.
- **[nixTalk](https://github.com/OswaldoMoper/nixTalk)** — charla sobre programación funcional con Yesod y
  Nix, presentada en el seminario de la Licenciatura en Matemáticas Aplicadas de la UAQ.

## Habilidades

- **Lenguajes**: Haskell, SQL, Nix, C++, Python, JavaScript/TypeScript, Java (Android), HTML/CSS, R.
- **Backend**: Yesod, Servant, APIs REST, WebSockets, autenticación y autorización.
- **Bases de datos**: PostgreSQL (diseño de esquema, migraciones, respaldos).
- **Infraestructura**: NixOS, flakes, deploy-rs, GitHub Actions, Linux, DNS, Cloudflare, Hetzner,
  fail2ban/SSH endurecido.
- **Calidad**: hspec, QuickCheck, pruebas golden, Playwright, pruebas diferenciales.
- **Coordinación**: planes de trabajo, pull requests y revisión de código en GitHub, documentación técnica.

## Educación

- **Licenciatura en Matemáticas Aplicadas** — Universidad Autónoma de Querétaro, 2017 – 2022. Titulado,
  con cédula profesional.
- **Diplomado en Ciencia Matemática de Datos** — Facultad de Ingeniería, UAQ, feb. – jun. 2024 (124 horas).
- Mentor voluntario del Programa de Mentoría de Pares, 2020 – 2022.
- XIV Congreso Internacional de Ingeniería (CONIIN 2018): participante en el concurso de arco catenario.
  CONIIN 2019: parte del equipo organizador.

## Idiomas

Español nativo · Inglés intermedio (B1–B2), lectura técnica fluida.
