-- smazání všech záznamů z tabulek

CREATE OR REPLACE FUNCTION clean_tables() RETURNS void AS
$$
DECLARE
    l_stmt text;
BEGIN
    SELECT 'truncate ' || STRING_AGG(FORMAT('%I.%I', schemaname, tablename), ',')
    INTO l_stmt
    FROM pg_tables
    WHERE schemaname IN ('public');

    EXECUTE l_stmt || ' cascade';
END;
$$ LANGUAGE plpgsql;
SELECT clean_tables();

-- reset sekvenci

CREATE OR REPLACE FUNCTION restart_sequences() RETURNS void AS
$$
DECLARE
    i TEXT;
BEGIN
    FOR i IN (SELECT column_default FROM information_schema.columns WHERE column_default SIMILAR TO 'nextval%')
        LOOP
            EXECUTE 'ALTER SEQUENCE' || ' ' || SUBSTRING(SUBSTRING(i FROM '''[a-z_]*') FROM '[a-z_]+') || ' ' ||
                    ' RESTART 1;';
        END LOOP;
END
$$ LANGUAGE plpgsql;
SELECT restart_sequences();
-- konec resetu

-- konec mazání

insert into trieda (trieda_nazov) values ('oxidoreduktáza');
insert into trieda (trieda_nazov) values ('transferáza');
insert into trieda (trieda_nazov) values ('hydroláza');
insert into trieda (trieda_nazov) values ('lyáza');
insert into trieda (trieda_nazov) values ('izomeráza');
insert into trieda (trieda_nazov) values ('ligáza');
insert into trieda (trieda_nazov) values ('translokáza');

insert into predmet (predmet_nazov) values ('biochémia I'),
('biochémia II'),('mikrobiológia'),('biológia II');




-- -----------------------GLYKOLYZA---------------------------
INSERT INTO enzym (id_enzym, trieda_nazov, nazov, cas_cislo) 
VALUES 
    (1, 'oxidoreduktáza', 'glukóza-6-fosfát dehydrogenáza', '9001-40-5'),
    (2, 'izomeráza', 'fosfoglukóza izomeráza', '9001-82-9'),
    (3, 'lyáza', 'fruktóza-1,6-bisfosfát aldoláza', '9013-07-2'),
    (4, 'izomeráza', 'triózofosfát izomeráza', '9001-12-1'),
    (5, 'oxidoreduktáza', 'glyceraldehyd-3-fosfát dehydrogenáza', '9001-50-7'),
    (6, 'transferáza', 'fosfoglycerát kináza','9001-15-4'),
    (7, 'izomeráza', 'fosfoglycerát mutáza', '9001-74-7'),
    (8, 'hydroláza', 'enoláza', '9013-76-5'),
    (9, 'ligáza', 'pyruvát kináza', '9001-59-6');
    
--glykolyza
INSERT INTO miesto (id_miesto, miesto_produkcie, miesto_posobenia) 
VALUES 
    (1, 'svaly', 'cytosol'),
    (2, 'srdce', 'cytosol'),
    (3, 'pečeň', 'cytosol'),
    (4, 'mozog', 'cytosol');


--  každý s každým glykolyza mietso a enzym 
INSERT INTO enzym_miesto (id_enzym, id_miesto) 
SELECT id_enzym, id_miesto FROM enzym, miesto;
--  každý s každým glykolyza predmet a enzym 
--INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
--SELECT id_enzym, 'biochémia II' AS predmet_nazov FROM enzym;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biochémia I' AS predmet_nazov FROM enzym;

--pridane glykolyza
INSERT INTO pridana_struktura (id_pridana_struktura, prosteticka_skupina, koenzym, kofaktor) VALUES (1, null, 'NADPH', null);
INSERT INTO pridana_struktura (id_pridana_struktura, prosteticka_skupina, koenzym, kofaktor) VALUES (2, null, 'NADH', null);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (1,1);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (5,1);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (1,2);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (5,2);


-- Vytvorenie reakcií pre všetky enzymy z glykolýzy
INSERT INTO reakcia (id_reakcia, reaktant_1, reaktant_2, produkt_1, produkt_2)
VALUES
    (1, 'glukóza-6-fosfát', NULL, 'D-fruktóza-6-fosfát', 'H2O'),
    (2, 'D-glukóza-6-fosfát', NULL, 'D-fruktóza-6-fosfát', NULL),
    (3, 'D-fruktóza-6-fosfát', NULL, 'D-fruktóza-1,6-bisfosfát', 'H2O'),
    (4, 'D-fruktóza-1,6-bisfosfát', NULL, 'D-glyceraldehyd-3-fosfát', 'Dihydroxyacetonfosfát'),
    (5, 'D-glyceraldehyd-3-fosfát', 'NAD+', '1,3-bisfosfoglycerát', 'NADH + H+'),
    (6, '1,3-bisfosfoglycerát', 'ADP', '3-fosfoglycerát', 'ATP'),
    (7, '3-fosfoglycerát', NULL, '2-fosfoglycerát', 'H2O'),
    (8, '2-fosfoglycerát', NULL, 'fosfoenolpyruvát', 'H2O'),
    (9, 'fosfoenolpyruvát', 'ADP', 'pyruvát', 'ATP');

--1,1  2,2 ,... glykolyza
INSERT INTO enzym_reakcia (id_enzym, id_reakcia)
SELECT e.id_enzym, r.id_reakcia
FROM enzym AS e
JOIN reakcia AS r ON e.id_enzym = r.id_reakcia;

insert into biochemicky_dej (id_dej, nazov ) values (1,'glykolýza');
--každe s každym
INSERT INTO biochemicky_dej_reakcia (id_dej, id_reakcia)
SELECT id_dej, id_reakcia FROM biochemicky_dej, reakcia;

insert into choroba (id_dej, nazov, primarny_priznak) values (1,'hemolytická anémia','znížené množstvo hemoglobínu');





------------------KREBS CYCLE-------------------------------------
INSERT INTO enzym (id_enzym, trieda_nazov, nazov, cas_cislo) 
VALUES 
    (10, 'transferáza', 'citrátsyntháza', '9010-05-3'),
    (11, 'oxidoreduktáza', 'akonitáza',  '9024-25-3'),
    (12, 'hydroláza', 'isocitráthidrát dehydrogenáza',  '9028-48-2'),
    (13, 'oxidoreduktáza', 'α-ketoglutarát dehydrogenáza','9031-02-1'),
    (14, 'oxidoreduktáza', 'sukcinát dehydrogenáza',  '9001-05-2'),
    (15, 'ligáza', 'sukcinyl-CoA syntetáza',  '9014-03-3'),
    (16, 'hydroláza', 'fumaráza', '9001-16-5'),
    (17, 'hydroláza', 'malátdehydrogenáza',  '9001-09-4');
    
INSERT INTO miesto (id_miesto, miesto_produkcie, miesto_posobenia) 
VALUES 
    (5, 'ribosomy', 'mitochondrie');

-- Cross-join
INSERT INTO enzym_miesto (id_enzym, id_miesto) 
SELECT e.id_enzym, 5 AS id_miesto 
FROM enzym e
WHERE e.id_enzym BETWEEN 10 AND 17;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biochémia I' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 10 AND 17;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biochémia II' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 10 AND 17;


INSERT INTO enzym_predmet (id_enzym, predmet_nazov) VALUES (1, 'mikrobiológia');
INSERT INTO enzym_predmet (id_enzym, predmet_nazov) VALUES (1, 'biológia II');
INSERT INTO pridana_struktura (id_pridana_struktura, prosteticka_skupina, koenzym, kofaktor) VALUES (3, null, null, 'Mg2+');
INSERT INTO pridana_struktura (id_pridana_struktura, prosteticka_skupina, koenzym, kofaktor) VALUES (4, null, null, '4Fe-4S');
INSERT INTO pridana_struktura (id_pridana_struktura, prosteticka_skupina, koenzym, kofaktor) VALUES (5, 'FAD', null, null);

INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (10,3);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (11,4);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (12,2);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (13,2);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (14,5);
INSERT INTO enzym_pridana_struktura (id_enzym, id_pridana_struktura) VALUES (17,2);

--recations for citarte cycle

INSERT INTO reakcia (id_reakcia, reaktant_1, reaktant_2, produkt_1, produkt_2)
VALUES
    (10, 'Acetyl-CoA', 'Oxalacetát', 'Citrát', 'CoA'),
    (11, 'Citrát', 'H₂O', 'Izocitrát', NULL),
    (12, 'Izocitrát', 'NAD⁺', 'α-ketoglutarát', 'NADH + H⁺'),
    (13, 'α-ketoglutarát', 'NAD⁺', 'Sukcinyl-CoA', 'CO₂ + NADH + H⁺'),
    (14, 'Sukcinyl-CoA', 'GDP + Pi', 'Sukcinát', 'GTP + CoA'),
    (15, 'Sukcinát', 'FAD', 'Fumarát', 'FADH₂'),
    (16, 'Fumarát', 'H₂O', 'L-malát', NULL),
    (17, 'L-malát', 'NAD⁺', 'Oxalacetát', 'NADH + H⁺');
    
INSERT INTO enzym_reakcia (id_enzym, id_reakcia)
SELECT e.id_enzym, r.id_reakcia
FROM enzym AS e
JOIN reakcia AS r ON e.id_enzym = r.id_reakcia
WHERE e.id_enzym BETWEEN 10 AND 17
AND r.id_reakcia BETWEEN 10 AND 17;
  
insert into biochemicky_dej (id_dej, nazov ) values (2,'citrátový cyklus');

INSERT INTO biochemicky_dej_reakcia (id_dej, id_reakcia) 
SELECT 2 AS id_dej, id_reakcia 
FROM reakcia 
WHERE id_reakcia BETWEEN 10 AND 17;



insert into choroba (id_dej, nazov, primarny_priznak) values (2,'Leigh syndróm','v 1.roku života, strata mentálnych a pohybových aktivít');
--insert into choroba (id_dej, nazov, primarny_priznak) values (2,'Leukodystrofia','abnormalny rast bielej hmoty v mozgu');







---------------UREA CYCLE - MOCOVINOVY----------------------
INSERT INTO enzym (id_enzym, trieda_nazov, nazov, cas_cislo) 
VALUES 
    (18, 'ligáza', 'karbamoyl-fosfát syntetáza 1', '9001-72-7'),
    (19, 'transferáza', 'ornitin transkarbamyláza ', '9025-72-5'),
    (20, 'ligáza', 'argininosukcinát syntetáza ', '9026-12-6'),
    (21, 'hydroláza', 'argininosukcinát lyáza', '9024-08-0'),
    (22, 'hydroláza', 'argináza 1', '9000-96-8');
    
INSERT INTO miesto (id_miesto, miesto_produkcie, miesto_posobenia) 
VALUES 
    (6, 'mitochondria', 'pečeň'),   
    (7, 'mitochondria', 'cytosol');  
    
    
-- Cross-join
INSERT INTO enzym_miesto (id_enzym, id_miesto) 
SELECT e.id_enzym, 6 AS id_miesto 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;

INSERT INTO enzym_miesto (id_enzym, id_miesto) 
SELECT e.id_enzym, 7 AS id_miesto 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;


INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biochémia I' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biochémia II' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'mikrobiológia' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;

INSERT INTO enzym_predmet (id_enzym, predmet_nazov)
SELECT id_enzym, 'biológia II' AS predmet_nazov 
FROM enzym e
WHERE e.id_enzym BETWEEN 18 AND 22;


INSERT INTO reakcia (id_reakcia, reaktant_1, reaktant_2, produkt_1, produkt_2)
VALUES
    (18, 'NH4+', 'HCO₃⁻ + ATP + H₂O', 'Karbamoylfosfát', 'ADP + Pi + 2 H⁺'),
    (19, 'Karbamoylfosfát', 'Ornithin', 'Citrulin', 'Pi'),
    (20, 'Citrulin', 'Asppredmetartát', 'Argininosukcinát', 'Pi'),
    (21, 'Argininosukcinát', 'H₂O', 'Arginin', 'Fumarát'),
    (22, 'Arginin', 'H₂O', 'Močovina', 'Ornithin');

    
INSERT INTO enzym_reakcia (id_enzym, id_reakcia)
SELECT e.id_enzym, r.id_reakcia
FROM enzym AS e
JOIN reakcia AS r ON e.id_enzym = r.id_reakcia
WHERE e.id_enzym BETWEEN 18 AND 22
AND r.id_reakcia BETWEEN 18 AND 22;
  
insert into biochemicky_dej (id_dej, nazov ) values (3,'močovinový cyklus');

INSERT INTO biochemicky_dej_reakcia (id_dej, id_reakcia) 
SELECT 3 AS id_dej, id_reakcia 
FROM reakcia 
WHERE id_reakcia BETWEEN 18 AND 22;

insert into choroba (id_dej, nazov, primarny_priznak) values (3,'OTCD -  Ornithine transcarbamylase deficiency','hromadenie sa NH4+, toxické množstvá pôsobia na nervový systém');


------------------RANDOM-------------------
INSERT INTO enzym (id_enzym, trieda_nazov, nazov, cas_cislo) 
VALUES 
    (23, 'oxidoreduktáza', 'Askorbát peroxidáza',  '72906-87-7');
    
INSERT INTO enzym_predmet (id_enzym, predmet_nazov) 
VALUES 
    (23, 'mikrobiológia');
INSERT INTO enzym_predmet (id_enzym, predmet_nazov) 
VALUES 
    (23, 'biochémia II');
    
INSERT INTO enzym (id_enzym, trieda_nazov, nazov, cas_cislo) 
VALUES 
    (24, 'oxidoreduktáza', 'Chloridperoxidáza', '9055-20-3');
    
    
INSERT INTO enzym_miesto ( 	id_enzym, id_miesto) VALUES (24,5);

-- Commit changes
COMMIT;

