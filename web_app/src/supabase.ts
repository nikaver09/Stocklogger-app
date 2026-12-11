import { createClient } from '@supabase/supabase-js';

// Android supplies public configuration before loading any module. Standalone
// web development continues to use the original Vite environment variables.
const supabaseUrl = window.stockLoggerConfig?.supabaseUrl || import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = window.stockLoggerConfig?.publishableKey || import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

if (!supabaseUrl || !supabaseKey) {
  throw new Error('Missing Supabase configuration. Set VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY in .env.local.');
}

export const supabase = createClient(supabaseUrl, supabaseKey);
