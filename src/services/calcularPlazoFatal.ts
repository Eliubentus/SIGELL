export interface FeriadoJudicial {
  fecha: string; // Formato 'YYYY-MM-DD'
  descripcion?: string;
  tipo?: 'Feriado Nacional' | 'Feriado Local' | 'Feria Judicial';
}

export interface ResultadoPlazoFatal {
  fechaNotificacion: string;
  diasPlazoLegal: number;
  diasInhabilesSaltados: string[];
  fechaVencimientoFatal: string; // ISO string para guardar en Supabase
  fechaLegible: string;          // Formato claro para mostrar en pantalla
}

/**
 * Convierte 'YYYY-MM-DD' a objeto Date local evitando desfases de zona horaria.
 */
function parsearFechaLocal(fechaStr: string): Date {
  const [anio, mes, dia] = fechaStr.split('T')[0].split('-').map(Number);
  return new Date(anio, mes - 1, dia, 0, 0, 0, 0);
}

/**
 * Formatea un Date a 'YYYY-MM-DD'.
 */
function formatearYYYYMMDD(fecha: Date): string {
  const anio = fecha.getFullYear();
  const mes = String(fecha.getMonth() + 1).padStart(2, '0');
  const dia = String(fecha.getDate()).padStart(2, '0');
  return `${anio}-${mes}-${dia}`;
}

/**
 * Verifica si una fecha es sábado, domingo o está registrada en calendario_judicial.
 */
function esDiaInhabil(fecha: Date, mapaFeriados: Set<string>): boolean {
  const diaSemana = fecha.getDay(); // 0 = Domingo, 6 = Sábado
  if (diaSemana === 0 || diaSemana === 6) return true;
  return mapaFeriados.has(formatearYYYYMMDD(fecha));
}

/**
 * Motor de cálculo de plazos fatales multijurisdiccionales (HU-03).
 * Descuenta fines de semana, feriados nacionales, locales y ferias judiciales,
 * y suma las horas de gracia en el día hábil siguiente al vencimiento del lapso.
 */
export function calcularPlazoFatal(params: {
  fechaNotificacion: string;
  diasPlazoLegal: number;
  calendarioJudicial: FeriadoJudicial[];
  horasGracia?: number;
  horaAperturaDespacho?: string; // Por defecto '08:30' en tribunales
}): ResultadoPlazoFatal {
  const {
    fechaNotificacion,
    diasPlazoLegal,
    calendarioJudicial,
    horasGracia = 2,
    horaAperturaDespacho = '08:30',
  } = params;

  const mapaFeriados = new Set(
    calendarioJudicial.map((f) => f.fecha.split('T')[0])
  );
  const diasInhabilesSaltados: string[] = [];

  const cursor = parsearFechaLocal(fechaNotificacion);
  let diasHabilesContados = 0;

  // 1. Contar los días hábiles del plazo legal
  while (diasHabilesContados < diasPlazoLegal) {
    cursor.setDate(cursor.getDate() + 1);

    if (esDiaInhabil(cursor, mapaFeriados)) {
      diasInhabilesSaltados.push(formatearYYYYMMDD(cursor));
    } else {
      diasHabilesContados++;
    }
  }

  // 2. Avanzar al siguiente día hábil para aplicar las horas de gracia
  do {
    cursor.setDate(cursor.getDate() + 1);
    if (esDiaInhabil(cursor, mapaFeriados)) {
      diasInhabilesSaltados.push(formatearYYYYMMDD(cursor));
    }
  } while (esDiaInhabil(cursor, mapaFeriados));

  // 3. Sumar las horas de gracia a la hora de apertura del tribunal (ej. 08:30 + 2h = 10:30)
  const [horaBase, minutoBase] = horaAperturaDespacho.split(':').map(Number);
  cursor.setHours(horaBase + horasGracia, minutoBase, 0, 0);

  const fechaLegible = `${formatearYYYYMMDD(cursor)} ${String(
    cursor.getHours()
  ).padStart(2, '0')}:${String(cursor.getMinutes()).padStart(2, '0')}`;

  return {
    fechaNotificacion: fechaNotificacion.split('T')[0],
    diasPlazoLegal,
    diasInhabilesSaltados,
    fechaVencimientoFatal: cursor.toISOString(),
    fechaLegible,
  };
}
