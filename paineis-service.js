// paineis-service.js - Salva/carrega as alterações de cada usuário nos painéis
// Tabelas: painel_qualidade (qualidade.html) e radar_oportunidades (radar.html)
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { SUPABASE_URL, SUPABASE_ANON_KEY } from './config.js';

const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// ============================================================
// Painel de Qualidade (qualidade.html)
// ============================================================

/**
 * Salva o painel de qualidade de um usuário (upsert).
 * @param {string} userId ID do usuário logado (auth.uid()).
 * @param {object} data { month, agents, supervisors }
 * @returns {Promise<boolean>}
 */
export async function savePainelQualidade(userId, data) {
    if (!userId) throw new Error('Usuário não autenticado');
    const { error } = await supabase
        .from('painel_qualidade')
        .upsert({
            user_id: userId,
            month: data.month || '',
            agents: data.agents || [],
            supervisors: data.supervisors || [],
            updated_at: new Date().toISOString()
        }, { onConflict: 'user_id' });

    if (error) {
        console.error('Erro ao salvar painel de qualidade:', error);
        throw error;
    }
    return true;
}

/**
 * Carrega o painel de qualidade de um usuário.
 * @param {string} userId ID do usuário logado.
 * @returns {Promise<object|null>} { month, agents, supervisors } ou null.
 */
export async function loadPainelQualidade(userId) {
    if (!userId) return null;
    const { data, error } = await supabase
        .from('painel_qualidade')
        .select('month, agents, supervisors')
        .eq('user_id', userId)
        .single();

    if (error) {
        // Não encontrou nenhum registro (primeira vez)
        if (error.code === 'PGRST116') return null;
        console.error('Erro ao carregar painel de qualidade:', error);
        throw error;
    }
    return {
        month: data.month || '',
        agents: data.agents || [],
        supervisors: data.supervisors || []
    };
}

// ============================================================
// Radar de Oportunidades (radar.html)
// ============================================================

/**
 * Salva o estado do radar de oportunidades de um usuário (upsert).
 * @param {string} userId ID do usuário logado.
 * @param {object} data Estado completo (values, sparklineSeries, offenders, investigations, richText).
 * @returns {Promise<boolean>}
 */
export async function saveRadarOportunidades(userId, data) {
    if (!userId) throw new Error('Usuário não autenticado');
    const { error } = await supabase
        .from('radar_oportunidades')
        .upsert({
            user_id: userId,
            data: data || {},
            updated_at: new Date().toISOString()
        }, { onConflict: 'user_id' });

    if (error) {
        console.error('Erro ao salvar radar de oportunidades:', error);
        throw error;
    }
    return true;
}

/**
 * Carrega o estado do radar de oportunidades de um usuário.
 * @param {string} userId ID do usuário logado.
 * @returns {Promise<object|null>} Estado salvo ou null.
 */
export async function loadRadarOportunidades(userId) {
    if (!userId) return null;
    const { data, error } = await supabase
        .from('radar_oportunidades')
        .select('data')
        .eq('user_id', userId)
        .single();

    if (error) {
        if (error.code === 'PGRST116') return null;
        console.error('Erro ao carregar radar de oportunidades:', error);
        throw error;
    }
    return data?.data || null;
}