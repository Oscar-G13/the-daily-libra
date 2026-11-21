BEGIN;
-- This trigger deliberately runs as the caller, so browser roles cannot obtain
-- service-role privileges by updating their own otherwise RLS-authorized row.
CREATE OR REPLACE FUNCTION public.guard_privileged_user_fields()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user IN ('anon', 'authenticated') THEN
    IF TG_OP = 'INSERT' THEN
      IF COALESCE(NEW.is_admin, false)
         OR COALESCE(NEW.subscription_tier, 'free') <> 'free'
         OR COALESCE(NEW.account_status, 'active') <> 'active'
         OR NEW.muted_until IS NOT NULL THEN
        RAISE EXCEPTION 'Privileged account fields require server authorization' USING ERRCODE='42501';
      END IF;
    ELSIF NEW.is_admin IS DISTINCT FROM OLD.is_admin
       OR NEW.subscription_tier IS DISTINCT FROM OLD.subscription_tier
       OR NEW.account_status IS DISTINCT FROM OLD.account_status
       OR NEW.muted_until IS DISTINCT FROM OLD.muted_until
       OR NEW.email IS DISTINCT FROM OLD.email THEN
      RAISE EXCEPTION 'Privileged account fields require server authorization' USING ERRCODE='42501';
    END IF;
  END IF;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.guard_privileged_user_fields() FROM PUBLIC;
DROP TRIGGER IF EXISTS protect_privileged_user_fields ON public.users;
CREATE TRIGGER protect_privileged_user_fields BEFORE INSERT OR UPDATE ON public.users
FOR EACH ROW EXECUTE FUNCTION public.guard_privileged_user_fields();
-- Stripe webhooks and authenticated admin routes use the service-role client.
REVOKE INSERT, UPDATE, DELETE ON public.subscriptions FROM PUBLIC, anon, authenticated;
COMMIT;
