DO $$
DECLARE denied integer := 0;
BEGIN
  SET LOCAL ROLE authenticated;
  UPDATE public.users SET display_name='Edited' WHERE id=1;
  BEGIN UPDATE public.users SET is_admin=true WHERE id=1; EXCEPTION WHEN insufficient_privilege THEN denied:=denied+1; END;
  BEGIN UPDATE public.users SET subscription_tier='premium' WHERE id=1; EXCEPTION WHEN insufficient_privilege THEN denied:=denied+1; END;
  BEGIN INSERT INTO public.users(id,email,is_admin) VALUES(2,'test2@example.invalid',true); EXCEPTION WHEN insufficient_privilege THEN denied:=denied+1; END;
  BEGIN UPDATE public.subscriptions SET plan='premium' WHERE user_id=1; EXCEPTION WHEN insufficient_privilege THEN denied:=denied+1; END;
  RESET ROLE;
  IF denied<>4 THEN RAISE EXCEPTION 'Expected all four privilege escalation paths to be denied, got %',denied; END IF;
  IF (SELECT display_name FROM public.users WHERE id=1)<>'Edited' THEN RAISE EXCEPTION 'Ordinary profile edit blocked'; END IF;
  SET LOCAL ROLE service_role;
  UPDATE public.users SET subscription_tier='premium' WHERE id=1;
  UPDATE public.subscriptions SET plan='premium' WHERE user_id=1;
  RESET ROLE;
END $$;
SELECT 'four escalation attempts denied; profile edit and trusted billing write preserved' AS verification;
