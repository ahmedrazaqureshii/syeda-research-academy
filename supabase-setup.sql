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

-- Student-allowed conferences added 2026-12-22
insert into public.conferences_qatar (title, organizer, field, city, venue, format, entry_type, price_note, start_date, end_date, url, cover, added_at, source) values
('Annual Research Forum 2027','Sidra Medicine','Health','Doha','Sidra Medicine','In-person',null,null,'2027-01-21','2027-01-21','https://www.sidra.org/events/annual-research-forum-2027/','assets/covers/health.jpg','2026-12-22T14:46:00Z','verified'),
('Sidra Medicine Trainees Annual Research Symposium 2027','Sidra Medicine','Health','Doha','Sidra Medicine','In-person',null,null,'2027-01-27','2027-01-27','https://www.sidra.org/events/stars-2027/','assets/covers/health.jpg','2026-12-22T14:46:00Z','verified'),
('MUN@NIA 2027','Newton International Academy','Education','Barwa City','Newton International Academy, Barwa City','In-person',null,null,'2027-02-04','2027-02-05','https://munnia.framer.website/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('5th Surgical Annual Research Day (SARD)','Sidra Medicine','Health','Doha','Sidra Medicine Main Auditorium','In-person','Free','Free for students, 20 seats only','2027-02-04','2027-02-04','https://www.sidra.org/events/5th-surgical-annual-research-day-sard/','assets/covers/health.jpg','2026-12-22T14:46:00Z','verified'),
('Doha Model United Nations 2027','Qatar Foundation Pre-University Education','Education','Doha','Qatar Academy Sidra','In-person',null,'Invitation only','2027-04-16','2027-04-17','https://events.pue.qa/events/2027/doha-model-united-nations-2027/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('HASMUN II','Hartford American School','Education','Doha','Hartford American School, Al Thumama','In-person',null,null,'2027-01-22','2027-01-23','https://www.instagram.com/p/DgxJN_oNocz/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('DBSMUN''27','Doha British School Ain Khaled','Education','Doha','Doha British School, Ain Khaled','In-person',null,null,'2027-01-29','2027-01-30','https://www.instagram.com/p/Dgxe6wEB9Cv/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('PISQMUN ''27','Pakistan International School Qatar','Education','Doha','Pakistan International School Qatar','In-person',null,null,'2027-01-29','2027-01-30','https://www.instagram.com/reel/DfpAuSUtN3X/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('MIS Medical Conference','Mesaieed International School','Health','Mesaieed','Mesaieed International School Secondary','In-person',null,null,'2027-02-06','2027-02-06','https://www.instagram.com/reel/DgXTsQ-IS6X/','assets/covers/health.jpg','2026-12-22T14:46:00Z','verified'),
('TEDxYouth@NIA ''27','Newton International Academy','Education','Lusail','Newton International Academy, Lusail','In-person',null,null,'2027-03-27','2027-03-27','https://newtonschools.sch.qa/innovative-programme/tedx/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Computer Networks and Cyber Security (ICCNC 2027)','USRS','Technology','Al Wakrah','TIME Rako Hotel, Mesaieed Road, Al Wakrah','In-person','Paid','Students US$199 to 279','2027-01-06','2027-01-06','https://www.usrsociety.org/conferences/international-conference-on-computer-networks-and-cyber-security-al-wakrah-qatar-6th-january-2027/','assets/covers/technology.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Hydrology and Watershed Management (ICHWM 2027)','Science Guru','Engineering','Al Wakrah','TIME Rako Hotel, Mesaieed Road, Al Wakrah','In-person','Paid','Students US$300 to 350','2027-01-08','2027-01-08','https://www.scienceguru.org/conferences/international-conference-on-hydrology-and-watershed-management-al-wakrah-qatar-8th-january-2027/','assets/covers/engineering.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Renewable Energy and Smart Power Systems (ICRESPS 2027)','Science Guru','Energy','Doha','Mövenpick Hotel Doha, Corniche Road','In-person','Paid','Students US$300 to 350','2027-01-10','2027-01-10','https://www.scienceguru.org/conferences/international-conference-on-renewable-energy-and-smart-power-systems-al-rayyan-qatar-10th-january-2027/','assets/covers/energy.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Petroleum Engineering and Refinery (ICPER 2027)','IGRNet','Energy','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Student US$230','2027-01-21','2027-01-22','https://www.igrnet.org/conferences/international-conference-on-petroleum-engineering-and-refinery-doha-qatar-21st-january-2027/','assets/covers/energy.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Leadership Strategies and Enterprise Competitiveness (ICLSEC 2027)','ICLBM','Business','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Students US$250 to 280','2027-02-04','2027-02-05','https://www.iclbm.com/conferences/international-conference-on-leadership-strategies-and-enterprise-competitiveness-doha-qatar-4th-february-2027/','assets/covers/business.jpg','2026-12-22T14:46:00Z','verified'),
('World Conference on Artificial Intelligence, Data Intelligence and Quantum Engineering (WCAIDIQE 2027)','WRFER','Technology','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Student US$330','2027-02-12','2027-02-13','https://www.wrfer.org/conferences/world-conference-on-artificial-intelligence-data-intelligence-and-quantum-engineering-doha-qatar-12th-february-2027/','assets/covers/technology.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Business Management and Strategic Innovation (ICBMSI 2027)','Science Guru','Business','Al Wakrah','TIME Rako Hotel, Mesaieed Road, Al Wakrah','In-person','Paid','Students US$300 to 350','2027-03-06','2027-03-06','https://www.scienceguru.org/conferences/international-conference-on-business-management-and-strategic-innovation-al-wakrah-qatar-6th-march-2027/','assets/covers/business.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on AI-Powered Universities, Digital Credentials and Lifelong Learning (ICAUDCLL 2027)','IASTEM','Education','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Students US$250 to 270','2027-04-10','2027-04-11','https://www.iastem.org/conferences/international-conference-on-ai-powered-universities-digital-credentials-and-lifelong-learning-doha-qatar-10th-april-2027/','assets/covers/education.jpg','2026-12-22T14:46:00Z','verified'),
('Global Conference on Digital Business Ecosystems, AI Finance and Economic Competitiveness (GCDBEAFEC 2027)','IASTEM','Finance','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Students US$250 to 270','2027-04-10','2027-04-11','https://www.iastem.org/conferences/global-conference-on-digital-business-ecosystems-ai-finance-and-economic-competitiveness-doha-qatar-10th-april-2027/','assets/covers/finance.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Clinical Foundation Models, Agentic Healthcare and Automated Diagnostics (ICCFMAHAD 2027)','IASTEM','Health','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Students US$250 to 270','2027-04-10','2027-04-11','https://www.iastem.org/conferences/international-conference-on-clinical-foundation-models-agentic-healthcare-and-automated-diagnostics-doha-qatar-10th-april-2027/','assets/covers/health.jpg','2026-12-22T14:46:00Z','verified'),
('International Conference on Climate Change and Regional Environmental Planning (ICCCREP 2027)','ISFECC','Energy','Doha','Radisson Blu Hotel, C Ring Road','In-person','Paid','Students US$360 to 390','2027-04-19','2027-04-20','https://www.isfecc.org/conferences/international-conference-on-climate-change-and-regional-environmental-planning-doha-qatar-19th-april-2027/','assets/covers/energy.jpg','2026-12-22T14:46:00Z','verified'),
('Global Conference on Green Technology and Industrial Sustainability (GCGTIS 2027)','GISTR','Energy','Doha','Mövenpick Hotel Doha, Corniche Road','In-person','Paid','Students US$350 to 380','2027-05-03','2027-05-04','https://www.gistr.org/conferences/global-conference-on-green-technology-and-industrial-sustainability-al-rayyan-qatar-3rd-may-2027/','assets/covers/energy.jpg','2026-12-22T14:46:00Z','verified')
on conflict (url) do update set title=excluded.title, organizer=excluded.organizer, field=excluded.field, city=excluded.city, venue=excluded.venue, format=excluded.format, entry_type=excluded.entry_type, price_note=excluded.price_note, start_date=excluded.start_date, end_date=excluded.end_date, cover=excluded.cover;
select count(*) as conferences_total from public.conferences_qatar;
