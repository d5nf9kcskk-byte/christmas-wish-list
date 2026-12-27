-- Sign-in emails for the 🛠 Admin screen. Run once in Supabase > SQL Editor, AFTER admin.sql. Safe to run again.
-- Lets the admin (is_admin()) look up which email each person signed up with, for "I forgot my email".
-- name is null for an account that never finished its profile.

create or replace function admin_emails() returns table (id uuid, name text, email text)
language plpgsql stable security definer set search_path = public
as $$
begin
  if is_admin() is not true then raise exception 'Not allowed'; end if;
  return query
    select u.id, p.name::text, u.email::text
      from auth.users u left join profiles p on p.id = u.id
     order by p.name, u.email;
end $$;
revoke execute on function admin_emails() from public, anon;
grant execute on function admin_emails() to authenticated;
