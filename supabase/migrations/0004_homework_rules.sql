-- Homework that students have started cannot be deleted, even by its teacher.
create function private.has_submissions(p_homework uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.submissions s where s.homework_id = p_homework)
$$;
revoke all on function private.has_submissions(uuid) from public;
grant execute on function private.has_submissions(uuid) to authenticated;

create policy keep_student_work on public.homework as restrictive for delete to authenticated
  using (not private.has_submissions(id));

-- A student who must redo the work has to be told what to change.
alter table public.submission_reviews add constraint redo_needs_feedback
  check (result <> 'redo' or length(trim(feedback)) > 0);

-- The server sets the review time. Work handed in after it is waiting again.
create function private.stamp_review() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.reviewed_at := clock_timestamp();
  return new;
end $$;
revoke all on function private.stamp_review() from public, authenticated;
create trigger on_review_write before insert or update on public.submission_reviews
  for each row execute function private.stamp_review();

create or replace function private.stamp_submission() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  if new.status = 'submitted' then new.submitted_at := clock_timestamp(); end if;
  return new;
end $$;
