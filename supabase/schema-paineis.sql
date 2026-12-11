-- ============================================================
-- SCHEMA: Painéis por usuário (qualidade.html e radar.html)
-- Cada usuário salva suas próprias alterações de forma isolada.
-- Execute no SQL Editor do Supabase.
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- Tabela: painel_qualidade  (qualidade.html)
-- Armazena agentes e supervisores de cada usuário em JSONB.
-- ============================================================
CREATE TABLE IF NOT EXISTS painel_qualidade (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    month TEXT DEFAULT '',
    agents JSONB DEFAULT '[]'::jsonb,
    supervisors JSONB DEFAULT '[]'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- Tabela: radar_oportunidades  (radar.html)
-- Armazena todo o estado editável do radar em um único JSONB.
--   data = {
--     values: [ ... ],
--     sparklineSeries: { sparkNps, sparkTmo, sparkFcr, sparkQa },
--     offenders: [ { name, count, percentage } ],
--     investigations: [ [ ...8 campos ] ],
--     richText: { insights, opinion }
--   }
-- ============================================================
CREATE TABLE IF NOT EXISTS radar_oportunidades (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    data JSONB DEFAULT '{}'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- Row Level Security (obrigatório)
-- Cada usuário só vê/altera o próprio registro (user_id = auth.uid())
-- ============================================================
ALTER TABLE painel_qualidade ENABLE ROW LEVEL SECURITY;
ALTER TABLE radar_oportunidades ENABLE ROW LEVEL SECURITY;

CREATE POLICY "painel_qualidade_proprio" ON painel_qualidade
    FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "radar_oportunidades_proprio" ON radar_oportunidades
    FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- Índices
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_painel_qualidade_updated ON painel_qualidade(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_radar_oportunidades_updated ON radar_oportunidades(updated_at DESC);