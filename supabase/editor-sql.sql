-- ============================================================
-- SQL EDITOR - Supabase: Tabela qualidade + Perfis com restrição de e-mail
-- Projeto: reportslatam | Qualidade LATAM
-- Domínios permitidos: @outsourcing-account.com, @konecta.com, @latam.com
-- ============================================================

-- 1) Extensão para UUID (geralmente já ativa no Supabase)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2) Tabela perfis (vinculada ao auth.users)
CREATE TABLE IF NOT EXISTS perfis (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    nome TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    cargo TEXT NOT NULL CHECK (cargo IN ('monitor', 'supervisor', 'admin')),
    criado_em TIMESTAMPTZ DEFAULT now()
);

-- Restrição: apenas e-mails dos domínios permitidos
ALTER TABLE perfis
ADD CONSTRAINT chk_email_dominio_permitido
CHECK (
    email ILIKE '%@outsourcing-account.com'
    OR email ILIKE '%@konecta.com'
    OR email ILIKE '%@latam.com'
);

-- 3) Tabela qualidade (conforme sua URL: /rest/v1/qualidade)
CREATE TABLE IF NOT EXISTS qualidade (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    monitor_id UUID REFERENCES perfis(id) ON DELETE CASCADE NOT NULL,
    atendente_nome TEXT NOT NULL,
    protocolo_atendimento TEXT UNIQUE NOT NULL,
    data_atendimento TIMESTAMPTZ NOT NULL,
    nota_final NUMERIC,
    status_qualidade TEXT NOT NULL CHECK (status_qualidade IN ('Conforme', 'Não Conforme', 'Ponto de Atenção')),
    criterios_avaliados JSONB,
    observacoes TEXT,
    criado_em TIMESTAMPTZ DEFAULT now()
);

-- 4) Row Level Security (RLS) em todas as tabelas
ALTER TABLE perfis ENABLE ROW LEVEL SECURITY;
ALTER TABLE qualidade ENABLE ROW LEVEL SECURITY;

-- 5) Políticas RLS: apenas usuários autenticados com e-mail nos domínios permitidos
-- perfis: leitura/escrita apenas para o próprio perfil (autenticado)
CREATE POLICY "perfis_autenticado_proprio" ON perfis
FOR ALL
USING (auth.uid() = id);

-- qualidade: monitor só acessa suas próprias monitorias
CREATE POLICY "qualidade_monitor_proprio" ON qualidade
FOR ALL
USING (auth.uid() = monitor_id);

-- qualidade: supervisor e admin veem tudo (opcional, descomente se quiser)
-- CREATE POLICY "qualidade_supervisor_admin_tudo" ON qualidade
-- FOR ALL
-- USING (
--     EXISTS (
--         SELECT 1 FROM perfis
--         WHERE perfis.id = auth.uid()
--         AND perfis.cargo IN ('supervisor', 'admin')
--     )
-- );

-- 6) Índices para performance
CREATE INDEX IF NOT EXISTS idx_qualidade_monitor_id ON qualidade(monitor_id);
CREATE INDEX IF NOT EXISTS idx_qualidade_criado_em ON qualidade(criado_em);
CREATE INDEX IF NOT EXISTS idx_qualidade_protocolo ON qualidade(protocolo_atendimento);
CREATE INDEX IF NOT EXISTS idx_perfis_email ON perfis(email);

-- ============================================================
-- COMO USAR:
-- 1. Acesse https://app.supabase.com > seu projeto > SQL Editor
-- 2. Cole este script e execute (RUN)
-- 3. Cadastre usuários em Authentication > Users com e-mails:
--    - exemplo@outsourcing-account.com
--    - exemplo@konecta.com
--    - exemplo@latam.com
-- 4. Após criar o usuário no Auth, insira o perfil na tabela perfis
--    com o mesmo UUID do auth.users.
-- ============================================================

-- Exemplo de inserção de perfil (substitua pelo UUID real do usuário):
-- INSERT INTO perfis (id, nome, email, cargo) VALUES
-- ('00000000-0000-0000-0000-000000000001', 'João Silva', 'joao@konecta.com', 'monitor'),
-- ('00000000-0000-0000-0000-000000000002', 'Maria Souza', 'maria@latam.com', 'supervisor'),
-- ('00000000-0000-0000-0000-000000000003', 'Admin LATAM', 'admin@outsourcing-account.com', 'admin');

-- ============================================================
-- AVISO DE SEGURANÇA:
-- Nunca use a sb_secret_... (service_role) no frontend.
-- Use apenas a sb_publishable_... (ANON_KEY) no config.js.
-- ============================================================