-- Ejecutar en Supabase: SQL Editor > New query > Run

create table if not exists favorites (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  book_id text not null,
  title text not null,
  authors text,
  year text,
  thumb text,
  link text,
  created_at timestamptz default now(),
  primary key (user_id, book_id)
);

create table if not exists reviews (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  book_id text not null,
  author_name text not null,
  rating int not null check (rating between 1 and 5),
  comment text check (char_length(comment) <= 2000),
  created_at timestamptz default now(),
  unique (user_id, book_id)
);

alter table favorites enable row level security;
alter table reviews enable row level security;

-- Favoritos: cada persona ve y maneja solo los suyos
create policy "fav_select_own" on favorites for select using (auth.uid() = user_id);
create policy "fav_insert_own" on favorites for insert with check (auth.uid() = user_id);
create policy "fav_delete_own" on favorites for delete using (auth.uid() = user_id);

-- Reseñas: lectura pública, escritura solo de las propias
create policy "rev_select_all" on reviews for select using (true);
create policy "rev_insert_own" on reviews for insert with check (auth.uid() = user_id);
create policy "rev_update_own" on reviews for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "rev_delete_own" on reviews for delete using (auth.uid() = user_id);
