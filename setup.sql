create table profiles(id uuid primary key default auth.uid() references auth.users on delete cascade,
 name text not null check(length(name) between 1 and 30), mood text, music text, about text, avatar text);
create table links(owner uuid default auth.uid() references profiles on delete cascade,
 target uuid references profiles on delete cascade, top boolean not null default false, rel text, primary key(owner,target));
create table posts(id bigint generated always as identity primary key, uid uuid not null default auth.uid() references profiles on delete cascade,
 body text check(length(body)<=600), file text, kind text, round boolean default false, created_at timestamptz default now());
create table auras(post bigint references posts on delete cascade, uid uuid default auth.uid() references profiles on delete cascade, primary key(post,uid));
create table comments(id bigint generated always as identity primary key, post bigint not null references posts on delete cascade,
 uid uuid not null default auth.uid() references profiles on delete cascade, body text not null check(length(body)<=300));

alter table profiles enable row level security;
alter table links enable row level security;
alter table posts enable row level security;
alter table auras enable row level security;
alter table comments enable row level security;

create policy r on profiles for select to authenticated using(true);
create policy w on profiles for all to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy w on links for all to authenticated using(owner=auth.uid()) with check(owner=auth.uid());
create policy r on posts for select to authenticated using(true);
create policy w on posts for all to authenticated using(uid=auth.uid()) with check(uid=auth.uid());
create policy r on auras for select to authenticated using(true);
create policy w on auras for all to authenticated using(uid=auth.uid()) with check(uid=auth.uid());
create policy r on comments for select to authenticated using(true);
create policy w on comments for all to authenticated using(uid=auth.uid()) with check(uid=auth.uid());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('media','media',true,33554432,array['image/jpeg','image/png','image/webp','image/gif','video/*','audio/*']);
create policy upload on storage.objects for insert to authenticated
 with check(bucket_id='media' and (storage.foldername(name))[1]=auth.uid()::text);
