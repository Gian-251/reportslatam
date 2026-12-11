// auth.js - Lógica de autenticação com Supabase
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { SUPABASE_URL, SUPABASE_ANON_KEY } from './config.js';

// Inicializa o cliente Supabase usando a chave anônima
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

/**
 * Verifica se há uma sessão ativa e retorna o usuário logado.
 * @returns {Promise<object|null>} Objeto do usuário ou null se não estiver logado.
 */
export async function getSession() {
    const { data, error } = await supabase.auth.getSession();
    if (error) {
        console.error("Erro ao obter sessão:", error);
        return null;
    }
    return data?.session?.user || null;
}

/**
 * Realiza login por email e senha.
 * @param {string} email Email do usuário.
 * @param {string} password Senha do usuário.
 * @returns {Promise<boolean>} True em caso de sucesso.
 */
export async function signIn(email, password) {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) {
        console.error("Erro no login:", error.message);
        return false;
    }
    window.dispatchEvent(new CustomEvent('supabase:login', { detail: data.user }));
    return true;
}

/**
 * Calcula a URL base do site respeitando subdiretórios (GitHub Pages).
 * Ex: https://gian-251.github.io/reportslatam/qualidade.html
 *     → base = 'https://gian-251.github.io/reportslatam/'
 *     Em localhost: http://localhost:3000/qualidade.html → base = 'http://localhost:3000/'
 */
export function baseUrl() {
    const basePath = window.location.pathname.replace(/[^/]*$/, '');
    return window.location.origin + basePath;
}

/**
 * Realiza login com Google OAuth.
 * Redireciona para o Google e volta para a página informada.
 * @param {string} redirectTo URL para retornar após o login do Google.
 * @returns {Promise<void>}
 */
export async function signInWithGoogle(redirectTo = null) {
    const { data, error } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: {
            redirectTo: redirectTo || `${baseUrl()}qualidade.html`
        }
    });
    if (error) {
        console.error("Erro no login com Google:", error.message);
        throw error;
    }
    return data;
}

/**
 * Realiza logout do usuário.
 */
export async function signOut() {
    const { error } = await supabase.auth.signOut();
    if (error) {
        console.error("Erro no logout:", error.message);
        return false;
    }
    window.dispatchEvent(new CustomEvent('supabase:logout'));
    return true;
}

/**
 * Retorna o perfil do usuário logado da tabela perfis.
 * @returns {Promise<object|null>} Dados do perfil ou null.
 */
export async function getProfile() {
    const user = await getSession();
    if (!user) return null;

    const { data, error } = await supabase
        .from('perfis')
        .select('*')
        .eq('id', user.id)
        .single();

    if (error) {
        console.error("Erro ao buscar perfil:", error);
        return null;
    }
    return data;
}