# Agenda 360 — Backend starter (30 nov – 4 dic 2026)

Esqueleto NestJS + MySQL listo para copiar. Usa solo las reglas ya decididas
(20 nov): tipo A (barberia/estetica/salon_unas), búsqueda por tipo,
recordatorio WhatsApp, cancelar/reprogramar con 2 días de límite,
Premium con 3 empleados.

## Pendientes (no decididos por Muse — marcar en `cierre-base-datos-27-nov.md`)

1. **Horario A/B** → afecta `GET /negocios/:id/disponibilidad` (marcado TODO en `negocios.service.ts`).
2. **Reporte día 1 (1/2/3)** → afecta `GET /negocios/:id/reportes/dia-1` (marcado TODO en `citas.controller.ts`).
3. **`empleado_id` NULL (A/B/C)** → afecta validación de duplicados en `POST /citas`.
4. **Privacidad Q6–Q7** → checkbox y campos `consentimiento_en`/`aviso_version` en `cliente`.

## Primeros pasos (lunes 30 nov)

1. Correr `../miercoles-25-ejecucion.sql` en una sola sesión de MySQL real y confirmar las pruebas (ver `../cierre-base-datos-27-nov.md`).
2. `npm install`
3. Configurar la conexión MySQL en `src/app.module.ts` (TypeORM, `synchronize: false` — las tablas ya las crea el SQL).
4. `npm run start:dev`

## Estructura

```
src/
  app.module.ts
  main.ts
  negocios/      GET /negocios, GET /negocios/:id, GET /negocios/:id/disponibilidad*
  servicios/     GET /negocios/:id/servicios
  citas/         POST /citas, GET /negocios/:id/citas, POST /citas/:id/cancelar, GET /negocios/:id/reportes/dia-1*
  recordatorios/ crea recordatorio whatsapp al confirmar cita
  suscripciones/ límite Premium 3 empleados
```

\* Pendiente de tu decisión (horario y reporte día 1).

## Ojo

- El SQL **no se ejecutó contra un MySQL real** aquí; la verificación fue en lógica.
- `empleado_id` en NULL: MySQL no bloquea duplicados con el índice único; hasta que marques A/B/C, la validación de duplicados en `POST /citas` queda como TODO comentado.
