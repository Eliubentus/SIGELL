-- ============================================================================
-- SIGELL - Esquema Relacional PostgreSQL (Supabase) - HU-01
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Jurisdicciones (Circunscripciones judiciales y horas de gracia)
CREATE TABLE jurisdicciones (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre VARCHAR(150) NOT NULL,
    pais VARCHAR(80) NOT NULL DEFAULT 'Venezuela',
    horas_gracia INTEGER NOT NULL DEFAULT 2,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Calendario Judicial (Días inhábiles, feriados y recesos por corte)
CREATE TABLE calendario_judicial (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    jurisdiccion_id UUID NOT NULL REFERENCES jurisdicciones(id) ON DELETE CASCADE,
    fecha DATE NOT NULL,
    descripcion VARCHAR(150) NOT NULL,
    tipo VARCHAR(50) NOT NULL CHECK (tipo IN ('Feriado Nacional', 'Feriado Local', 'Feria Judicial')),
    UNIQUE (jurisdiccion_id, fecha)
);

-- 3. Expedientes (Ficha maestra de cada litigio)
CREATE TABLE expedientes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    numero_expediente VARCHAR(50) UNIQUE NOT NULL,
    caratula VARCHAR(255) NOT NULL,
    juzgado VARCHAR(200) NOT NULL,
    jurisdiccion_id UUID NOT NULL REFERENCES jurisdicciones(id),
    abogado_responsable VARCHAR(150) NOT NULL,
    estado_procesal VARCHAR(50) NOT NULL DEFAULT 'Activo',
    riesgo_procesal VARCHAR(20) NOT NULL CHECK (riesgo_procesal IN ('Remota', 'Posible', 'Probable')),
    fecha_inicio DATE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Partes Procesales (Demandantes, demandados y terceros)
CREATE TABLE partes_procesales (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expediente_id UUID NOT NULL REFERENCES expedientes(id) ON DELETE CASCADE,
    nombre_razon_social VARCHAR(200) NOT NULL,
    identificacion VARCHAR(50) NOT NULL,
    rol VARCHAR(50) NOT NULL CHECK (rol IN ('Demandante', 'Demandado', 'Tercero'))
);

-- 5. Pretensiones Económicas (Desglose monetario de la demanda)
CREATE TABLE pretensiones_economicas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expediente_id UUID UNIQUE NOT NULL REFERENCES expedientes(id) ON DELETE CASCADE,
    dano_emergente NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    lucro_cesante NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    dano_moral NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    multas_punitivas NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    moneda VARCHAR(10) NOT NULL DEFAULT 'USD'
);

-- 6. Actuaciones Procesales (Línea de tiempo y control de plazos fatales)
CREATE TABLE actuaciones_procesales (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expediente_id UUID NOT NULL REFERENCES expedientes(id) ON DELETE CASCADE,
    titulo VARCHAR(200) NOT NULL,
    descripcion TEXT,
    fecha_notificacion TIMESTAMPTZ NOT NULL,
    dias_plazo_legal INTEGER NOT NULL DEFAULT 0,
    fecha_vencimiento_fatal TIMESTAMPTZ,
    escrito_validado BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Provisiones Contables (Reservas bajo norma NIC 37 / IFRS)
CREATE TABLE provisiones_contables (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expediente_id UUID NOT NULL REFERENCES expedientes(id) ON DELETE CASCADE,
    periodo_cierre DATE NOT NULL,
    capital_base NUMERIC(15, 2) NOT NULL,
    intereses_moratorios NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    riesgo_aplicado VARCHAR(20) NOT NULL CHECK (riesgo_aplicado IN ('Remota', 'Posible', 'Probable')),
    monto_provisionado NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    asiento_contable TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. Logs de IA y Control de Tokens (Auditoría HU-06 y Baremo)
CREATE TABLE logs_ia_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expediente_id UUID REFERENCES expedientes(id) ON DELETE SET NULL,
    modelo_ia VARCHAR(100) NOT NULL,
    resumen_ejecutivo TEXT NOT NULL,
    riesgo_sugerido VARCHAR(20) CHECK (riesgo_sugerido IN ('Remota', 'Posible', 'Probable')),
    tokens_entrada INTEGER NOT NULL DEFAULT 0,
    tokens_salida INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- DATOS INICIALES DE PRUEBA (SEED DATA)
-- ============================================================================

INSERT INTO jurisdicciones (id, nombre, pais, horas_gracia) VALUES
('11111111-1111-1111-1111-111111111111', 'Circunscripción Judicial Bolívar - Civil/Mercantil', 'Venezuela', 2),
('22222222-2222-2222-2222-222222222222', 'Circunscripción Judicial Área Metropolitana de Caracas', 'Venezuela', 2);

INSERT INTO calendario_judicial (jurisdiccion_id, fecha, descripcion, tipo) VALUES
('11111111-1111-1111-1111-111111111111', '2026-12-24', 'Receso Judicial Navideño', 'Feria Judicial'),
('11111111-1111-1111-1111-111111111111', '2026-12-25', 'Navidad', 'Feriado Nacional'),
('11111111-1111-1111-1111-111111111111', '2026-12-31', 'Feriado Fin de Año', 'Feriado Nacional');

INSERT INTO expedientes (id, numero_expediente, caratula, juzgado, jurisdiccion_id, abogado_responsable, estado_procesal, riesgo_procesal, fecha_inicio) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'EXP-2026-001', 'Inversiones Caroní C.A. vs. Corporación Industrial del Sur', 'Juzgado Primero de Primera Instancia Civil y Mercantil - Puerto Ordaz', '11111111-1111-1111-1111-111111111111', 'Dra. Soriannys Lugo', 'Activo', 'Probable', '2026-10-15');

INSERT INTO partes_procesales (expediente_id, nombre_razon_social, identificacion, rol) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Inversiones Caroní C.A.', 'J-30123456-7', 'Demandante'),
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Corporación Industrial del Sur C.A.', 'J-40987654-1', 'Demandado');

INSERT INTO pretensiones_economicas (expediente_id, dano_emergente, lucro_cesante, dano_moral, multas_punitivas, moneda) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 45000.00, 18500.00, 10000.00, 2500.00, 'USD');

INSERT INTO actuaciones_procesales (expediente_id, titulo, descripcion, fecha_notificacion, dias_plazo_legal, fecha_vencimiento_fatal, escrito_validado) VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Admisión de Demanda y Citación', 'Auto de admisión notificado por boleta electrónica para contestación.', '2026-11-18 10:00:00-04', 5, '2026-11-26 10:30:00-04', FALSE);