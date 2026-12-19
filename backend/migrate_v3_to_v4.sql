-- Existing US V3 backend only. Adds the new cosmetic arcade game to the allowlist; no balance changes.
begin;
create or replace function jg_us_private.game(p_game text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); label_text text; today date:=(now() at time zone 'UTC')::date;
begin
 label_text:=case p_game when 'memory' then 'Memory Match' when 'math' then 'Number Rush' when 'sequence' then 'Next Up' when 'word' then 'Word Shuffle' when 'color' then 'Color Clash' when 'trivia' then 'USA Quiz' when 'tower' then 'Shadow Siege' else null end;
 if label_text is null then raise exception 'Unknown game'; end if;
 perform 1 from jg_us_private.accounts where uid=u for update;
 if exists(select 1 from jg_us_private.accounts where uid=u and play_day=today and today_plays>=20) then raise exception 'Daily reward limit reached'; end if;
 if exists(select 1 from jg_us_private.ledger where uid=u and kind='coins' and amount=25 and at>now()-interval '2 seconds') then raise exception 'Try again in a few seconds'; end if;
 update jg_us_private.accounts set coins=coins+25,plays=plays+1,today_plays=case when play_day=today then today_plays+1 else 1 end,play_day=today where uid=u;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,label_text,'coins',25);
end $$;
commit;
