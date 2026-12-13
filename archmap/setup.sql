-- 답사지도: Supabase 설정 (SQL Editor에 통째로 붙여 넣고 Run)
-- 표 3개: 건축물(places), 후기(reviews), 사진(photos)
create table if not exists places  (id text primary key, data jsonb not null, created_at timestamptz not null default now());
create table if not exists reviews (id text primary key, data jsonb not null, created_at timestamptz not null default now());
create table if not exists photos  (id text primary key, data jsonb not null, created_at timestamptz not null default now());

-- 누구나 읽고 새로 올릴 수 있음. 고치기·지우기는 관리자가 Supabase 화면(Table Editor)에서만.
alter table places  enable row level security;
alter table reviews enable row level security;
alter table photos  enable row level security;
create policy "모두 읽기" on places  for select using (true);
create policy "모두 읽기" on reviews for select using (true);
create policy "모두 읽기" on photos  for select using (true);
create policy "새로 올리기" on places  for insert with check (octet_length(data::text) < 20000);
create policy "새로 올리기" on reviews for insert with check (octet_length(data::text) < 20000);
create policy "새로 올리기" on photos  for insert with check (octet_length(data::text) < 2000);
grant select, insert on places, reviews, photos to anon, authenticated;

-- 사진 보관함: 공개, 한 장 5MB 이하 JPEG만
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 5242880, array['image/jpeg'])
on conflict (id) do nothing;
create policy "사진 올리기" on storage.objects for insert to anon, authenticated with check (bucket_id = 'photos');

-- 처음 들어가 있는 건축물 18곳
insert into places (id, data) values
  ('ronchamp', '{"name":"롱샹 성당","en":"Notre-Dame du Haut","arch":"르 코르뷔지에","year":1955,"type":"종교","region":"유럽","city":"프랑스 롱샹","lat":47.7046,"lon":6.6206,"look":["두꺼운 남쪽 벽의 깊이가 다른 창","지붕과 벽 사이 틈으로 들어오는 띠 모양의 빛"],"tip":"언덕 위에 있어 주차장에서 걸어 올라가야 해요."}'::jsonb),
  ('savoye', '{"name":"빌라 사보아","en":"Villa Savoye","arch":"르 코르뷔지에","year":1931,"type":"주거","region":"유럽","city":"프랑스 푸아시","lat":48.9246,"lon":2.0283,"look":["근대건축 5원칙: 필로티, 옥상정원, 자유로운 평면, 수평창, 자유로운 입면","1층에서 옥상까지 이어지는 경사로"],"tip":"파리 근교, 기차로 당일 답사가 가능해요."}'::jsonb),
  ('tourette', '{"name":"라 투레트 수도원","en":"Sainte-Marie de La Tourette","arch":"르 코르뷔지에","year":1960,"type":"종교","region":"유럽","city":"프랑스 에뵈쉬르라르브렐","lat":45.8197,"lon":4.6219,"look":["리듬이 다른 입면의 유리창 분할","성당의 빛 대포(채광구)"],"tip":"리옹에서 가까워요. 수도원 숙박이 가능한지 미리 확인해 보세요."}'::jsonb),
  ('bcnpav', '{"name":"바르셀로나 파빌리온","en":"Barcelona Pavilion","arch":"미스 반 데어 로에","year":1929,"type":"전시","region":"유럽","city":"스페인 바르셀로나","lat":41.3705,"lon":2.15,"look":["흐르는 공간: 벽이 공간을 나누지 않고 이끔","대리석·유리·크롬 기둥의 재료 대비"],"tip":"지금 건물은 1986년에 같은 자리에 다시 지은 것이에요."}'::jsonb),
  ('vals', '{"name":"발스 온천","en":"Therme Vals","arch":"페터 춤토르","year":1996,"type":"공공","region":"유럽","city":"스위스 발스","lat":46.6206,"lon":9.1797,"look":["그 지역에서 나는 편마암을 얇게 켜서 쌓은 벽","천장 틈새로 떨어지는 빛"],"tip":"온천 입장은 시간·인원 제한이 있을 수 있어요."}'::jsonb),
  ('kolumba', '{"name":"콜룸바 미술관","en":"Kolumba","arch":"페터 춤토르","year":2007,"type":"미술관","region":"유럽","city":"독일 쾰른","lat":50.9385,"lon":6.955,"look":["폐허가 된 교회 위에 얹은 회색 벽돌 벽","구멍 뚫린 벽돌 사이로 걸러지는 빛"],"tip":""}'::jsonb),
  ('jmb', '{"name":"베를린 유대인 박물관","en":"Jewish Museum Berlin","arch":"다니엘 리베스킨트","year":2001,"type":"미술관","region":"유럽","city":"독일 베를린","lat":52.502,"lon":13.395,"look":["지그재그 평면과 칼자국 같은 창","비어 있는 공간(보이드)과 홀로코스트 타워"],"tip":""}'::jsonb),
  ('louisiana', '{"name":"루이지애나 현대미술관","en":"Louisiana Museum","arch":"요르겐 보, 빌헬름 볼레르트","year":1958,"type":"미술관","region":"유럽","city":"덴마크 훔레베크","lat":55.969,"lon":12.5428,"look":["정원과 바다를 따라 이어지는 낮은 복도","안과 밖이 번갈아 나타나는 동선"],"tip":"코펜하겐에서 기차로 다녀올 수 있어요."}'::jsonb),
  ('light', '{"name":"빛의 교회","en":"Church of the Light","arch":"안도 다다오","year":1989,"type":"종교","region":"일본","city":"일본 오사카부 이바라키","lat":34.8226,"lon":135.5386,"look":["제단 뒤 벽을 가른 십자형 틈의 빛","노출 콘크리트와 비스듬히 꽂힌 벽"],"tip":"견학은 사전 예약제예요."}'::jsonb),
  ('teshima', '{"name":"데시마 미술관","en":"Teshima Art Museum","arch":"니시자와 류에 · 나이토 레이","year":2010,"type":"미술관","region":"일본","city":"일본 가가와현 데시마","lat":34.487,"lon":134.087,"look":["기둥 없는 얇은 콘크리트 껍질","천장의 두 개의 큰 구멍과 바닥의 물방울"],"tip":"섬으로 가는 배 시간과 관람 예약을 함께 맞춰 보세요."}'::jsonb),
  ('k21', '{"name":"가나자와 21세기 미술관","en":"21st Century Museum Kanazawa","arch":"SANAA","year":2004,"type":"미술관","region":"일본","city":"일본 이시카와현 가나자와","lat":36.5609,"lon":136.6582,"look":["앞뒤가 없는 원형 평면","유리 외벽 안에 흩어진 크기가 다른 상자들"],"tip":""}'::jsonb),
  ('smt', '{"name":"센다이 미디어테크","en":"Sendai Mediatheque","arch":"이토 도요","year":2001,"type":"공공","region":"일본","city":"일본 미야기현 센다이","lat":38.2654,"lon":140.8656,"look":["해초처럼 흔들리는 튜브 기둥","얇은 바닥판과 투명한 정면"],"tip":""}'::jsonb),
  ('space', '{"name":"공간 사옥","en":"SPACE Group Building","arch":"김수근","year":1971,"type":"업무","region":"한국","city":"서울 종로구","lat":37.5767,"lon":126.9878,"look":["검은 벽돌과 담쟁이","반층씩 엇갈리며 이어지는 작은 공간들"],"tip":"지금은 미술관(아라리오뮤지엄 인 스페이스)으로 쓰여요."}'::jsonb),
  ('msan', '{"name":"뮤지엄 산","en":"Museum SAN","arch":"안도 다다오","year":2013,"type":"미술관","region":"한국","city":"강원 원주","lat":37.4152,"lon":127.8243,"look":["물의 정원 위에 떠 있는 듯한 파주석 매스","제임스 터렐관의 빛"],"tip":"제임스 터렐관은 별도 시간 예약이 필요할 수 있어요."}'::jsonb),
  ('podo', '{"name":"포도호텔","en":"Podo Hotel","arch":"이타미 준","year":2001,"type":"숙박","region":"한국","city":"제주 서귀포","lat":33.306,"lon":126.388,"look":["제주 초가 마을과 포도송이에서 따온 지붕","낮게 깔린 지붕선과 오름 풍경"],"tip":""}'::jsonb),
  ('salk', '{"name":"솔크 연구소","en":"Salk Institute","arch":"루이스 칸","year":1965,"type":"연구","region":"북미","city":"미국 캘리포니아 라호야","lat":32.8874,"lon":-117.2461,"look":["바다를 향해 열린 대리석 광장과 물길","양쪽으로 마주 선 연구동"],"tip":"건축 투어는 예약으로 운영돼요."}'::jsonb),
  ('fallingwater', '{"name":"낙수장","en":"Fallingwater","arch":"프랭크 로이드 라이트","year":1937,"type":"주거","region":"북미","city":"미국 펜실베이니아","lat":39.906,"lon":-79.468,"look":["폭포 위로 뻗어 나온 캔틸레버 테라스","바위를 그대로 살린 거실 바닥"],"tip":"내부 관람은 예약제 투어로만 가능해요."}'::jsonb),
  ('sydney', '{"name":"시드니 오페라 하우스","en":"Sydney Opera House","arch":"예른 웃손","year":1973,"type":"공연","region":"오세아니아","city":"호주 시드니","lat":-33.8568,"lon":151.2153,"look":["구(球)에서 잘라낸 조각으로 만든 셸 지붕","기단(포디엄)과 지붕의 대비"],"tip":""}'::jsonb)
on conflict (id) do nothing;
