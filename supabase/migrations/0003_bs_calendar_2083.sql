-- BS month lengths change every year and are not calculable. Add each new year from the published calendar.
-- In force: 1 Baisakh 2083 = 14 April 2026.
insert into public.bs_months (bs_year, bs_month, starts_on, days, source_url)
select 2083, m, date '2026-04-14' + (sum(d) over (order by m) - d)::int, d,
       'https://www.hamropatro.com/calendar/2083/1'
from unnest(array[31,31,32,31,31,31,30,29,30,29,30,30]::smallint[]) with ordinality as x(d, m);
