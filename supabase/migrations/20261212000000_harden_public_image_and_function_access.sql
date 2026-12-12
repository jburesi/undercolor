-- Keep public game images accessible by direct URL without exposing bucket listing.
DROP POLICY IF EXISTS "Game images are publicly viewable" ON storage.objects;

-- Trigger-only functions must not be callable through the Supabase REST RPC API.
REVOKE EXECUTE ON FUNCTION public.handle_new_user()
  FROM PUBLIC, anon, authenticated;

REVOKE EXECUTE ON FUNCTION public.handle_new_user_role()
  FROM PUBLIC, anon, authenticated;

REVOKE EXECUTE ON FUNCTION public.set_created_by()
  FROM PUBLIC, anon, authenticated;

REVOKE EXECUTE ON FUNCTION public.update_audit_columns()
  FROM PUBLIC, anon, authenticated;

-- Only authenticated users may call the admin helper.
REVOKE EXECUTE ON FUNCTION public.is_admin()
  FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.is_admin()
  TO authenticated;
