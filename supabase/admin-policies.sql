-- ============================================================
-- POLÍTICAS RLS ADICIONAIS PARA ADMIN
-- Execute este script no SQL Editor do Supabase
-- Permite que usuários com cargo = 'admin' vejam/gerenciem todos os perfis e monitorias
-- ============================================================

-- Admin pode acessar TODOS os perfis (para a página admin.html)
CREATE POLICY "perfis_admin_todos" ON perfis
FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM perfis
        WHERE perfis.id = auth.uid()
        AND perfis.cargo = 'admin'
    )
);

-- Admin pode acessar TODAS as monitorias da tabela qualidade
CREATE POLICY "qualidade_admin_todos" ON qualidade
FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM perfis
        WHERE perfis.id = auth.uid()
        AND perfis.cargo = 'admin'
    )
);

-- Supervisor também pode ver todas as monitorias (opcional - descomente se quiser)
-- CREATE POLICY "qualidade_supervisor_todos" ON qualidade
-- FOR SELECT
-- USING (
--     EXISTS (
--         SELECT 1 FROM perfis
--         WHERE perfis.id = auth.uid()
--         AND perfis.cargo = 'supervisor'
--     )
-- );