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
