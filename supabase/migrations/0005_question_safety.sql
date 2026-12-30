-- Keeps teacher and student conversations inside the supervised app: a message
-- holding a Nepali mobile number (98..., 97..., 96..., in either script) is refused.
create function private.has_mobile_number(p_text text) returns boolean
language sql immutable set search_path = '' as $$
  select translate(p_text, '०१२३४५६७८९', '0123456789') ~ '9[ -]?[678]([ -]?[0-9]){8}'
$$;
revoke all on function private.has_mobile_number(text) from public;
grant execute on function private.has_mobile_number(text) to authenticated;

alter table public.questions add constraint no_mobile_numbers
  check (not private.has_mobile_number(body));
alter table public.question_replies add constraint no_mobile_numbers
  check (not private.has_mobile_number(body));

alter table public.safety_reports add constraint report_has_reason
  check (length(trim(reason)) between 3 and 1000);
