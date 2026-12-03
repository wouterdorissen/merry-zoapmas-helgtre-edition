create extension if not exists pgcrypto;

create table if not exists public.game_runtime (
  id boolean primary key default true check (id),
  locations jsonb not null default '{"start":{"lat":51.06092459217676,"lng":5.388069968507138},"bak":{"lat":51.059433200548426,"lng":5.388986841481111},"marijn":{"lat":51.056093802745416,"lng":5.395158603578701},"kerk":{"lat":51.055910264920676,"lng":5.383995471811771},"swa":{"lat":51.05869408225439,"lng":5.383086309628383},"terdolen":{"lat":51.064842244289615,"lng":5.388253463744717},"eikendreef":{"lat":51.06243891908565,"lng":5.38663160720626},"eikendreef_hunt":{"lat":51.06257060543755,"lng":5.3858958401709245},"sporthal":null}'::jsonb,
  hunt_started_at timestamptz,
  hunt_winner_id uuid,
  updated_at timestamptz not null default now()
);

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  session_token uuid not null unique default gen_random_uuid(),
  name text not null unique check (char_length(name) between 1 and 30),
  score integer not null default 0,
  stage_index integer not null default 0 check (stage_index between 0 and 8),
  completed_stages integer not null default 0,
  phase text not null default 'navigate',
  active_question_index integer,
  question_starts_at timestamptz,
  question_ends_at timestamptz,
  quiz_complete boolean not null default false,
  last_result jsonb,
  penalty_notice jsonb,
  last_lat double precision,
  last_lng double precision,
  last_accuracy double precision,
  last_location_at timestamptz,
  registered_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.quiz_questions (
  stage_index integer not null,
  question_index integer not null,
  question text not null,
  options jsonb not null,
  correct_answer integer not null,
  primary key (stage_index, question_index)
);

create table if not exists public.quiz_runs (
  stage_index integer not null,
  question_index integer not null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  first_correct_player_id uuid references public.players(id) on delete set null,
  primary key (stage_index, question_index)
);

create table if not exists public.score_events (
  id bigint generated always as identity primary key,
  player_id uuid not null references public.players(id) on delete cascade,
  stage_index integer,
  event_type text not null,
  points integer not null default 0,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  player_id uuid references public.players(id) on delete set null,
  event_type text not null,
  message text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.game_events (
  id bigint generated always as identity primary key,
  topic text not null default 'game',
  created_at timestamptz not null default now()
);

insert into public.game_runtime(id) values (true) on conflict (id) do nothing;

insert into public.quiz_questions(stage_index,question_index,question,options,correct_answer) values
(3,0,'In welk jaar begon de bouw van de huidige Sint-Trudokerk van Helchteren?','["1875","1890","1905","1911"]',1),
(3,1,'In welk jaar fuseerden Houthalen en Helchteren?','["1965","1971","1977","1983"]',2),
(3,2,'In welk jaar verloor het oude gemeentehuis van Helchteren zijn functie door de gemeentefusie?','["1961","1970","1977","1992"]',2),
(3,3,'Waarvoor werd de roepsteen vroeger gebruikt?','["Om graan te wegen","Om nieuws door de belleman bekend te maken","Om recht te spreken","Om paarden vast te binden"]',1),
(3,4,'Hoeveel kost voorlopig één Duvel in het Torenhof?','["€3,20","€3,50","€4,00","€4,50"]',2),
(3,5,'Hoeveel kost een filet pur in Den Noordkant?','["€32,40","€37,90","€42,40","€47,50"]',2),
(5,0,'Uit welk jaar dateert de eerste bekende vermelding van Ter Dolen?','["1182","1282","1382","1482"]',1),
(5,1,'Welke functie had Ter Dolen in de middeleeuwen voor de abten van Sint-Truiden?','["Muntslagerij","Zomerresidentie en toevluchtsoord","Gevangenis","Jachtopslagplaats"]',1),
(5,2,'Uit welke eeuw dateert het huidige kasteel van Ter Dolen?','["14de eeuw","15de eeuw","16de eeuw","18de eeuw"]',2),
(5,3,'In welk jaar opende de moderne brouwerij Ter Dolen?','["1977","1988","1994","2001"]',2),
(5,4,'Hoe groot is de capaciteit van de brouwketel van Ter Dolen per brouwsel?','["10 hectoliter","15 hectoliter","25 hectoliter","50 hectoliter"]',2)
on conflict (stage_index,question_index) do update set question=excluded.question,options=excluded.options,correct_answer=excluded.correct_answer;

alter table public.game_runtime enable row level security;
alter table public.players enable row level security;
alter table public.quiz_questions enable row level security;
alter table public.quiz_runs enable row level security;
alter table public.score_events enable row level security;
alter table public.audit_log enable row level security;
alter table public.game_events enable row level security;

drop policy if exists "Realtime game signals" on public.game_events;
create policy "Realtime game signals" on public.game_events for select to anon using (true);
grant select on public.game_events to anon;

create or replace function public.is_leader(p_pin text) returns boolean
language sql stable security definer set search_path=public
as $$ select encode(extensions.digest(coalesce(p_pin,''),'sha256'),'hex')='57b489ee604a78fabfd9d0b22130d3bcffc1b7c6bdb1a08251f4f48c82368bed' $$;

create or replace function public.emit_game_event(p_topic text default 'game') returns void
language sql security definer set search_path=public
as $$ insert into game_events(topic) values (p_topic); $$;

create or replace function public.player_rank(p_score integer) returns jsonb
language sql immutable
as $$ select case when p_score<10 then '{"icon":"🥴","name":"0.0 slecht zoaperke"}'::jsonb when p_score<30 then '{"icon":"💧","name":"Spavela-inker"}'::jsonb when p_score<50 then '{"icon":"🍽️","name":"Dagschotel"}'::jsonb when p_score<70 then '{"icon":"🍺","name":"Halve laiter"}'::jsonb when p_score<100 then '{"icon":"😈","name":"Team Duvel"}'::jsonb else '{"icon":"🏆","name":"Top Classic Zoaper"}'::jsonb end $$;

create or replace function public.stage_key(p_stage integer) returns text
language sql immutable
as $$ select (array['start','bak','marijn','kerk','swa','terdolen','eikendreef','sporthal'])[p_stage+1] $$;

create or replace function public.game_snapshot(p_player_id uuid default null,p_session_token uuid default null,p_leader_pin text default null) returns jsonb
language plpgsql security definer set search_path=public
as $$
declare v_leader boolean:=is_leader(p_leader_pin);v_valid boolean:=false;v_players jsonb;v_runtime game_runtime;
begin
 if p_player_id is not null then select exists(select 1 from players where id=p_player_id and session_token=p_session_token) into v_valid;end if;
 if not v_leader and not v_valid then raise exception 'Ongeldige sessie';end if;
 select * into v_runtime from game_runtime where id=true;
 select coalesce(jsonb_agg(row_data order by (row_data->>'score')::int desc,row_data->>'name'),'[]'::jsonb) into v_players from (
  select jsonb_strip_nulls(jsonb_build_object(
   'id',p.id,'name',p.name,'score',p.score,'stageIndex',p.stage_index,'completedStages',p.completed_stages,'phase',
   case when p.phase='countdown' and now()>=p.question_starts_at then 'question' when p.phase='question' and now()>=p.question_ends_at then 'result' when p.phase='hunt_countdown' and now()>=p.question_starts_at then 'hunt' else p.phase end,
   'activeQuestionIndex',p.active_question_index,'questionStartsAt',extract(epoch from p.question_starts_at)*1000,'questionEndsAt',extract(epoch from p.question_ends_at)*1000,
   'quizComplete',p.quiz_complete,'lastResult',case when p.phase='question' and now()>=p.question_ends_at then '{"correct":false,"points":0,"message":"De tijd is om."}'::jsonb else p.last_result end,
   'penaltyNotice',p.penalty_notice,'rank',player_rank(p.score),
   'lastLocation',case when v_leader and p.last_lat is not null then jsonb_build_object('lat',p.last_lat,'lng',p.last_lng,'accuracy',p.last_accuracy,'at',extract(epoch from p.last_location_at)*1000) end,
   'results',case when v_leader then (select coalesce(jsonb_agg(jsonb_build_object('stageId',s.stage_index,'points',s.points,'type',s.event_type,'details',s.details,'answeredAt',extract(epoch from s.created_at)*1000) order by s.id),'[]'::jsonb) from score_events s where s.player_id=p.id) end,
   'question',case when p.phase in ('countdown','question') then (select q.question from quiz_questions q where q.stage_index=p.stage_index and q.question_index=p.active_question_index) end,
   'options',case when p.phase in ('countdown','question') then (select q.options from quiz_questions q where q.stage_index=p.stage_index and q.question_index=p.active_question_index) end
  )) row_data from players p
 ) x;
 return jsonb_build_object('players',v_players,'playerCount',jsonb_array_length(v_players),'locations',v_runtime.locations,'huntRun',jsonb_build_object('startsAt',extract(epoch from v_runtime.hunt_started_at)*1000,'winnerId',v_runtime.hunt_winner_id),
  'quizRuns',(select coalesce(jsonb_object_agg(stage_index||'-'||question_index,jsonb_build_object('stageIndex',stage_index,'questionIndex',question_index,'startsAt',extract(epoch from starts_at)*1000,'endsAt',extract(epoch from ends_at)*1000,'firstCorrectPlayerId',first_correct_player_id)),'{}'::jsonb) from quiz_runs),
  'auditLog',case when v_leader then (select coalesce(jsonb_agg(jsonb_build_object('id',id,'at',extract(epoch from created_at)*1000,'type',event_type,'message',message,'playerId',player_id) order by id desc),'[]'::jsonb) from audit_log) end);
end $$;

create or replace function public.register_player(p_name text) returns jsonb
language plpgsql security definer set search_path=public
as $$
declare p players;
begin
 insert into players(name) values (left(trim(p_name),30)) returning * into p;
 insert into audit_log(player_id,event_type,message) values(p.id,'register',p.name||' registreerde zich');
 perform emit_game_event('register');
 return jsonb_build_object('id',p.id,'sessionToken',p.session_token,'name',p.name);
exception when unique_violation then raise exception 'Deze naam is al geregistreerd';
end $$;

create or replace function public.player_action(p_player_id uuid,p_session_token uuid,p_action text,p_payload jsonb default '{}'::jsonb) returns jsonb
language plpgsql security definer set search_path=public
as $$
declare p players;r game_runtime;v_stage integer;v_points integer:=0;v_distance double precision;v_q quiz_questions;v_run quiz_runs;v_correct boolean;v_bonus integer:=0;v_result jsonb;
begin
 select * into p from players where id=p_player_id and session_token=p_session_token for update;if not found then raise exception 'Deze browser is niet gekoppeld aan deze deelnemer';end if;
 select * into r from game_runtime where id=true for update;v_stage:=p.stage_index;
 if p.phase='countdown' and now()>=p.question_starts_at then update players set phase='question' where id=p.id; p.phase:='question'; end if;
 if p.phase='hunt_countdown' and now()>=p.question_starts_at then update players set phase='hunt' where id=p.id; p.phase:='hunt'; end if;
 if p.phase='question' and now()>=p.question_ends_at then
  v_result:=jsonb_build_object('correct',false,'points',0,'quizComplete',p.active_question_index=(select max(question_index) from quiz_questions where stage_index=v_stage),'message','De tijd is om.');
  update players set phase='result',last_result=v_result,quiz_complete=(v_result->>'quizComplete')::boolean,completed_stages=case when (v_result->>'quizComplete')::boolean then greatest(completed_stages,v_stage+1) else completed_stages end where id=p.id;
  insert into score_events(player_id,stage_index,event_type,points,details) values(p.id,v_stage,'timeout',0,jsonb_build_object('question',p.active_question_index));
  perform emit_game_event('timeout'); return game_snapshot(p.id,p.session_token,null);
 end if;
 if p_action='update_location' then update players set last_lat=(p_payload->>'lat')::float,last_lng=(p_payload->>'lng')::float,last_accuracy=(p_payload->>'accuracy')::float,last_location_at=now(),updated_at=now() where id=p.id;return game_snapshot(p.id,p.session_token,null);end if;
 if p_action='arrive' then
  if p.phase<>'navigate' then raise exception 'Deze stop is al gestart';end if;
  if coalesce((p_payload->>'testBypass')::boolean,false)=false then
   if r.locations->stage_key(v_stage) is null then raise exception 'Deze locatie is nog niet ingesteld';end if;
   if p_payload->>'lat' is null then raise exception 'GPS-locatie is nodig om in te checken';end if;
   v_distance:=6371000*2*asin(sqrt(power(sin(radians(((r.locations->stage_key(v_stage)->>'lat')::float-(p_payload->>'lat')::float)/2)),2)+cos(radians((p_payload->>'lat')::float))*cos(radians((r.locations->stage_key(v_stage)->>'lat')::float))*power(sin(radians(((r.locations->stage_key(v_stage)->>'lng')::float-(p_payload->>'lng')::float)/2)),2)));
   if v_distance>15 then raise exception 'Je bent nog % meter van de locatie. Inchecken kan binnen 15 meter.',round(v_distance);end if;
  end if;
  update players set phase=case when v_stage in(3,5) then 'waiting' when v_stage=2 then 'waiting_manual' when v_stage=6 then case when r.hunt_started_at is null then 'waiting_hunt' when r.hunt_winner_id is not null then 'result' when now()<r.hunt_started_at then 'hunt_countdown' else 'hunt' end else 'challenge' end,
   last_result=case when v_stage=6 and r.hunt_winner_id is not null then '{"correct":false,"points":0,"message":"De fles is al gevonden. Ga verder op de route."}'::jsonb else last_result end,
   last_lat=coalesce((p_payload->>'lat')::float,last_lat),last_lng=coalesce((p_payload->>'lng')::float,last_lng),last_accuracy=coalesce((p_payload->>'accuracy')::float,last_accuracy),last_location_at=case when p_payload->>'lat' is not null then now() else last_location_at end,updated_at=now() where id=p.id;
  insert into audit_log(player_id,event_type,message) values(p.id,'arrival',p.name||' checkte in bij stap '||(v_stage+1));
 elsif p_action='complete' then
  if p.phase<>'challenge' then raise exception 'De opdracht is nog niet actief';end if;v_points:=case when v_stage=1 then 10 else 0 end;
  v_result:=jsonb_build_object('correct',true,'points',v_points,'message',case when v_stage=0 then 'Je bent vertrokken. Volg het kompas naar de volgende locatie.' when v_stage=1 then 'Gevonden! +10 punten. Ga verder op de route.' when v_stage=7 then 'Je hebt de volledige route voltooid!' else 'Ga verder.' end);
  update players set score=score+v_points,phase='result',completed_stages=greatest(completed_stages,v_stage+1),last_result=v_result,updated_at=now() where id=p.id;
  insert into score_events(player_id,stage_index,event_type,points) values(p.id,v_stage,'complete',v_points);
 elsif p_action='continue' then
  if p.phase<>'result' then raise exception 'Rond eerst deze stop af';end if;
  if v_stage=6 then update players set phase='finished',completed_stages=greatest(completed_stages,7) where id=p.id;
  elsif v_stage in(3,5) and not p.quiz_complete then update players set phase='waiting',last_result=null,question_starts_at=null,question_ends_at=null where id=p.id;
  else update players set stage_index=stage_index+1,phase=case when stage_index+1>=8 then 'finished' else 'navigate' end,last_result=null,active_question_index=null,quiz_complete=false,question_starts_at=null,question_ends_at=null where id=p.id;end if;
 elsif p_action='test_manual' then
  if v_stage<>2 or p.phase<>'waiting_manual' then raise exception 'Deze teststap is niet beschikbaar';end if;
  update players set phase='result',completed_stages=greatest(completed_stages,3),last_result='{"correct":true,"points":0,"message":"Basketstop afgerond in testmodus."}' where id=p.id;
  insert into score_events(player_id,stage_index,event_type,points,details) values(p.id,2,'test',0,'{"test":true}');
 elsif p_action='sync_phase' then
  null;
 elsif p_action='timeout' then
  null;
 elsif p_action='answer' then
  if p.phase<>'question' or now()>=p.question_ends_at then raise exception 'De vraag is niet actief';end if;
  select * into v_q from quiz_questions where stage_index=v_stage and question_index=p.active_question_index;select * into v_run from quiz_runs where stage_index=v_stage and question_index=p.active_question_index for update;
  v_correct:=(p_payload->>'answer')::int=v_q.correct_answer;if v_correct and v_run.first_correct_player_id is null then update quiz_runs set first_correct_player_id=p.id where stage_index=v_stage and question_index=p.active_question_index;v_bonus:=5;end if;v_points:=case when v_correct then 10+v_bonus else 0 end;
  v_result:=jsonb_build_object('correct',v_correct,'points',v_points,'quizComplete',p.active_question_index=(select max(question_index) from quiz_questions where stage_index=v_stage),'message',case when v_correct and v_bonus=5 then 'Juist! Je was de eerste: 10 + 5 bonuspunten.' when v_correct then 'Juist! +10 punten.' else 'Helaas, dat was niet juist.' end);
  update players set score=score+v_points,phase='result',quiz_complete=(v_result->>'quizComplete')::boolean,last_result=v_result,completed_stages=case when (v_result->>'quizComplete')::boolean then greatest(completed_stages,v_stage+1) else completed_stages end where id=p.id;
  insert into score_events(player_id,stage_index,event_type,points,details) values(p.id,v_stage,'answer',v_points,jsonb_build_object('question',p.active_question_index,'correct',v_correct,'bonus',v_bonus));
 else raise exception 'Onbekende actie';end if;
 perform emit_game_event(p_action);return game_snapshot(p.id,p.session_token,null);
end $$;

create or replace function public.leader_action(p_pin text,p_action text,p_payload jsonb default '{}'::jsonb) returns jsonb
language plpgsql security definer set search_path=public
as $$
declare p players;v_player_id uuid:=(p_payload->>'playerId')::uuid;v_stage integer;v_index integer;v_start timestamptz;v_points integer;v_name text;
begin
 if not is_leader(p_pin) then raise exception 'Ongeldige spelleidercode';end if;
 if p_action='penalty' then update players set score=score-5,penalty_notice=jsonb_build_object('id',gen_random_uuid(),'at',extract(epoch from now())*1000,'message','5 strafpunten toegekend door de spelleiding.') where id=v_player_id returning * into p;insert into score_events(player_id,event_type,points) values(v_player_id,'penalty',-5);insert into audit_log(player_id,event_type,message) values(v_player_id,'penalty',p.name||' kreeg 5 strafpunten');
 elsif p_action='adjust_score' then v_points:=(p_payload->>'delta')::int;update players set score=score+v_points where id=v_player_id returning * into p;insert into score_events(player_id,event_type,points,details) values(v_player_id,'manual',v_points,jsonb_build_object('note',p_payload->>'note'));
 elsif p_action='set_player_stage' then v_stage:=(p_payload->>'stageIndex')::int;update players set stage_index=v_stage,phase='navigate',last_result=null,active_question_index=null,question_starts_at=null,question_ends_at=null,quiz_complete=false where id=v_player_id;
 elsif p_action='reset_player' then update players set score=0,stage_index=0,completed_stages=0,phase='navigate',last_result=null,active_question_index=null,question_starts_at=null,question_ends_at=null,quiz_complete=false,penalty_notice=null where id=v_player_id;
 elsif p_action='award_basket' then v_points:=greatest(0,least(5,(p_payload->>'goals')::int))*10;update players set score=score+v_points,phase='result',completed_stages=greatest(completed_stages,3),last_result=jsonb_build_object('correct',true,'points',v_points,'message',((p_payload->>'goals')::int)||' van de 5 worpen raak: +'||v_points||' punten.') where id=v_player_id returning * into p;insert into score_events(player_id,stage_index,event_type,points,details) values(v_player_id,2,'basket',v_points,jsonb_build_object('goals',(p_payload->>'goals')::int));
 elsif p_action='start_quiz' then v_stage:=(p_payload->>'stageIndex')::int;select coalesce(max(question_index)+1,0) into v_index from quiz_runs where stage_index=v_stage;if v_index>(select max(question_index) from quiz_questions where stage_index=v_stage) then raise exception 'Alle vragen van deze quiz zijn afgerond';end if;v_start:=now()+interval '5 seconds';insert into quiz_runs values(v_stage,v_index,v_start,v_start+interval '20 seconds',null);update players set phase='countdown',last_result=null,quiz_complete=false,active_question_index=v_index,question_starts_at=v_start,question_ends_at=v_start+interval '20 seconds' where stage_index=v_stage and phase in('waiting','countdown','question','result');
 elsif p_action='cancel_quiz' then v_stage:=(p_payload->>'stageIndex')::int;select max(question_index) into v_index from quiz_runs where stage_index=v_stage;delete from quiz_runs where stage_index=v_stage and question_index=v_index;update players set phase='waiting',active_question_index=null,question_starts_at=null,question_ends_at=null where stage_index=v_stage and phase in('countdown','question');
 elsif p_action='start_hunt' then v_start:=now()+interval '10 seconds';update game_runtime set hunt_started_at=v_start,hunt_winner_id=null,updated_at=now() where id=true;update players set phase='hunt_countdown',question_starts_at=v_start where stage_index=6 and phase='waiting_hunt';
 elsif p_action='award_hunt' then select name into v_name from players where id=v_player_id;update game_runtime set hunt_winner_id=v_player_id where id=true;update players set score=score+case when id=v_player_id then 20 else 0 end,phase='result',completed_stages=greatest(completed_stages,7),last_result=jsonb_build_object('correct',id=v_player_id,'points',case when id=v_player_id then 20 else 0 end,'message',case when id=v_player_id then 'Jij vond de fles als eerste: +20 punten!' else v_name||' vond de fles als eerste.' end) where stage_index=6 and phase in('hunt','hunt_countdown');insert into score_events(player_id,stage_index,event_type,points) values(v_player_id,6,'hunt',20);
 elsif p_action='end_game' then update players set phase='finished' where true;insert into audit_log(event_type,message) values('end_game','De spelleiding beëindigde het spel');perform emit_game_event(p_action);return game_snapshot(null,null,p_pin);
 elsif p_action='reset_game' then if p_payload->>'confirm'<>'VERWIJDER ALLES' then raise exception 'Bevestiging ontbreekt';end if;delete from score_events where true;delete from audit_log where true;delete from quiz_runs where true;delete from players where true;update game_runtime set hunt_started_at=null,hunt_winner_id=null,updated_at=now() where id=true;perform emit_game_event(p_action);return game_snapshot(null,null,p_pin);
 else raise exception 'Onbekende actie';end if;
 insert into audit_log(player_id,event_type,message) values(v_player_id,p_action,'Spelleiding: '||p_action);perform emit_game_event(p_action);return game_snapshot(null,null,p_pin);
end $$;

grant execute on function public.register_player(text) to anon;
grant execute on function public.game_snapshot(uuid,uuid,text) to anon;
grant execute on function public.player_action(uuid,uuid,text,jsonb) to anon;
grant execute on function public.leader_action(text,text,jsonb) to anon;

do $$ begin alter publication supabase_realtime add table public.game_events; exception when duplicate_object then null; end $$;
