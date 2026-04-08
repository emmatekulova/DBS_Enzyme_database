-- odeberu pokud existuje funkce na oodebrání tabulek a sekvencí
DROP FUNCTION IF EXISTS remove_all();

-- vytvořím funkci která odebere tabulky a sekvence
-- chcete také umět psát PLSQL? Zapište si předmět BI-SQL ;-)
CREATE or replace FUNCTION remove_all() RETURNS void AS $$
DECLARE
    rec RECORD;
    cmd text;
BEGIN
    cmd := '';

    FOR rec IN SELECT
            'DROP SEQUENCE ' || quote_ident(n.nspname) || '.'
                || quote_ident(c.relname) || ' CASCADE;' AS name
        FROM
            pg_catalog.pg_class AS c
        LEFT JOIN
            pg_catalog.pg_namespace AS n
        ON
            n.oid = c.relnamespace
        WHERE
            relkind = 'S' AND
            n.nspname NOT IN ('pg_catalog', 'pg_toast') AND
            pg_catalog.pg_table_is_visible(c.oid)
    LOOP
        cmd := cmd || rec.name;
    END LOOP;

    FOR rec IN SELECT
            'DROP TABLE ' || quote_ident(n.nspname) || '.'
                || quote_ident(c.relname) || ' CASCADE;' AS name
        FROM
            pg_catalog.pg_class AS c
        LEFT JOIN
            pg_catalog.pg_namespace AS n
        ON
            n.oid = c.relnamespace WHERE relkind = 'r' AND
            n.nspname NOT IN ('pg_catalog', 'pg_toast') AND
            pg_catalog.pg_table_is_visible(c.oid)
    LOOP
        cmd := cmd || rec.name;
    END LOOP;

    EXECUTE cmd;
    RETURN;
END;
$$ LANGUAGE plpgsql;
-- zavolám funkci co odebere tabulky a sekvence - Mohl bych dropnout celé schéma a znovu jej vytvořit, použíjeme však PLSQL
select remove_all();


-- Remove conflicting tables
--DROP TABLE IF EXISTS biochemicky_dej CASCADE;
--DROP TABLE IF EXISTS choroba CASCADE;
--DROP TABLE IF EXISTS enzym CASCADE;
--DROP TABLE IF EXISTS miesto CASCADE;
--DROP TABLE IF EXISTS predmet CASCADE;
--DROP TABLE IF EXISTS pridana_struktura CASCADE;
--DROP TABLE IF EXISTS reakcia CASCADE;
--DROP TABLE IF EXISTS trieda CASCADE;
--DROP TABLE IF EXISTS biochemicky_dej_reakcia CASCADE;
--DROP TABLE IF EXISTS enzym_miesto CASCADE;
--DROP TABLE IF EXISTS enzym_pridana_struktura CASCADE;
--DROP TABLE IF EXISTS enzym_predmet CASCADE;
--DROP TABLE IF EXISTS enzym_reakcia CASCADE;
-- End of removing

CREATE TABLE biochemicky_dej (
    id_dej SERIAL NOT NULL,
    nazov VARCHAR(50) NOT NULL
);
ALTER TABLE biochemicky_dej ADD CONSTRAINT pk_biochemicky_dej PRIMARY KEY (id_dej);

CREATE TABLE choroba (
    id_dej INTEGER NOT NULL,
    nazov VARCHAR(100) NOT NULL,
    primarny_priznak VARCHAR(100)
);
ALTER TABLE choroba ADD CONSTRAINT pk_choroba PRIMARY KEY (id_dej);

CREATE TABLE enzym (
    id_enzym SERIAL NOT NULL,
    trieda_nazov VARCHAR(30) NOT NULL,
    nazov VARCHAR(256) NOT NULL,
    cas_cislo VARCHAR(15) NOT NULL
);
ALTER TABLE enzym ADD CONSTRAINT pk_enzym PRIMARY KEY (id_enzym);
ALTER TABLE enzym ADD CONSTRAINT uc_enzym_cas_cislo UNIQUE (cas_cislo);

CREATE TABLE miesto (
    id_miesto SERIAL NOT NULL,
    miesto_produkcie VARCHAR(50) NOT NULL,
    miesto_posobenia VARCHAR(50) NOT NULL
);
ALTER TABLE miesto ADD CONSTRAINT pk_miesto PRIMARY KEY (id_miesto);

CREATE TABLE predmet (
    predmet_nazov VARCHAR(30) NOT NULL
);
ALTER TABLE predmet ADD CONSTRAINT pk_predmet PRIMARY KEY (predmet_nazov);



------IO2-----
ALTER TABLE predmet ADD CONSTRAINT ck_predmet_nazov CHECK (
    predmet_nazov IN (
        'biochémia I', 
        'biochémia II', 
        'biológia II', 
        'mikrobiológia'
    )
);

CREATE TABLE pridana_struktura (
    id_pridana_struktura SERIAL NOT NULL,
    prosteticka_skupina VARCHAR(100),
    koenzym VARCHAR(100),
    kofaktor VARCHAR(100)
);
ALTER TABLE pridana_struktura ADD CONSTRAINT pk_pridana_struktura PRIMARY KEY (id_pridana_struktura);



------IO3-----
ALTER TABLE pridana_struktura
ADD CONSTRAINT ck_pridana_struktura_at_least_one_attribute 
CHECK (prosteticka_skupina IS NOT NULL OR koenzym IS NOT NULL OR kofaktor IS NOT NULL);


CREATE TABLE reakcia (
    id_reakcia SERIAL NOT NULL,
    reaktant_1 VARCHAR(50) NOT NULL,
    reaktant_2 VARCHAR(50),
    produkt_1 VARCHAR(50) NOT NULL,
    produkt_2 VARCHAR(50)
);
ALTER TABLE reakcia ADD CONSTRAINT pk_reakcia PRIMARY KEY (id_reakcia);

CREATE TABLE trieda (
    trieda_nazov VARCHAR(30) NOT NULL
);

ALTER TABLE trieda ADD CONSTRAINT pk_trieda PRIMARY KEY (trieda_nazov);



----IO1-----
ALTER TABLE trieda
ADD CONSTRAINT ck_trieda_nazov CHECK (
    trieda_nazov IN (
        'oxidoreduktáza', 
        'transferáza', 
        'hydroláza', 
        'lyáza', 
        'izomeráza', 
        'ligáza', 
        'translokáza'
    )
);

CREATE TABLE biochemicky_dej_reakcia (
    id_dej INTEGER NOT NULL,
    id_reakcia INTEGER NOT NULL
);
ALTER TABLE biochemicky_dej_reakcia ADD CONSTRAINT pk_biochemicky_dej_reakcia PRIMARY KEY (id_dej, id_reakcia);

CREATE TABLE enzym_miesto (
    id_enzym INTEGER NOT NULL,
    id_miesto INTEGER NOT NULL
);
ALTER TABLE enzym_miesto ADD CONSTRAINT pk_enzym_miesto PRIMARY KEY (id_enzym, id_miesto);

CREATE TABLE enzym_pridana_struktura (
    id_enzym INTEGER NOT NULL,
    id_pridana_struktura INTEGER NOT NULL
);
ALTER TABLE enzym_pridana_struktura ADD CONSTRAINT pk_enzym_pridana_struktura PRIMARY KEY (id_enzym, id_pridana_struktura);

CREATE TABLE enzym_predmet (
    id_enzym INTEGER NOT NULL,
    predmet_nazov VARCHAR(30) NOT NULL
);
ALTER TABLE enzym_predmet ADD CONSTRAINT pk_enzym_predmet PRIMARY KEY (id_enzym, predmet_nazov);

CREATE TABLE enzym_reakcia (
    id_enzym INTEGER NOT NULL,
    id_reakcia INTEGER NOT NULL
);
ALTER TABLE enzym_reakcia ADD CONSTRAINT pk_enzym_reakcia PRIMARY KEY (id_enzym, id_reakcia);

ALTER TABLE choroba ADD CONSTRAINT fk_choroba_biochemicky_dej FOREIGN KEY (id_dej) REFERENCES biochemicky_dej (id_dej) ON DELETE CASCADE;

ALTER TABLE enzym ADD CONSTRAINT fk_enzym_trieda FOREIGN KEY (trieda_nazov) REFERENCES trieda (trieda_nazov) ON DELETE CASCADE;

ALTER TABLE biochemicky_dej_reakcia ADD CONSTRAINT fk_biochemicky_dej_reakcia_bioc FOREIGN KEY (id_dej) REFERENCES biochemicky_dej (id_dej) ON DELETE CASCADE;
ALTER TABLE biochemicky_dej_reakcia ADD CONSTRAINT fk_biochemicky_dej_reakcia_reak FOREIGN KEY (id_reakcia) REFERENCES reakcia (id_reakcia) ON DELETE CASCADE;

ALTER TABLE enzym_miesto ADD CONSTRAINT fk_enzym_miesto_enzym FOREIGN KEY (id_enzym) REFERENCES enzym (id_enzym) ON DELETE CASCADE;
ALTER TABLE enzym_miesto ADD CONSTRAINT fk_enzym_miesto_miesto FOREIGN KEY (id_miesto) REFERENCES miesto (id_miesto) ON DELETE CASCADE;

ALTER TABLE enzym_pridana_struktura ADD CONSTRAINT fk_enzym_pridana_struktura_enzy FOREIGN KEY (id_enzym) REFERENCES enzym (id_enzym) ON DELETE CASCADE;
ALTER TABLE enzym_pridana_struktura ADD CONSTRAINT fk_enzym_pridana_struktura_prid FOREIGN KEY (id_pridana_struktura) REFERENCES pridana_struktura (id_pridana_struktura) ON DELETE CASCADE;

ALTER TABLE enzym_predmet ADD CONSTRAINT fk_enzym_predmet_enzym FOREIGN KEY (id_enzym) REFERENCES enzym (id_enzym) ON DELETE CASCADE;
ALTER TABLE enzym_predmet ADD CONSTRAINT fk_enzym_predmet_predmet FOREIGN KEY (predmet_nazov) REFERENCES predmet (predmet_nazov) ON DELETE CASCADE;

ALTER TABLE enzym_reakcia ADD CONSTRAINT fk_enzym_reakcia_enzym FOREIGN KEY (id_enzym) REFERENCES enzym (id_enzym) ON DELETE CASCADE;
ALTER TABLE enzym_reakcia ADD CONSTRAINT fk_enzym_reakcia_reakcia FOREIGN KEY (id_reakcia) REFERENCES reakcia (id_reakcia) ON DELETE CASCADE;

