# 📋 Configuração de Monitores — Supabase + GitHub Pages

Este guia explica como cadastrar **cada monitor com seu próprio e-mail** e fazer o Supabase funcionar no projeto, com **edição automática (auto-save)** na tabela `qualidade`.

---

## 🔗 Sua URL do Supabase

```
https://auitennrzqnogdhohfeg.supabase.co/rest/v1/qualidade
```

- Projeto: `auitennrzqnogdhohfeg`
- Tabela: `qualidade`

---

## Passo 1: Verifique o `config.js`

O arquivo `config.js` já está preenchido com sua URL e ANON_KEY:

```js
export const SUPABASE_URL = 'https://auitennrzqnogdhohfeg.supabase.co';
export const SUPABASE_ANON_KEY = 'sb_publishable_csda8oz2Hl1h4tFqovUTpw_tULE2yXr';
```

⚠️ **Não use** a chave secreta (`sb_secret_...`) no frontend. Ela é secreta e não deve ir no GitHub Pages.

---

## Passo 2: Execute o SQL Editor no Supabase

1. Acesse o painel do Supabase: `https://app.supabase.com`
2. Vá ao seu projeto > **SQL Editor**
3. Cole o conteúdo de `supabase/editor-sql.sql` e execute (RUN)
4. Isso cria as tabelas `perfis` e `qualidade` com **RLS ativado** e restrição de e-mail

> O script `editor-sql.sql` aceita **apenas** e-mails com domínios:
> - `@outsourcing-account.com`
> - `@konecta.com`
> - `@latam.com`

---

## Passo 3: Cadastre cada monitor com seu e-mail

Para cada monitor/gestor:

1. No painel Supabase, vá em **Authentication > Users**
2. Clique em **Add user**
3. Preencha:
   - **Email:** o e-mail do monitor (ex: `joao@konecta.com`)
   - **Password:** defina uma senha temporária
   - Confirme o e-mail (ou marque "Auto Confirm User")
4. Anote o **UUID** (id) gerado para esse usuário

✅ **Domínios aceitos:** `@outsourcing-account.com`, `@konecta.com`, `@latam.com`

---

## Passo 4: Vincule o perfil ao cargo

No **SQL Editor**, execute o `supabase/seed-monitores.sql` após editar os UUIDs:

```sql
INSERT INTO perfis (id, nome, email, cargo, criado_em) VALUES
('UUID_DO_USUARIO_1', 'João da Silva', 'joao@konecta.com', 'monitor', now()),
('UUID_DO_USUARIO_2', 'Maria Souza', 'maria@latam.com', 'supervisor', now()),
('UUID_DO_USUARIO_3', 'Admin LATAM', 'admin@outsourcing-account.com', 'admin', now());
```

Cargos válidos: `monitor`, `supervisor`, `admin`.

---

## Passo 5: Conecte os scripts nos arquivos HTML

Em cada HTML (`index.html`, `qualidade.html`, `lea.html`, `radar.html`), adicione antes do fechamento `</body>`:

```html
<script type="module" src="config.js"></script>
<script type="module" src="auth.js"></script>
<script type="module" src="monitoria-service.js"></script>
<script type="module" src="auto-save.js"></script>
```

> Isso permite que as páginas usem `import` dos módulos JS.

---

## Passo 6: Ative o auto-save na tabela de qualidade

No seu `qualidade.html` (ou onde você renderiza a tabela), inicialize o auto-save:

```js
import { initAutoSave, loadQualidade } from './auto-save.js';
import { getSession } from './auth.js';

const user = await getSession();
if (!user) {
    // Mostra tela de login...
} else {
    // Ativa auto-save na tabela de qualidade
    const tableEl = document.getElementById('qualidadeTable'); // ou seu container
    initAutoSave(tableEl, {
        userId: user.id,      // UUID do monitor logado
        idField: 'data-id'    // atributo que guarda o ID do registro
    });

    // Carrega os dados existentes
    loadQualidade((data) => {
        // renderize sua tabela aqui com os dados do Supabase
        console.log('Dados do Supabase:', data);
    }, user.id);
}
```

**Como funciona o auto-save:**
- Qualquer alteração em `<input>`, `<select>`, `<textarea>` ou `[contenteditable]` dentro do container é detectada
- Após 800ms sem novas alterações (debounce), o valor é enviado automaticamente para o Supabase via `upsertQualidade`
- Um toast (avisinho) aparece na tela confirmando "Salvo no banco de dados"

---

## Passo 7: Proteja a tela com autenticação

No JS principal de cada página, verifique a sessão antes de exibir o conteúdo:

```js
import { getSession, signOut } from './auth.js';

const user = await getSession();
if (!user) {
    // Mostra apenas tela de login (modal minimalista)
    document.body.innerHTML = `
        <div class="login-card">
            <h2>Login - Qualidade LATAM</h2>
            <input type="email" id="loginEmail" placeholder="Seu e-mail">
            <input type="password" id="loginSenha" placeholder="Sua senha">
            <button id="btnLogin">Entrar</button>
            <p id="msgErro" style="color:red;display:none"></p>
        </div>
    `;
    document.getElementById('btnLogin').onclick = async () => {
        const email = document.getElementById('loginEmail').value;
        const senha = document.getElementById('loginSenha').value;
        const { signIn } = await import('./auth.js');
        const ok = await signIn(email, senha);
        if (ok) location.reload();
        else document.getElementById('msgErro').style.display = 'block';
    };
} else {
    // Usuário logado: mostra a aplicação e o nome do monitor
    document.getElementById('nomeUsuario').textContent = user.email;
}
```

---

## Passo 8: Faça o commit e implante no GitHub Pages

```bash
git add .
git commit -m "Configura Supabase com auto-save na tabela qualidade"
git push origin main
```

O GitHub Pages implantará automaticamente (verifique o workflow `.github/workflows/pages.yml`).

---

## ⚠️ Segurança

- Nunca coloque a `sb_secret_...` no `config.js` ou em qualquer arquivo público.
- A `SUPABASE_ANON_KEY` é segura para expor no frontend porque o RLS restringe o acesso ao banco.
- Todos os monitores só verão/editarão dados pelos quais têm permissão via RLS.

---

## Checklist rápido

- [ ] `config.js` com URL e ANON_KEY do projeto `auitennrzqnogdhohfeg`
- [ ] `supabase/editor-sql.sql` executado no SQL Editor do Supabase
- [ ] Cada monitor cadastrado em **Authentication > Users** com e-mail `@outsourcing-account.com`, `@konecta.com` ou `@latam.com`
- [ ] `supabase/seed-monitores.sql` executado com os UUIDs corretos
- [ ] `<script type="module">` adicionados nos HTMLs (config, auth, monitoria-service, auto-save)
- [ ] `initAutoSave()` ativado no container da tabela de qualidade
- [ ] Login/logout funcionando
- [ ] Commit e push para o GitHub Pages