-- Stops anyone from making themselves an admin through the website or its public API key.
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run. Safe to run again.
--
-- After this, an admin can only be set from the Supabase dashboard.
-- It changes no existing rows and no existing access policies.

create or replace function public.protect_profile_role()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- "anon" and "authenticated" are the roles every website visitor uses.
  if current_user in ('anon', 'authenticated') then
    if tg_op = 'INSERT' then
      new.role := 'customer';
    else
      new.role := old.role;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role
  before insert or update on public.profiles
  for each row execute function public.protect_profile_role();
