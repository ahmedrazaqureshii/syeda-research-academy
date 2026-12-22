-- Syeda Research Academy, Qatar conferences site
-- Run this in Supabase Dashboard > SQL Editor, project syedaresearchacademy (ref geiyfgakhlxlcsuzqvoi).
-- Separate tables with _qatar suffix, so the courses site data is untouched.

create table if not exists public.conferences_qatar (
  id bigint generated always as identity primary key,
  title text not null,
  organizer text not null,
  field text not null,
  city text not null default 'Doha',
  venue text not null,
  format text not null default 'In-person',
  entry_type text,
  price_note text,
  start_date date not null,
  end_date date not null,
  url text not null unique,
  cover text not null default 'assets/covers/technology.jpg',
  added_at timestamptz not null default now(),
  source text not null default 'verified'
);

create table if not exists public.site_content_qatar (
  key text primary key,
  value text not null default '',
  updated_at timestamptz not null default now()
);

create table if not exists public.messages_qatar (
  id bigint generated always as identity primary key,
  name text not null,
  email text not null,
  subject text not null default '',
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.conferences_qatar enable row level security;
alter table public.site_content_qatar enable row level security;
alter table public.messages_qatar enable row level security;

-- Public read for listings and site content
drop policy if exists "public read conferences_qatar" on public.conferences_qatar;
create policy "public read conferences_qatar" on public.conferences_qatar
  for select to anon, authenticated using (true);

drop policy if exists "public read site_content_qatar" on public.site_content_qatar;
create policy "public read site_content_qatar" on public.site_content_qatar
  for select to anon, authenticated using (true);

-- Public can send a contact message, only admin can read them
drop policy if exists "public insert messages_qatar" on public.messages_qatar;
create policy "public insert messages_qatar" on public.messages_qatar
  for insert to anon, authenticated with check (true);

-- Admin write access, only ahmedrqureshi04@gmail.com
drop policy if exists "admin all conferences_qatar" on public.conferences_qatar;
create policy "admin all conferences_qatar" on public.conferences_qatar
  for all to authenticated
  using ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com');

drop policy if exists "admin all site_content_qatar" on public.site_content_qatar;
create policy "admin all site_content_qatar" on public.site_content_qatar
  for all to authenticated
  using ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com');

drop policy if exists "admin all messages_qatar" on public.messages_qatar;
create policy "admin all messages_qatar" on public.messages_qatar
  for all to authenticated
  using ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'ahmedrqureshi04@gmail.com');

grant select on public.conferences_qatar to anon, authenticated;
grant select on public.site_content_qatar to anon, authenticated;
grant insert on public.messages_qatar to anon, authenticated;
grant insert, update, delete on public.conferences_qatar to authenticated;
grant insert, update, delete on public.site_content_qatar to authenticated;
grant select, update, delete on public.messages_qatar to authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- Seed the 14 verified Qatar conferences
insert into public.conferences_qatar
  (title, organizer, field, city, venue, format, entry_type, price_note, start_date, end_date, url, cover, added_at, source)
values
('Harvard Model Congress Middle East 2027','Harvard Model Congress Middle East, with Qatar Foundation Academic Bridge Program','Education','Doha','Qatar Foundation Academic Bridge Program, Education City','In-person',null,null,'2027-01-14','2027-01-16','https://hmcmiddleeast.org/our-venue','assets/covers/education.jpg','2026-12-22T13:54:04.088Z','verified'),
('4th GCC International Conference on Industrial Engineering and Operations Management','IEOM Society International, hosted by Qatar University','Engineering','Doha','Qatar University, College of Engineering Conference Area','In-person',null,null,'2027-01-20','2027-01-21','https://ieomsociety.org/qatar2027/','assets/covers/engineering.jpg','2026-12-22T13:54:04.088Z','verified'),
('Third Annual Scientific Forum of the Research and Studies Unit','Qatar University College of Sharia and Islamic Studies','Education','Doha','Ibn Khaldun Hall, Building B11, Qatar University','In-person',null,null,'2027-01-30','2027-01-30','https://www.qu.edu.qa/en-us/events/eventdetails/33932','assets/covers/education.jpg','2026-12-22T13:54:04.088Z','verified'),
('Web Summit Qatar','Web Summit','Technology','Doha','Doha Exhibition and Convention Center (DECC)','In-person','Paid','Ticket tiers in QAR on the official site','2027-01-31','2027-02-03','https://qatar.websummit.com/essentials/','assets/covers/technology.jpg','2026-12-22T13:54:04.088Z','verified'),
('18th International Exergy, Energy and Environment Symposium (IEEES-18)','HBKU College of Science and Engineering','Energy','Doha','Multaqa, Education City','In-person','Paid','USD 100 to 500 on the official site','2027-03-28','2027-03-31','https://ieees.hbku.qa','assets/covers/energy.jpg','2026-12-22T13:54:04.088Z','verified'),
('Qatar Medicare','IFP Qatar','Health','Doha','Doha Exhibition and Convention Center (DECC)','In-person',null,null,'2027-03-29','2027-03-31','https://medi-qa.com/','assets/covers/health.jpg','2026-12-22T13:54:04.088Z','verified'),
('Halal Expo and Conference 2027','Al Sharq Media Management','Business','Doha','Doha Exhibition and Convention Center','In-person',null,null,'2027-03-29','2027-03-31','https://www.halalexpo.qa/en','assets/covers/business.jpg','2026-12-22T13:54:04.088Z','verified'),
('Global Entrepreneurship Congress 2027','Global Entrepreneurship Network, with Qatar Development Bank','Business','Doha','Doha Exhibition and Convention Center','In-person','Paid','US$400 on the official GEN page','2027-03-29','2027-04-01','https://www.genglobal.org/gec/doha-2027/the-experience','assets/covers/business.jpg','2026-12-22T13:54:04.088Z','verified'),
('Project Qatar 2027','IFP Qatar','Engineering','Doha','Doha Exhibition and Convention Center (DECC)','In-person',null,null,'2027-05-10','2027-05-12','https://projectqatar.com/about-project-qatar','assets/covers/engineering.jpg','2026-12-22T13:54:04.088Z','verified'),
('2nd CFO Connect Qatar','Great Minds Group','Finance','Doha','InterContinental Doha Beach and Spa','In-person','Paid','$25 plus VAT for finance leaders on the official site','2027-05-11','2027-05-11','https://cfoconnectqatar.com/','assets/covers/finance.jpg','2026-12-22T13:54:04.088Z','verified'),
('CYSEC Qatar 2027','CYSEC Global Events','Technology','Doha','Sheraton Grand Doha Resort and Convention Hotel','In-person',null,null,'2027-09-14','2027-09-15','https://cysecqatar.com/','assets/covers/technology.jpg','2026-12-22T13:54:04.088Z','verified'),
('2nd Aspetar World Conference','Aspetar','Health','Doha','Aspire Zone','In-person',null,null,'2027-10-01','2027-10-04','https://aspetar.com/en/about-us/press-room/news/aspetar-announces-2nd-aspetar-world-conference','assets/covers/health.jpg','2026-12-22T13:54:04.088Z','verified'),
('IADC Drilling Middle East 2027 Conference and Exhibition','IADC','Energy','Doha','Andaz Doha by Hyatt','In-person','Paid','US$1,000 member, US$1,250 non-member on the official site','2027-10-05','2027-10-06','https://iadc.org/event/iadc-drilling-middle-east-2027-conference-exhibition/','assets/covers/energy.jpg','2026-12-22T13:54:04.088Z','verified'),
('Cityscape Qatar','Informa','Business','Doha','Doha Exhibition and Convention Center (DECC)','In-person',null,null,'2027-10-12','2027-10-14','https://www.cityscape-events.com/qatar/invest/why-invest-in-qatar/','assets/covers/business.jpg','2026-12-22T13:54:04.088Z','verified')
on conflict (url) do update set
  title = excluded.title, organizer = excluded.organizer, field = excluded.field,
  city = excluded.city, venue = excluded.venue, format = excluded.format,
  entry_type = excluded.entry_type, price_note = excluded.price_note,
  start_date = excluded.start_date, end_date = excluded.end_date, cover = excluded.cover;

-- Seed site content
insert into public.site_content_qatar (key, value) values
('announcement','Every conference on this list is in Qatar.'),
('heroTitle','Conferences in Qatar, in one place.'),
('heroSub','Upcoming conferences in Doha and across Qatar, from technology and business to health, energy and education. Every conference is checked on the official organizer page. Filter by field, pick one and register on the official site.'),
('aboutTitle','About Syeda''s Research Academy'),
('aboutBody','Syeda''s Research Academy collects upcoming conferences in Qatar in one simple list, so you can compare them and pick the right one without searching ten different sites.

Every conference here is checked on the official organizer page for its dates, venue and city in Qatar before it is listed. We do not organize conferences and we do not sell tickets. When you tap a conference, it opens on the official organizer site, where you register.

Free and paid conferences are both listed. Entry type and price are shown only where the organizer states them on the official page.'),
('contactBody','Have a question about a conference on this list, found a link that is not working, or want a Qatar conference added? Send a message below or email contact@sra.com and it will be checked.'),
('contactEmail','contact@sra.com'),
('footerBlurb','Upcoming conferences in Qatar, from technology and business to health, energy and education, in one list. Every conference links to its official organizer page, where you register.'),
('founderName','Syeda Waniyah Zarrar'),
('founderTitle','Founder of Syeda Research Academy'),
('founderLinkedin','https://www.linkedin.com/in/syeda-waniyah-zarrar/'),
('founderBio','Syeda Waniyah Zarrar is the founder of Syeda Research Academy. Public sources identify her with Syeda''s Research Academy Cohort 1, a structured research programme that helps students start research with a clear roadmap, build research skills, work through ideation, and finish with a research outcome for their CV or portfolio.

Cureus lists her with the Department of Pharmacy, BSc Pharmacy, at Qatar University in Doha. Qatar Tribune lists her as valedictorian for Cambridge A-Level Science at TNG Al Wakra Secondary, Class of 2024.'),
('seoTitle','Conferences in Qatar 2027 | Syeda''s Research Academy'),
('seoDescription','Browse upcoming conferences in Qatar. Verified dates, venues in Doha, organizers and official registration links, in one list from Syeda''s Research Academy.')
on conflict (key) do update set value = excluded.value, updated_at = now();
