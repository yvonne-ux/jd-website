-- One-time setup for the "Submit Your CV" form.
-- Run in Supabase Dashboard -> SQL Editor -> New query -> Run.
--
-- Creates a bucket that:
--   * accepts only PDF / Word files up to 5 MB
--   * lets anyone (the website's anon key) UPLOAD, but not list, read via API, overwrite or delete
--   * serves files by direct link, so the link emailed to the recruiter works.
--     Each CV is stored under a random UUID folder, so links can't be guessed.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'cv-submissions',
  'cv-submissions',
  true,
  5242880,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
  ]
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can upload a CV" on storage.objects;
create policy "Anyone can upload a CV"
  on storage.objects for insert
  to anon
  with check (bucket_id = 'cv-submissions');
