-- =====================================================================
--  IRS 10 — Zjednotená schéma + obmedzenia (constraints)
--  Nadväzuje na 09 (recenzia a oprava CREATE). Teraz máme VŠETCI
--  rovnakú, kanonickú verziu a pridávame nové pravidlá:
--     • UNIQUE   na email            (žiadne dva rovnaké e-maily)
--     • CHECK    na stav             (len povolené stavy faktúry)
--     • CHECK    na id faktúry > 0   (kladné číslo faktúry; náhrada za MySQL UNSIGNED)
--     • DEFAULT  na stav faktúry     (predvolený stav 'čaká na zaplatenie')
--
--  Prostredie: Supabase (PostgreSQL) — SQL Editor
--              Záložne (Plan B): db-fiddle.com → PostgreSQL 16/17
--  Poznámka k dialektu: AUTO_INCREMENT a UNSIGNED fungujú len v MySQL/MariaDB.
--  V PostgreSQL používame SERIAL a CHECK (id > 0).
--  Dá sa spúšťať opakovane (DROP TABLE IF EXISTS na začiatku).
-- =====================================================================

-- Mazanie v opačnom poradí ako FK (najprv deti, potom rodičia) ----------
DROP TABLE IF EXISTS faktura_polozka;
DROP TABLE IF EXISTS faktura;
DROP TABLE IF EXISTS polozka_cennika;
DROP TABLE IF EXISTS zakaznik;

-- =====================================================================
--  1) zakaznik  —  rodičovská tabuľka
-- =====================================================================
CREATE TABLE zakaznik (
    id      SERIAL PRIMARY KEY,               -- umelé id, v PostgreSQL nahrádza MySQL AUTO_INCREMENT
    meno    VARCHAR(100) NOT NULL,
    email   VARCHAR(100) UNIQUE,              -- NOVÉ: žiadne dva rovnaké e-maily (NULL sa smie opakovať)
    adresa  VARCHAR(150)
);

-- =====================================================================
--  2) polozka_cennika  —  rodičovská tabuľka
-- =====================================================================
CREATE TABLE polozka_cennika (
    id      SERIAL PRIMARY KEY,
    nazov   VARCHAR(100) NOT NULL,
    cena    DECIMAL(8,2) NOT NULL CHECK (cena >= 0)   -- doména z 09: cena nesmie byť záporná
);

-- =====================================================================
--  3) faktura  —  odkazuje na zakaznik
-- =====================================================================
CREATE TABLE faktura (
    id          INT PRIMARY KEY CHECK (id > 0),       -- číslo faktúry (2026001...) zadávame sami; nahrádza MySQL UNSIGNED
    datum       DATE NOT NULL,
    stav        VARCHAR(30) NOT NULL
                DEFAULT 'čaká na zaplatenie'          -- NOVÉ: ak stav neuvedieme, doplní sa automaticky
                CHECK (stav IN ('čaká na zaplatenie', 'zaplatená', 'stornovaná')),  -- NOVÉ: vymenovaná doména stavu
    zakaznik_id INT NOT NULL,
    FOREIGN KEY (zakaznik_id) REFERENCES zakaznik(id)
);

-- =====================================================================
--  4) faktura_polozka  —  väzobná tabuľka (rozbité M:N)
-- =====================================================================
CREATE TABLE faktura_polozka (
    id                  SERIAL PRIMARY KEY,
    faktura_id          INT NOT NULL,
    polozka_cennika_id  INT NOT NULL,
    mnozstvo            INT NOT NULL CHECK (mnozstvo > 0),   -- doména z 09: aspoň 1 kus
    FOREIGN KEY (faktura_id)         REFERENCES faktura(id),
    FOREIGN KEY (polozka_cennika_id) REFERENCES polozka_cennika(id)
);

-- =====================================================================
--  Overenie v Supabase (bez ďalšieho SQL príkazu):
--    • Table Editor               -> prehľad riadkov a predvolených hodnôt (DEFAULT)
--    • Database -> Tables         -> stĺpce, dátové typy a obmedzenia
--    • Database -> Schema Visualizer -> automatický ERD diagram s väzbami PK/FK
-- =====================================================================
