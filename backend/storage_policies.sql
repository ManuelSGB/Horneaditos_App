-- Public recipe images; the uploader can only write inside its own user folder.
INSERT INTO storage.buckets (id, name, public)
VALUES ('recetas', 'recetas', true)
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public;

DROP POLICY IF EXISTS "Public can read recipe images" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload recipe images" ON storage.objects;
DROP POLICY IF EXISTS "Users can update recipe images" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete recipe images" ON storage.objects;

CREATE POLICY "Public can read recipe images"
ON storage.objects
FOR SELECT
TO public
USING (bucket_id = 'recetas');

CREATE POLICY "Users can upload recipe images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'recetas'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);

CREATE POLICY "Users can update recipe images"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'recetas'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
)
WITH CHECK (
  bucket_id = 'recetas'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);

CREATE POLICY "Users can delete recipe images"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'recetas'
  AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
);
