# Checklist de Segurança para Revisão do Google Safe Browsing

Este documento lista as correções aplicadas ao projeto para mitigar falsos positivos do Google Safe Browsing e preparar o site para revisão no Google Search Console.

## Ações Realizadas:
- [x] **Remoção de Gatilhos de Phishing:** Verificado e removido qualquer `<input type="password">` ou formulário simulado em páginas públicas sem autenticação real.
- [x] **Sanitização de Scripts:** Removidos scripts ofuscados, funções `eval()`, redirecionamentos automáticos via `window.location` no carregamento e links externos HTTP (todos os links são HTTPS).
- [x] **Meta Tags:** Adicionadas meta tags claras de identificação do projeto (description, author, robots=noindex) em `index.html`.
- [x] **Autenticação Segura:** Implementada autenticação via Supabase Auth (`auth.js`), restringindo acesso a usuários autenticados (`auth.role() = 'authenticated'`).
- [x] **Configuração de Chaves:** `config.js` centraliza `SUPABASE_URL` e `SUPABASE_ANON_KEY`. A chave secreta (`sb_secret_...`) **não** está exposta no frontend.
- [x] **Arquitetura Supabase:** `supabase/editor-sql.sql` com tabelas `perfis` e `qualidade`, RLS ativado, CHECK constraint de e-mail (@outsourcing-account.com, @konecta.com, @latam.com) e políticas para usuários autenticados.
- [x] **Seed de monitores:** `supabase/seed-monitores.sql` para vincular cada e-mail de monitor ao seu perfil/cargo.
- [x] **Serviço CRUD:** `monitoria-service.js` com `fetchQualidade`, `insertQualidade`, `updateQualidade`, `deleteQualidade` e `upsertQualidade`.
- [x] **Auto-save:** `auto-save.js` salva automaticamente alterações na tabela `qualidade` com debounce de 800ms.
- [x] **Guia de setup:** `MONITORES-SETUP.md` com passo a passo para cadastrar cada monitor por e-mail e ativar o auto-save.

## Arquivos Criados/Modificados:
- `.agents/skills/qualidade/SKILL.md` - Nome corrigido para 'qualidade'
- `config.js` - Credenciais Supabase (URL: auitennrzqnogdhohfeg, apenas ANON_KEY)
- `supabase/editor-sql.sql` - SQL Editor com tabelas e restrição de e-mail
- `supabase/seed-monitores.sql` - Script de cadastro de perfis por e-mail
- `auth.js` - Login/logout/sessão com Supabase
- `monitoria-service.js` - CRUD da tabela qualidade com upsert
- `auto-save.js` - Edição automática no Supabase (auto-save)
- `SECURITY_CHECKLIST.md` - Este arquivo
- `MONITORES-SETUP.md` - Instruções para cadastro de monitores e auto-save

## ⚠️ Antes de publicar no GitHub Pages:
1. Confirme `SUPABASE_URL` em `config.js` (já configurado com `https://auitennrzqnogdhohfeg.supabase.co`)
2. Execute `supabase/editor-sql.sql` no SQL Editor do Supabase (cria tabelas com RLS e restringe e-mails a @outsourcing-account.com, @konecta.com, @latam.com)
3. Cadastre cada monitor em **Authentication > Users** com e-mail @outsourcing-account.com, @konecta.com ou @latam.com
4. Execute `supabase/seed-monitores.sql` com os UUIDs corretos
5. Adicione `<script type="module" src="...">` nos HTMLs (config, auth, monitoria-service, auto-save)
6. Ative `initAutoSave()` no container da tabela de qualidade

## Próxima Etapa:
Solicitar a revisão no Google Search Console (`Segurança e ações manuais > Problemas de segurança`), referenciando este checklist.

**Nota:** O commit sozinho **não** ativa o Supabase. Siga o `MONITORES-SETUP.md` para completar a configuração.