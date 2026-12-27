-- "Forgot email?" on the sign-in screen. Run once in Supabase > SQL Editor. Safe to run again.
-- The person is signed out, so anon may call this. It gives back only masked addresses like j•••@gmail.com:
-- first letter, always three dots (the length stays secret), then the domain. Never a full address, id or name.
-- The whole name must match (=, not like), so % and _ are plain characters and cannot list everyone.

create or replace function public.email_hint(p_name text) returns setof text
language sql stable security definer set search_path = ''
as $$
  select left(u.email, 1) || '•••@' || split_part(u.email, '@', 2)
    from public.profiles p
    join auth.users u on u.id = p.id
   where lower(btrim(p.name)) = lower(btrim(p_name))
     and btrim(p_name) <> ''
     and u.email like '_%@_%'; -- skip accounts with no email
$$;
revoke execute on function public.email_hint(text) from public, authenticated, service_role;
grant execute on function public.email_hint(text) to anon;
