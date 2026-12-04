-- ============================================================================
-- SIGELL - Datos Iniciales de Prueba y Feriados (SEED DATA)
-- ============================================================================

INSERT INTO jurisdicciones (id, nombre, pais, horas_gracia) VALUES
('11111111-1111-1111-1111-111111111111', 'Circunscripción Judicial Bolívar - Civil/Mercantil', 'Venezuela', 2),
('22222222-2222-2222-2222-222222222222', 'Circunscripción Judicial Área Metropolitana de Caracas', 'Venezuela', 2);

INSERT INTO calendario_judicial (jurisdiccion_id, fecha, descripcion, tipo) VALUES
('11111111-1111-1111-1111-111111111111', '2026-12-24', 'Receso Judicial Navideño', 'Feria Judicial'),
('11111111-1111-1111-1111-111111111111', '2026-12-25', 'Navidad', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2026-12-31', 'Feriado Fin de Año', 'Feriado Nacional'),
-- Feriados Nacionales 2027
('11111111-1111-1111-1111-111111111111', '2027-01-01', 'Año Nuevo', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-02-08', 'Lunes de Carnaval', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-02-09', 'Martes de Carnaval', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-03-25', 'Jueves Santo', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-03-26', 'Viernes Santo', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-04-19', 'Inicio del Proceso de Independencia', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-05-01', 'Día del Trabajador', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-06-24', 'Batalla de Carabobo', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-07-05', 'Día de la Independencia', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-07-24', 'Natalicio de Simón Bolívar', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-10-12', 'Día de la Resistencia Indígena', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-12-24', 'Nochebuena', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-12-25', 'Navidad', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2027-12-31', 'Fiesta de Fin de Año', 'Feriado Nacional');

INSERT INTO expedientes (id, numero_expediente, caratula, juzgado, jurisdiccion_id, abogado_responsable, estado_procesal, riesgo_procesal, fecha_inicio) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'EXP-2026-001', 'Inversiones Caroní C.A. vs. Corporación Industrial del Sur', 'Juzgado Primero de Primera Instancia Civil y Mercantil - Puerto Ordaz', '11111111-1111-1111-1111-111111111111', 'Dra. Soriannys Lugo', 'Activo', 'Probable', '2026-10-15');

INSERT INTO partes_procesales (expediente_id, nombre_razon_social, identificacion, rol) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Inversiones Caroní C.A.', 'J-30123456-7', 'Demandante'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Corporación Industrial del Sur C.A.', 'J-40987654-1', 'Demandado');

INSERT INTO pretensiones_economicas (expediente_id, dano_emergente, lucro_cesante, dano_moral, multas_punitivas, moneda) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 45000.00, 18500.00, 10000.00, 2500.00, 'USD');

INSERT INTO actuaciones_procesales (expediente_id, titulo, descripcion, fecha_notificacion, dias_plazo_legal, fecha_vencimiento_fatal, escrito_validado) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Admisión de Demanda y Citación', 'Auto de admisión notificado por boleta electrónica para contestación.', '2026-11-18 10:00:00-04', 5, '2026-11-26 10:30:00-04', FALSE);
