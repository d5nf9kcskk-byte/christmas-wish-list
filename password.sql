-- Admin password reset. Run once in Supabase > SQL Editor, AFTER admin.sql. Safe to run again.
-- Lets the admin (is_admin()) set a new password for any family member from the 🛠 Admin screen.
-- "Forgot password?" on the sign-in screen needs no SQL: it uses Supabase's own reset email.

create or replace function admin_set_password(p_user uuid, p_password text) returns void
language plpgsql security definer set search_path = public, extensions
as $$
begin
  if not is_admin() then raise exception 'Not allowed'; end if;
  if length(coalesce(p_password, '')) < 6 then raise exception 'Password must be at least 6 characters'; end if;
  update auth.users
     set encrypted_password = crypt(p_password, gen_salt('bf')),
         email_confirmed_at = coalesce(email_confirmed_at, now()), -- so a never-confirmed account can sign in too
         updated_at = now()
   where id = p_user;
  if not found then raise exception 'No such account'; end if;
end $$;
revoke execute on function admin_set_password(uuid, text) from public, anon;
grant execute on function admin_set_password(uuid, text) to authenticated;
