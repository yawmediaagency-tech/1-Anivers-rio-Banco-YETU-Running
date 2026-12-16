-- Correr uma vez no Supabase: projecto → SQL Editor → New query → colar tudo → Run.
--
-- Inscrições da corrida do 1.º aniversário do Banco YETU Running
-- Obrigatório: inscrição + dorsal (3.000 Kz). Opcionais: jersey (12.000 Kz, XS–3XL) e medalha (10.000 Kz).
create table public.inscricoes (
  id                    bigint generated always as identity primary key,
  criado_em             timestamptz not null default now(),
  primeiro_nome         text not null check (char_length(primeiro_nome) between 1 and 40),
  ultimo_nome           text not null check (char_length(ultimo_nome) between 1 and 40),
  distancia_km          smallint not null check (distancia_km in (5, 10)),   -- 5 = caminhada, 10 = corrida
  jersey                boolean not null default false,
  tamanho_jersey        text check (tamanho_jersey in ('XS','S','M','L','XL','2XL','3XL')),
  medalha               boolean not null default false,
  valor_kz              integer not null,
  codigo                text not null unique check (codigo ~ '^YR-[A-Z0-9]{5}$'),
  pagamento_confirmado  boolean not null default false,               -- a equipa marca quando o pagamento entrar
  constraint tamanho_so_com_jersey check ((jersey and tamanho_jersey is not null) or (not jersey and tamanho_jersey is null)),
  constraint valor_certo check (valor_kz = 3000
                                         + case when jersey  then 12000 else 0 end
                                         + case when medalha then 10000 else 0 end)
);

alter table public.inscricoes enable row level security;

-- O site (chave publicável) só pode acrescentar inscrições e nunca as pode ler, alterar ou marcar como pagas.
revoke all on public.inscricoes from anon, authenticated;
grant insert (primeiro_nome, ultimo_nome, distancia_km, jersey, tamanho_jersey, medalha, valor_kz, codigo) on public.inscricoes to anon;

create policy "site pode inscrever"
  on public.inscricoes for insert to anon
  with check (pagamento_confirmado = false);

-- ---------------------------------------------------------------------------
-- Consultas úteis (SQL Editor):
--
-- Todas as inscrições, mais recentes primeiro:
--   select * from public.inscricoes order by criado_em desc;
--
-- Procurar um pagamento pelo código que a pessoa escreveu na transferência:
--   select * from public.inscricoes where codigo = 'YR-XXXXX';
--
-- Marcar como pago:
--   update public.inscricoes set pagamento_confirmado = true where codigo = 'YR-XXXXX';
--
-- Jerseys por tamanho (para a encomenda):
--   select tamanho_jersey, count(*) from public.inscricoes where jersey group by 1 order by 1;
--
-- Medalhas, caminhada vs corrida, e dinheiro esperado / confirmado:
--   select count(*) filter (where medalha) as medalhas,
--          count(*) filter (where distancia_km = 5) as caminhada,
--          count(*) filter (where distancia_km = 10) as corrida,
--          sum(valor_kz) as total_esperado,
--          sum(valor_kz) filter (where pagamento_confirmado) as total_confirmado
--   from public.inscricoes;
