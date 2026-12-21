create extension if not exists pgcrypto;

create table if not exists public.app_settings (
  id integer primary key default 1 check (id = 1),
  store_name text not null default 'متجري',
  logo_url text,
  primary_color text not null default '#7B61FF',
  currency text not null default 'SAR',
  onboarding_enabled boolean not null default true,
  support_email text,
  support_phone text,
  updated_at timestamptz not null default now()
);

insert into public.app_settings (id)
values (1)
on conflict (id) do nothing;

alter table public.app_settings enable row level security;

create policy "Anyone can view store settings"
on public.app_settings for select
to anon, authenticated
using (id = 1);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  brand text,
  category text,
  description text,
  image_url text,
  price numeric(12,2) not null check (price >= 0),
  compare_at_price numeric(12,2),
  stock integer not null default 0 check (stock >= 0),
  is_active boolean not null default true,
  is_featured boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'admin')),
  created_at timestamptz not null default now()
);

alter table public.categories enable row level security;
alter table public.profiles enable row level security;

create policy "Anyone can view active categories"
on public.categories for select
to anon, authenticated
using (is_active = true);

create policy "Users can view their profile"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "Users can update their profile"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

create policy "Users can create their profile"
on public.profiles for insert
to authenticated
with check (auth.uid() = id);
create table if not exists public.cart_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  quantity integer not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  unique (user_id, product_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  total numeric(12,2) not null check (total >= 0),
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0)
);

alter table public.products enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

create policy "Anyone can view active products"
on public.products for select
to anon, authenticated
using (is_active = true);

create policy "Users can manage their cart"
on public.cart_items for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Users can view their orders"
on public.orders for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can create their orders"
on public.orders for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users can view their order items"
on public.order_items for select
to authenticated
using (
  exists (
    select 1 from public.orders
    where public.orders.id = order_items.order_id
      and public.orders.user_id = auth.uid()
  )
);

create policy "Users can create their order items"
on public.order_items for insert
to authenticated
with check (
  exists (
    select 1 from public.orders
    where public.orders.id = order_items.order_id
      and public.orders.user_id = auth.uid()
  )
);

insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do nothing;

create policy "Public can view product images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'product-images');

create or replace function public.is_store_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

create policy "Admins can manage store settings"
on public.app_settings for all
to authenticated
using (public.is_store_admin())
with check (public.is_store_admin());

create policy "Admins can manage products"
on public.products for all
to authenticated
using (public.is_store_admin())
with check (public.is_store_admin());

create policy "Admins can manage categories"
on public.categories for all
to authenticated
using (public.is_store_admin())
with check (public.is_store_admin());

create policy "Admins can manage all orders"
on public.orders for all
to authenticated
using (public.is_store_admin())
with check (public.is_store_admin());

create policy "Admins can manage all order items"
on public.order_items for all
to authenticated
using (public.is_store_admin())
with check (public.is_store_admin());
