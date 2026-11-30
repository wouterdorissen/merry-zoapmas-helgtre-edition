import { createClient } from '@supabase/supabase-js'
export const supabase=createClient('https://lvfqvvcyibwngykjalqx.supabase.co','sb_publishable_PGQOJwLnyCVRRvVajS07rQ_Ms3AGB6e',{auth:{persistSession:false}})
export const friendlyError=error=>(error?.message||'Er ging iets mis. Probeer opnieuw.').replace(/^.*?exception:\s*/i,'')
