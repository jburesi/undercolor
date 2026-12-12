-- Use the trusted role claim populated by the custom access token hook in RLS.
-- Role changes take effect for a user after their access token is refreshed.

-- Game history
DROP POLICY IF EXISTS "History can be inserted for authenticated users"
  ON public.game_history;

CREATE POLICY "History can be inserted for authenticated users"
  ON public.game_history
  FOR INSERT
  TO authenticated
  WITH CHECK (
    user_id = (SELECT auth.uid())
    OR (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

-- User roles
DROP POLICY IF EXISTS "Users can view roles" ON public.user_roles;
DROP POLICY IF EXISTS "Admins can insert roles" ON public.user_roles;
DROP POLICY IF EXISTS "Admins can update roles" ON public.user_roles;
DROP POLICY IF EXISTS "Admins can delete roles except their own"
  ON public.user_roles;

CREATE POLICY "Users can view roles"
  ON public.user_roles
  FOR SELECT
  TO authenticated
  USING (
    (SELECT auth.uid()) = user_id
    OR (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

CREATE POLICY "Admins can insert roles"
  ON public.user_roles
  FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.jwt() ->> 'user_role') = 'admin');

CREATE POLICY "Admins can update roles"
  ON public.user_roles
  FOR UPDATE
  TO authenticated
  USING ((SELECT auth.jwt() ->> 'user_role') = 'admin')
  WITH CHECK (
    (SELECT auth.jwt() ->> 'user_role') = 'admin'
    AND NOT (user_id = (SELECT auth.uid()) AND role != 'admin')
  );

CREATE POLICY "Admins can delete roles except their own"
  ON public.user_roles
  FOR DELETE
  TO authenticated
  USING (
    (SELECT auth.jwt() ->> 'user_role') = 'admin'
    AND user_id != (SELECT auth.uid())
  );

-- Image sets remain publicly readable when active; admins can read inactive sets.
DROP POLICY IF EXISTS "Image sets are viewable" ON public.image_sets;

CREATE POLICY "Image sets are viewable"
  ON public.image_sets
  FOR SELECT
  USING (
    is_active = true
    OR (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

DROP POLICY IF EXISTS "Admins can insert image sets" ON public.image_sets;
DROP POLICY IF EXISTS "Admins can update image sets" ON public.image_sets;
DROP POLICY IF EXISTS "Admins can delete image sets" ON public.image_sets;

CREATE POLICY "Admins can insert image sets"
  ON public.image_sets
  FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.jwt() ->> 'user_role') = 'admin');

CREATE POLICY "Admins can update image sets"
  ON public.image_sets
  FOR UPDATE
  TO authenticated
  USING ((SELECT auth.jwt() ->> 'user_role') = 'admin')
  WITH CHECK ((SELECT auth.jwt() ->> 'user_role') = 'admin');

CREATE POLICY "Admins can delete image sets"
  ON public.image_sets
  FOR DELETE
  TO authenticated
  USING ((SELECT auth.jwt() ->> 'user_role') = 'admin');

-- Storage management
DROP POLICY IF EXISTS "Admins can upload game images" ON storage.objects;
DROP POLICY IF EXISTS "Admins can update game images" ON storage.objects;
DROP POLICY IF EXISTS "Admins can delete game images" ON storage.objects;

CREATE POLICY "Admins can upload game images"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'game-images'
    AND (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

CREATE POLICY "Admins can update game images"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'game-images'
    AND (SELECT auth.jwt() ->> 'user_role') = 'admin'
  )
  WITH CHECK (
    bucket_id = 'game-images'
    AND (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

CREATE POLICY "Admins can delete game images"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'game-images'
    AND (SELECT auth.jwt() ->> 'user_role') = 'admin'
  );

DROP FUNCTION public.is_admin();
