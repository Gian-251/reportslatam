-- ============================================================
-- Schema NPS x LEA — Monitoria de Detratores
-- Tabelas: npslea_config (colunas), npslea_casos (dados), npslea_presence (online)
-- ============================================================

-- 1) Configuração de colunas (uma única linha com id 'cols')
CREATE TABLE IF NOT EXISTS npslea_config (
    id TEXT PRIMARY KEY,
    cols JSONB NOT NULL DEFAULT '[]'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2) Casos (linhas da planilha). `d` guarda todos os campos dinamicamente.
CREATE TABLE IF NOT EXISTS npslea_casos (
    id TEXT PRIMARY KEY,
    n INTEGER NOT NULL DEFAULT 0,
    d JSONB NOT NULL DEFAULT '{}'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 3) Presença (quem está online e em qual caso)
CREATE TABLE IF NOT EXISTS npslea_presence (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    nome TEXT NOT NULL DEFAULT '',
    avatar_url TEXT,
    caso_id TEXT,
    last_seen TIMESTAMPTZ DEFAULT now()
);

-- Migração: garante a coluna de avatar caso a tabela já exista
ALTER TABLE npslea_presence ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- Índices
CREATE INDEX IF NOT EXISTS idx_npslea_casos_n ON npslea_casos(n);
CREATE INDEX IF NOT EXISTS idx_npslea_presence_last_seen ON npslea_presence(last_seen);

-- ============================================================
-- Row Level Security
-- ============================================================
ALTER TABLE npslea_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE npslea_casos ENABLE ROW LEVEL SECURITY;
ALTER TABLE npslea_presence ENABLE ROW LEVEL SECURITY;

-- Privilégios para usuários autenticados
GRANT SELECT, INSERT, UPDATE, DELETE ON public.npslea_config TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.npslea_casos TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.npslea_presence TO authenticated;

-- Config e casos: compartilhados pela equipe autenticada
DROP POLICY IF EXISTS "npslea_config_autenticado" ON npslea_config;
CREATE POLICY "npslea_config_autenticado" ON npslea_config
    FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "npslea_casos_autenticado" ON npslea_casos;
CREATE POLICY "npslea_casos_autenticado" ON npslea_casos
    FOR ALL USING (auth.role() = 'authenticated') WITH CHECK (auth.role() = 'authenticated');

-- Presença: todos autenticados LEEM; cada um grava apenas a própria linha
DROP POLICY IF EXISTS "npslea_presence_sel" ON npslea_presence;
CREATE POLICY "npslea_presence_sel" ON npslea_presence
    FOR SELECT USING (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "npslea_presence_ins" ON npslea_presence;
CREATE POLICY "npslea_presence_ins" ON npslea_presence
    FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "npslea_presence_upd" ON npslea_presence;
CREATE POLICY "npslea_presence_upd" ON npslea_presence
    FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "npslea_presence_del" ON npslea_presence;
CREATE POLICY "npslea_presence_del" ON npslea_presence
    FOR DELETE USING (auth.uid() = user_id);

-- Config inicial (linha vazia de colunas)
INSERT INTO npslea_config (id, cols) VALUES ('cols', '[]'::jsonb)
ON CONFLICT (id) DO NOTHING;