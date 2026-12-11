-- ============================================================
-- SEED: Cadastro de monitores/gestores para a plataforma de qualidade
-- ============================================================
-- Execute este script no SQL Editor do Supabase após rodar schema.sql
-- Substitua os e-mails e senhas pelos reais de cada monitor.

-- 1) Insere os usuários no auth.users (via função do Supabase Auth)
-- Observação: no Supabase, você pode criar usuários pelo painel (Authentication > Users)
-- ou via API. Abaixo está um exemplo de como ficariam os perfis após o cadastro.

-- 2) Insere os perfis na tabela perfis (vinculados ao auth.users pelo id UUID)
-- Você precisa obter o 'id' do usuário criado no auth.users e colocar abaixo.

INSERT INTO perfis (id, nome, cargo, criado_em) VALUES
-- Exemplo: MONITOR 1
-- ('00000000-0000-0000-0000-000000000001', 'João da Silva', 'monitor', now()),
-- Exemplo: SUPERVISOR 1
-- ('00000000-0000-0000-0000-000000000002', 'Maria Souza', 'supervisor', now()),
-- Exemplo: ADMIN
-- ('00000000-0000-0000-0000-000000000003', 'Administrador LATAM', 'admin', now())
ON CONFLICT (id) DO NOTHING;

-- Instruções rápidas:
-- 1. Acesse o painel Supabase > Authentication > Users
-- 2. Cadastre cada monitor com seu e-mail e senha
-- 3. Copie o UUID gerado para cada usuário
-- 4. Substitua os UUIDs acima nos INSERTs de perfis
-- 5. Execute este script para vincular o perfil ao cargo (monitor/supervisor/admin)