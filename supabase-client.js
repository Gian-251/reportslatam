// supabase-client.js — Cliente Supabase ÚNICO e compartilhado.
// Importe este arquivo em todos os módulos (NÃO crie createClient em cada um),
// para evitar "Multiple GoTrueClient instances" que quebram a sessão/RLS.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { SUPABASE_URL, SUPABASE_ANON_KEY } from './config.js';

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);