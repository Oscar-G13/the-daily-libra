CREATE ROLE anon;
CREATE ROLE authenticated;
CREATE ROLE service_role;
CREATE TABLE public.users (id integer PRIMARY KEY, email text, display_name text, is_admin boolean DEFAULT false, subscription_tier text DEFAULT 'free', account_status text DEFAULT 'active', muted_until timestamptz);
CREATE TABLE public.subscriptions (user_id integer PRIMARY KEY, plan text);
INSERT INTO public.users (id,email,display_name) VALUES (1,'test@example.invalid','Original');
INSERT INTO public.subscriptions VALUES (1,'free');
GRANT ALL ON public.users,public.subscriptions TO anon,authenticated,service_role;
