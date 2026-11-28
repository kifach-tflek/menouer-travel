-- ============================================================
--  منصة منور ترافل — ترحيل المحاسبة (2026-11-28)
--  يضيف: تخصص الحجز، طريقة الدفع (نقدا/بنك)، جدول الأعباء
--  آمن للتشغيل المتكرر (if not exists / drop policy if exists)
-- ============================================================

alter table bookings add column if not exists specialty text not null default 'أخرى';
alter table payments add column if not exists method text not null default 'cash';

create table if not exists expenses (
  id             bigint generated always as identity primary key,
  label          text not null,                          -- بيان العبء
  category       text not null default '',               -- تصنيف (كراء، أجور، نقل...)
  amount         numeric(12,2) not null,                 -- المبلغ
  method         text not null default 'cash'
                 check (method in ('cash','bank')),     -- من الصندوق ولا من البنك
  spent_on       date not null default current_date,     -- تاريخ الصرف
  recorded_by_id integer not null references employees(id),
  notes          text not null default '',
  created_at     timestamptz not null default now()
);

alter table expenses enable row level security;
drop policy if exists anon_all on expenses;
create policy anon_all on expenses for all to anon, authenticated using (true) with check (true);
grant all on table expenses to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;
