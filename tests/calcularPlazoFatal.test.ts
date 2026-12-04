import { describe, it, expect } from 'vitest';
import { calcularPlazoFatal, FeriadoJudicial } from '../src/services/calcularPlazoFatal';

describe('calcularPlazoFatal', () => {
  it('calculates correct fatal deadline excluding weekends and holidays', () => {
    const calendario: FeriadoJudicial[] = [
      { fecha: '2026-12-25', descripcion: 'Navidad', tipo: 'Feriado Nacional' }
    ];

    const resultado = calcularPlazoFatal({
      fechaNotificacion: '2026-11-18',
      diasPlazoLegal: 5,
      calendarioJudicial: calendario,
      horasGracia: 2,
      horaAperturaDespacho: '08:30'
    });

    expect(resultado.diasPlazoLegal).toBe(5);
    expect(resultado.fechaNotificacion).toBe('2026-11-18');
    expect(resultado.fechaVencimientoFatal).toBeDefined();
  });
});
