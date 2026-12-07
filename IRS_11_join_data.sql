-- =====================================================================
--  IRS 11 — Dáta pre faktúry na precvičovanie JOIN (PostgreSQL / Supabase)
--  Nadväzuje 1:1 na zjednotenú schému z témy 10 (IRS_10_constraints_schema.sql).
--
--  Počty záznamov (zámerne navrhnuté pre INNER / LEFT / RIGHT / FULL OUTER JOIN):
--    • zakaznik        :  30 riadkov (ID 1–25 majú faktúru · ID 26–30 sú BEZ faktúry)
--    • polozka_cennika :  25 riadkov (ID 1–20 sa predali  · ID 21–25 NEPREDANÉ)
--    • faktura         :  40 riadkov (2026001–2026035 majú položky · 2026036–2026040 PRÁZDNE)
--    • faktura_polozka : 100 riadkov (spája faktúry 2026001–2026035 s položkami 1–20)
--
--  Použitie v Supabase (SQL Editor) alebo na db-fiddle.com (PostgreSQL 16/17):
--    Spusti celý súbor naraz (Ctrl + Enter / Run).
--    ČASŤ 0 vyčistí staré testovacie dáta z témy 10 a nastaví schému aj SERIAL od 1.
-- =====================================================================


-- #####################################################################
--  ČASŤ 0 — RESET A ZJEDNOTENÁ SCHÉMA (rovnaká ako v téme 10)
--  (Ak už tabuľky máš a nechceš ich mazať, spusti namiesto DROP/CREATE
--   len: TRUNCATE faktura_polozka, faktura, polozka_cennika, zakaznik RESTART IDENTITY;)
-- #####################################################################

DROP TABLE IF EXISTS faktura_polozka;
DROP TABLE IF EXISTS faktura;
DROP TABLE IF EXISTS polozka_cennika;
DROP TABLE IF EXISTS zakaznik;

CREATE TABLE zakaznik (
    id      SERIAL PRIMARY KEY,
    meno    VARCHAR(100) NOT NULL,
    email   VARCHAR(100) UNIQUE,
    adresa  VARCHAR(150)
);

CREATE TABLE polozka_cennika (
    id      SERIAL PRIMARY KEY,
    nazov   VARCHAR(100) NOT NULL,
    cena    DECIMAL(8,2) NOT NULL CHECK (cena >= 0)
);

CREATE TABLE faktura (
    id          INT PRIMARY KEY CHECK (id > 0),
    datum       DATE NOT NULL,
    stav        VARCHAR(30) NOT NULL
                DEFAULT 'čaká na zaplatenie'
                CHECK (stav IN ('čaká na zaplatenie', 'zaplatená', 'stornovaná')),
    zakaznik_id INT NOT NULL,
    FOREIGN KEY (zakaznik_id) REFERENCES zakaznik(id)
);

CREATE TABLE faktura_polozka (
    id                  SERIAL PRIMARY KEY,
    faktura_id          INT NOT NULL,
    polozka_cennika_id  INT NOT NULL,
    mnozstvo            INT NOT NULL CHECK (mnozstvo > 0),
    FOREIGN KEY (faktura_id)         REFERENCES faktura(id),
    FOREIGN KEY (polozka_cennika_id) REFERENCES polozka_cennika(id)
);


-- #####################################################################
--  ČASŤ 1 — zakaznik (30 riadkov)
--  ID 1–25: zákazníci s aspoň jednou faktúrou
--  ID 26–30: noví / zatiaľ neaktívni zákazníci BEZ faktúry (pre LEFT/RIGHT JOIN)
-- #####################################################################

INSERT INTO zakaznik (meno, email, adresa) VALUES
    ('Pekáreň Oravan s.r.o.',      'info@oravan.sk',              'Hlavná 12, Námestovo'),
    ('Ľadová Kvapka',              'objednavky@ladovakvapka.sk',  'Priemyselná 3, Dolný Kubín'),
    ('Hotel Oravan',               NULL,                          'Námestie 1, Námestovo'),
    ('Kaviareň Pod Hradom',        'kava@podhradom.sk',           'Podzámocká 8, Oravský Podzámok'),
    ('Stolárstvo Kováč s.r.o.',    'kovac@stolarstvo-orava.sk',   'Trojičné námestie 14, Tvrdošín'),
    ('Autoservis Roháče',          'servis@autorohace.sk',        'Hlavná 55, Zuberec'),
    ('Penzión Medvedica',          'recepcia@medvedica.sk',       'Medvedzie 22, Tvrdošín'),
    ('Kvetinárstvo Lúka',          'kvety@luka-trstena.sk',       'Bernolákova 4, Trstená'),
    ('Cyklocentrum Orava',         'predaj@cykloorava.sk',        'Štúrova 19, Dolný Kubín'),
    ('Pizzeria Napoli Tvrdošín',   'objednavky@napoli-tv.sk',     'Školská 7, Tvrdošín'),
    ('Knihkupectvo Slovo',         NULL,                          'Hviezdoslavovo nám. 6, Námestovo'),
    ('Elektroinštalácie Hudák',    'hudak@elektro-nizna.sk',      'Nová doba 41, Nižná'),
    ('Optika Jasný Pohľad',        'info@jasnypohlad.sk',         'Radlinského 11, Dolný Kubín'),
    ('Reštaurácia Koliba Podbiel', 'koliba@podbiel.sk',           'Hlavná 103, Podbiel'),
    ('Fitko Železo Námestovo',     'trening@fitkozelezo.sk',      'Miestskej polície 5, Námestovo'),
    ('Drevodom Zázrivá s.r.o.',    'obchod@drevodom-zazriva.sk',  'Stred 88, Zázrivá'),
    ('Jazyková škola Lingua',      'kurzy@lingua-dk.sk',          'Alej Slobody 16, Dolný Kubín'),
    ('Lekáreň Sv. Martina',        'lekaren@svmartin-tr.sk',      'Mieru 2, Trstená'),
    ('Syráreň Bača',               NULL,                          'Dolná 31, Zázrivá'),
    ('IT Servis Blesk',            'podpora@itblesk.sk',          'Štúrova 44, Žilina'),
    ('Krajčírstvo Ihla a Niť',     'sijeme@ihlanit.sk',           'Hlavná 29, Nižná'),
    ('Stavebniny Kysuca-Orava',    'sklad@stavebninyko.sk',       'Priemyselná 18, Tvrdošín'),
    ('Fotostudio Moment',          'foto@moment-rk.sk',           'Mostová 9, Ružomberok'),
    ('Záhradníctvo Zelený Raj',    'info@zelenyraj.sk',           'Lúčna 15, Trstená'),
    ('Cukráreň Sladký Sen',        'torty@sladkysen.sk',          'Hlavná 63, Námestovo'),
    -- Zákazníci 26–30: zatiaľ BEZ faktúry
    ('Veterina Labka',             'ambulancia@labka-tv.sk',      'Krásna Hôrka 10, Tvrdošín'),
    ('Pneuservis GumaExpres',      'guma@gumaexpres.sk',          'Obchodná 27, Dolný Kubín'),
    ('Hudobniny Akord',            NULL,                          'Námestie sv. Martina 3, Trstená'),
    ('Horská chata Smrek',         'chata@smrek-rohace.sk',       NULL),
    ('Reklamná agentúra Iskra',    'hello@agenturaiskra.sk',      'Národná 12, Žilina');


-- #####################################################################
--  ČASŤ 2 — polozka_cennika (25 riadkov)
--  ID 1–20: položky použité aspoň na jednej faktúre
--  ID 21–25: zatiaľ NEPREDANÉ položky (pre RIGHT / FULL OUTER JOIN)
-- #####################################################################

INSERT INTO polozka_cennika (nazov, cena) VALUES
    ('hosting',                   49.00),   --  1
    ('logo',                     120.00),   --  2
    ('vizitky',                   35.00),   --  3
    ('správa webu',               60.00),   --  4
    ('doména .sk (1 rok)',        18.00),   --  5
    ('SSL certifikát',            25.00),   --  6
    ('tvorba vizitkovej stránky',350.00),   --  7
    ('firemný e-mail (balík)',    30.00),   --  8
    ('banner na web',             45.00),   --  9
    ('leták A5 (grafika)',        55.00),   -- 10
    ('plagát A3 (grafika)',       70.00),   -- 11
    ('SEO základný audit',       140.00),   -- 12
    ('copywriting (1 strana)',    40.00),   -- 13
    ('správa sociálnych sietí',  180.00),   -- 14
    ('fotenie produktov',        150.00),   -- 15
    ('zálohovanie servera',       32.00),   -- 16
    ('migrácia webu',             95.00),   -- 17
    ('školenie CMS (2 hod.)',     85.00),   -- 18
    ('úprava fotografií',         28.00),   -- 19
    ('newsletter šablóna',        65.00),   -- 20
    -- Položky 21–25: zatiaľ NEPREDANÉ (nie sú v faktura_polozka)
    ('e-shop na mieru',         1490.00),   -- 21
    ('mobilná aplikácia prototyp',890.00),  -- 22
    ('AI chatbot na web',        420.00),   -- 23
    ('3D animácia loga',         310.00),   -- 24
    ('penetračný test webu',     650.00);   -- 25


-- #####################################################################
--  ČASŤ 3 — faktura (40 riadkov)
--  2026001–2026035: faktúry s položkami (1 až 5 položiek na faktúru)
--  2026036–2026040: PRÁZDNE faktúry bez položiek (pre LEFT / FULL OUTER JOIN)
--  Pozn.: 2026003, 2026038, 2026039 využívajú DEFAULT stav ('čaká na zaplatenie').
-- #####################################################################

INSERT INTO faktura (id, datum, stav, zakaznik_id) VALUES
    (2026001, '2026-01-12', 'zaplatená',           1),
    (2026002, '2026-01-20', 'čaká na zaplatenie',  2),
    (2026004, '2026-02-03', 'zaplatená',           4),
    (2026005, '2026-02-10', 'zaplatená',           5),
    (2026006, '2026-02-14', 'zaplatená',           6),
    (2026007, '2026-02-22', 'stornovaná',          7),
    (2026008, '2026-03-01', 'zaplatená',           8),
    (2026009, '2026-03-08', 'zaplatená',           9),
    (2026010, '2026-03-15', 'čaká na zaplatenie', 10),
    (2026011, '2026-03-21', 'zaplatená',          11),
    (2026012, '2026-04-02', 'zaplatená',          12),
    (2026013, '2026-04-09', 'zaplatená',           1),
    (2026014, '2026-04-17', 'zaplatená',          13),
    (2026015, '2026-04-25', 'čaká na zaplatenie', 14),
    (2026016, '2026-05-04', 'zaplatená',          15),
    (2026017, '2026-05-11', 'zaplatená',          16),
    (2026018, '2026-05-19', 'stornovaná',         17),
    (2026019, '2026-05-28', 'zaplatená',          18),
    (2026020, '2026-06-03', 'zaplatená',          19),
    (2026021, '2026-06-12', 'zaplatená',          20),
    (2026022, '2026-06-20', 'čaká na zaplatenie', 21),
    (2026023, '2026-07-01', 'zaplatená',          22),
    (2026024, '2026-07-14', 'zaplatená',          23),
    (2026025, '2026-07-23', 'zaplatená',          24),
    (2026026, '2026-08-05', 'čaká na zaplatenie', 25),
    (2026027, '2026-08-18', 'zaplatená',           4),
    (2026028, '2026-09-02', 'zaplatená',           5),
    (2026029, '2026-09-10', 'zaplatená',           9),
    (2026030, '2026-09-19', 'čaká na zaplatenie', 12),
    (2026031, '2026-10-01', 'zaplatená',          14),
    (2026032, '2026-10-12', 'zaplatená',          16),
    (2026033, '2026-10-20', 'stornovaná',         20),
    (2026034, '2026-11-03', 'zaplatená',          22),
    (2026035, '2026-11-11', 'čaká na zaplatenie',  1),
    -- Prázdne faktúry (bez riadkov v faktura_polozka):
    (2026036, '2026-11-15', 'stornovaná',          6),
    (2026037, '2026-11-18', 'stornovaná',         10),
    (2026040, '2026-11-29', 'zaplatená',          15);

-- Využitie DEFAULT na stĺpci stav ('čaká na zaplatenie'):
INSERT INTO faktura (id, datum, zakaznik_id) VALUES
    (2026003, '2026-01-25',  3),   -- má položky
    (2026038, '2026-11-22', 18),   -- prázdna (čerstvo založená)
    (2026039, '2026-11-26', 25);   -- prázdna (čerstvo založená)


-- #####################################################################
--  ČASŤ 4 — faktura_polozka (100 riadkov)
--  Pokrýva faktúry 2026001–2026035 a položky cenníka 1–20.
-- #####################################################################

INSERT INTO faktura_polozka (faktura_id, polozka_cennika_id, mnozstvo) VALUES
    -- 2026001 (Pekáreň Oravan) — 3 položky
    (2026001,  1, 1),
    (2026001,  2, 1),
    (2026001,  5, 1),
    -- 2026002 (Ľadová Kvapka) — 3 položky
    (2026002,  1, 1),
    (2026002,  4, 2),
    (2026002,  6, 1),
    -- 2026003 (Hotel Oravan) — 3 položky
    (2026003,  7, 1),
    (2026003,  1, 1),
    (2026003,  5, 2),
    -- 2026004 (Kaviareň Pod Hradom) — 3 položky
    (2026004,  2, 1),
    (2026004,  3, 2),
    (2026004, 10, 3),
    -- 2026005 (Stolárstvo Kováč) — 3 položky
    (2026005,  7, 1),
    (2026005,  8, 2),
    (2026005, 15, 1),
    -- 2026006 (Autoservis Roháče) — 3 položky
    (2026006,  1, 1),
    (2026006,  3, 3),
    (2026006,  9, 2),
    -- 2026007 (Penzión Medvedica — stornovaná) — 2 položky
    (2026007, 11, 2),
    (2026007, 14, 1),
    -- 2026008 (Kvetinárstvo Lúka) — 3 položky
    (2026008,  2, 1),
    (2026008, 10, 2),
    (2026008, 19, 5),
    -- 2026009 (Cyklocentrum Orava) — 4 položky
    (2026009,  1, 1),
    (2026009,  5, 1),
    (2026009,  6, 1),
    (2026009, 12, 1),
    -- 2026010 (Pizzeria Napoli) — 3 položky
    (2026010,  9, 3),
    (2026010, 10, 4),
    (2026010, 14, 2),
    -- 2026011 (Knihkupectvo Slovo) — 2 položky
    (2026011,  4, 3),
    (2026011, 20, 1),
    -- 2026012 (Elektroinštalácie Hudák) — 3 položky
    (2026012,  7, 1),
    (2026012,  3, 2),
    (2026012,  8, 1),
    -- 2026013 (Pekáreň Oravan) — 3 položky
    (2026013,  4, 3),
    (2026013,  9, 2),
    (2026013, 13, 2),
    -- 2026014 (Optika Jasný Pohľad) — 3 položky
    (2026014, 11, 2),
    (2026014, 15, 1),
    (2026014, 19, 4),
    -- 2026015 (Koliba Podbiel) — 3 položky
    (2026015,  1, 1),
    (2026015, 14, 2),
    (2026015, 15, 1),
    -- 2026016 (Fitko Železo) — 3 položky
    (2026016,  9, 4),
    (2026016, 11, 3),
    (2026016, 14, 1),
    -- 2026017 (Drevodom Zázrivá) — 4 položky
    (2026017,  7, 1),
    (2026017, 12, 1),
    (2026017, 13, 4),
    (2026017, 16, 2),
    -- 2026018 (Jazyková škola Lingua — stornovaná) — 2 položky
    (2026018, 18, 1),
    (2026018, 20, 2),
    -- 2026019 (Lekáreň Sv. Martina) — 3 položky
    (2026019,  1, 1),
    (2026019,  6, 1),
    (2026019, 16, 3),
    -- 2026020 (Syráreň Bača) — 3 položky
    (2026020,  2, 1),
    (2026020, 15, 2),
    (2026020, 19, 6),
    -- 2026021 (IT Servis Blesk) — 3 položky
    (2026021, 16, 4),
    (2026021, 17, 1),
    (2026021,  6, 2),
    -- 2026022 (Krajčírstvo Ihla a Niť) — 2 položky
    (2026022,  3, 2),
    (2026022, 10, 2),
    -- 2026023 (Stavebniny Kysuca-Orava) — 4 položky
    (2026023,  1, 2),
    (2026023,  4, 4),
    (2026023,  8, 3),
    (2026023, 17, 1),
    -- 2026024 (Fotostudio Moment) — 3 položky
    (2026024,  5, 2),
    (2026024, 12, 1),
    (2026024, 18, 1),
    -- 2026025 (Záhradníctvo Zelený Raj) — 3 položky
    (2026025,  7, 1),
    (2026025, 13, 3),
    (2026025, 20, 1),
    -- 2026026 (Cukráreň Sladký Sen) — 3 položky
    (2026026,  2, 1),
    (2026026, 14, 1),
    (2026026, 19, 5),
    -- 2026027 (Kaviareň Pod Hradom) — 3 položky
    (2026027,  4, 2),
    (2026027, 11, 1),
    (2026027, 20, 2),
    -- 2026028 (Stolárstvo Kováč) — 3 položky
    (2026028,  4, 3),
    (2026028, 12, 1),
    (2026028, 13, 2),
    -- 2026029 (Cyklocentrum Orava) — 3 položky
    (2026029,  9, 3),
    (2026029, 14, 2),
    (2026029, 15, 1),
    -- 2026030 (Elektroinštalácie Hudák) — 2 položky
    (2026030,  1, 1),
    (2026030, 16, 2),
    -- 2026031 (Koliba Podbiel) — 3 položky
    (2026031, 10, 3),
    (2026031, 11, 2),
    (2026031, 19, 4),
    -- 2026032 (Drevodom Zázrivá) — 3 položky
    (2026032,  4, 4),
    (2026032, 14, 2),
    (2026032, 18, 1),
    -- 2026033 (IT Servis Blesk — stornovaná) — 2 položky
    (2026033, 17, 1),
    (2026033,  8, 2),
    -- 2026034 (Stavebniny Kysuca-Orava) — 2 položky
    (2026034,  5, 3),
    (2026034, 12, 1),
    -- 2026035 (Pekáreň Oravan) — 2 položky
    (2026035, 16, 2),
    (2026035, 20, 1);


-- #####################################################################
--  KONTROLA PO VLOŽENÍ (mali by ste vidieť: 30, 25, 40, 100)
-- #####################################################################

SELECT 'zakaznik'        AS tabulka, COUNT(*) AS pocet FROM zakaznik
UNION ALL
SELECT 'polozka_cennika' AS tabulka, COUNT(*) AS pocet FROM polozka_cennika
UNION ALL
SELECT 'faktura'         AS tabulka, COUNT(*) AS pocet FROM faktura
UNION ALL
SELECT 'faktura_polozka' AS tabulka, COUNT(*) AS pocet FROM faktura_polozka;
