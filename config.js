// Ligação do site ao Supabase.
// Supabase → o teu projecto → Project Settings → API Keys:
//   supabaseUrl     = "Project URL"      (ex.: https://abcdefgh.supabase.co)
//   supabaseAnonKey = "Publishable key"  (começa por sb_publishable_…)
// A chave publicável pode estar aqui: a tabela só deixa o site ACRESCENTAR inscrições.
// NUNCA pôr aqui a chave secreta (sb_secret_… / service_role).
// Enquanto estiver vazio, o site mostra "Pré-visualização" e não grava nada.
window.YR_CONFIG = {
  supabaseUrl: "https://tdgmthhklvxklnwjhuhz.supabase.co",
  supabaseAnonKey: "sb_publishable_zzrF29RV0_otC1lyQ0JYbA_KZVrqLny"
};
