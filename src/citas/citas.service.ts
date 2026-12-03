import { Injectable, BadRequestException } from '@nestjs/common';
import { CrearCitaDto } from './dto/crear-cita.dto';
import { RecordatoriosService } from '../recordatorios/recordatorios.service';

@Injectable()
export class CitasService {
  constructor(private readonly recordatorios: RecordatoriosService) {}

  async crear(dto: CrearCitaDto) {
    // Regla decidida: sin consentimiento no se crea cliente ni cita.
    // Al aceptar: guardar consentimiento_en = NOW() y aviso_version en `cliente`.
    if (dto.consentimiento !== true) {
      throw new BadRequestException('Se requiere consentimiento para crear la cita.');
    }

    const fecha = new Date(dto.fecha_hora);
    // Regla decidida (20 nov): cancelar/reprogramar con 2 días de límite.
    const cancelableHasta = new Date(fecha.getTime() - 2 * 24 * 60 * 60 * 1000);

    // TODO lunes 30 nov: insertar en `cliente` (con consentimiento_en/aviso_version)
    // y en `cita` con folio único A360-XXXX. El índice único uq_cita_slot
    // (negocio_id, empleado_id, fecha_hora) debe rechazar duplicados con error 1062.
    // OJO: con empleado_id NULL MySQL no bloquea — pendiente tu decisión A/B/C.
    // Si eliges B: validar duplicado aquí (negocio + fecha_hora) antes de insertar.

    const folio = 'A360-0001'; // TODO: generar folio único real.

    await this.recordatorios.crearParaCita(folio, dto.cliente_whatsapp);

    return {
      folio,
      fecha_hora: dto.fecha_hora,
      cancelable_hasta: cancelableHasta.toISOString(),
      estado: 'confirmada',
    };
  }

  listarPorNegocioFecha(negocioId: number, fecha: string) {
    // TODO: SELECT de `cita` por negocio_id y DATE(fecha_hora) = fecha (panel del negocio).
    return { negocio_id: negocioId, fecha, citas: [] };
  }

  cancelar(id: number) {
    // Regla decidida: solo si faltan ≥ 2 días (hoy <= cancelable_hasta).
    // TODO: leer la cita, verificar cancelable_hasta, actualizar estado.
    return { id, estado: 'cancelada' };
  }

  reporteDia1(negocioId: number, fecha: string) {
    // TODO pendiente: depende de tu elección 1/2/3.
    // Vistas listas en parches-decisiones-lunes.sql (bloque R):
    // reporte_1_citas_por_dia | reporte_2_ingresos_por_servicio | reporte_3_clientes_frecuentes
    return { negocio_id: negocioId, fecha, reporte: null, pendiente: 'elegir 1, 2 o 3' };
  }
}
