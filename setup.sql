-- pale / 4K v0.6: private user-owned files and song metadata
begin;
insert into storage.buckets (id,name,public) values
 ('songs','songs',false),('videos','videos',false),('charts','charts',false),('covers','covers',false)
 on conflict (id) do nothing;
-- Fail safely if a bucket already exists as public.
do $$ begin
 if exists (select 1 from storage.buckets where id in ('songs','videos','charts','covers') and public) then
  raise exception 'A pale bucket is public. Make it private first.';
 end if;
end $$;
create table if not exists public.pale_tracks (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null, artist text not null,
 audio_path text not null, chart_path text not null,
 video_path text, cover_path text,
 created_at timestamptz not null default now(),
 constraint pale_own_paths check (
 split_part(audio_path,'/',1)=user_id::text and split_part(chart_path,'/',1)=user_id::text
 and (video_path is null or split_part(video_path,'/',1)=user_id::text)
 and (cover_path is null or split_part(cover_path,'/',1)=user_id::text))
);
alter table public.pale_tracks enable row level security;
revoke all on public.pale_tracks from anon, public;
grant select,insert on public.pale_tracks to authenticated;
drop policy if exists pale_track_read on public.pale_tracks;
create policy pale_track_read on public.pale_tracks for select to authenticated using ((select auth.uid())=user_id);
drop policy if exists pale_track_insert on public.pale_tracks;
create policy pale_track_insert on public.pale_tracks for insert to authenticated with check ((select auth.uid())=user_id);
-- Restrictive guard also blocks broader permissive policies in these buckets.
drop policy if exists pale_storage_guard on storage.objects;
create policy pale_storage_guard on storage.objects as restrictive for all to public
using (bucket_id not in ('songs','videos','charts','covers') or (select auth.uid())::text = (storage.foldername(name))[1])
with check (bucket_id not in ('songs','videos','charts','covers') or (select auth.uid())::text = (storage.foldername(name))[1]);
drop policy if exists pale_storage_read on storage.objects;
create policy pale_storage_read on storage.objects for select to authenticated using (bucket_id in ('songs','videos','charts','covers') and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists pale_storage_insert on storage.objects;
create policy pale_storage_insert on storage.objects for insert to authenticated with check (bucket_id in ('songs','videos','charts','covers') and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists pale_storage_delete on storage.objects;
create policy pale_storage_delete on storage.objects for delete to authenticated using (bucket_id in ('songs','videos','charts','covers') and (storage.foldername(name))[1]=(select auth.uid())::text);
commit;
