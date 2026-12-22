-- ZED GAMER HUB: SECURITY HARDENING + ADMIN POLICIES
-- Run after the initial database and storage scripts.
-- Do not add an admin role until you have registered your own account.

create or replace function public.is_zgh_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  );
$$;
revoke all on function public.is_zgh_admin() from public;
grant execute on function public.is_zgh_admin() to authenticated;

-- Prevent client users from changing server-calculated profile ratings.
-- Column-level grants permit updates only to user-editable profile fields.
revoke update on public.profiles from authenticated;
grant update (gamertag, full_name, bio, location, avatar_url, cover_url)
on public.profiles to authenticated;

create or replace function public.refresh_profile_rating()
returns trigger language plpgsql security definer set search_path = public as $$
declare target uuid;
begin
  if tg_op = 'DELETE' then
    target := old.rated_user;
  else
    target := new.rated_user;
  end if;
  update public.profiles
  set rating = coalesce((select round(avg(rating)::numeric, 2) from public.profile_ratings where rated_user = target), 0)
  where id = target;
  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;
drop trigger if exists profile_rating_refresh on public.profile_ratings;
create trigger profile_rating_refresh after insert or update or delete on public.profile_ratings
for each row execute function public.refresh_profile_rating();

-- Admin access to moderation and platform management.
create policy "Admins manage profiles"
on public.profiles for update to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

create policy "Admins manage posts"
on public.posts for all to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

create policy "Admins manage tournaments"
on public.tournaments for all to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

create policy "Admins manage games"
on public.games for all to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

create policy "Admins view all tournament entries"
on public.tournament_entries for select to authenticated
using (public.is_zgh_admin());

create policy "Admins view all wallets"
on public.wallets for select to authenticated
using (public.is_zgh_admin());

create policy "Admins view all wallet transactions"
on public.wallet_transactions for select to authenticated
using (public.is_zgh_admin());

create policy "Admins view all withdrawal requests"
on public.withdrawal_requests for select to authenticated
using (public.is_zgh_admin());

create policy "Admins update withdrawal requests"
on public.withdrawal_requests for update to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

create policy "Admins view all payments"
on public.payments for select to authenticated
using (public.is_zgh_admin());

create policy "Admins view all reports"
on public.reports for select to authenticated
using (public.is_zgh_admin());

create policy "Admins update reports"
on public.reports for update to authenticated
using (public.is_zgh_admin()) with check (public.is_zgh_admin());

-- Keep game delivery URLs private. Public app can read only catalogue fields.
revoke select on public.games from anon, authenticated;
grant select (id, title, description, price, cover_url, active, created_at)
on public.games to anon, authenticated;
-- Admin browser does not need delivery_url either. Manage delivery separately
-- through a future authenticated purchase-delivery function.

-- Admin role assignment is intentionally a manual owner-only action.
-- After creating your account in the normal app, replace the email below
-- with the exact email you registered, then run this statement separately:
-- insert into public.user_roles (user_id, role)
-- select id, 'admin' from auth.users where lower(email) = lower('YOUR_EMAIL_HERE')
-- on conflict (user_id, role) do nothing;
