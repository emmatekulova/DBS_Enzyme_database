# DBS_Enzyme_database

**Project:** Database Systems I (2024 Summer Semester)

## Project Motivation

### 🇸🇰 Slovak

Bioinformatika kombinuje dve zaujímavé oblasti vedy. Každá si pri ich štúdiu, vyžaduje úplne rozličné prístupy. Informatika, tak ako sa ju učíme u nás na odbore, je viac praktická a logická. Naopak biológia je omnoho viac memorovacia. V mojom štúdiu sa stretnem alebo som sa už stretla s predmetmi ako sú biológia II, biochémia I a II, mikrobiológia a ďalšie. Pojem, ktorý majú tieto predmety spoločný sú práve enzýmy. Je ich naozaj mnoho a vyžaduje sa, aby sme ich vedeli. Preto bude táto databáza venovaná špecifickým enzýmom spomenutých v týchto predmetoch, ktoré sa potrebujeme naučiť počas štúdia. Enzýmy sú proteínové látky, ktoré znižujú aktivačnú energiu reakcií, čo znamená, že reakcie prebehnú "rýchlejšie". Každý má rozdielny názov veľmi podstatné je aj univerzálne ID - CAS kód. Ďalej patria do 7 tried a podtried, podľa toho čo katalyzujú. Urýchlujú rôzne reakcie (každá má minimálne jeden reaktant a jeden produkt, no v databáze pripustíme aj viac). Reakcie patria do rôznych biochemických dejov, v prípade, že tieto reakcie v daných biochemických dejoch neprebiehajú tak spôsobujú rôzne choroby s rôznymi názvami a primarnymi_priznakmi. Ďalej môžu a nemusia potrebovať vo svojej štruktúre prostetickú skupinu , koenzým alebo kofaktor. Toto sú látky, ktoré enzým potrebuje získať aby sa stal aktívnym a vedel správne fungovať. Enzýmy sa nachádzajú aj v rôznych miestach nášho tela alebo bunky, na jednom mieste sa produkujú, na druhom účinkujú. A nakoniec budú klasifikované pomocou toho v akom predmete sa u nás vyučujú, pre jednoduchú identifikáciu potrebných enzýmov na skúšky.

### 🇬🇧 English

Bioinformatics combines two interesting areas of science. Each requires completely different approaches during their study. Informatics, as we learn it in our department, is more practical and logical. On the contrary, biology is much more about memorization. In my study, I meet or have already met subjects such as biology II, biochemistry I and II, microbiology and others. The term that these subjects have in common is specifically enzymes. There are really many of them and it is required that we know them. Therefore, this database will be dedicated to specific enzymes mentioned in these subjects that we need to learn during our study. Enzymes are protein substances that lower the activation energy of reactions, which means that the reactions will occur "faster." Each has a different name; the universal ID - CAS code - is also very essential. Furthermore, they belong to 7 classes and subclasses, according to what they catalyze. They accelerate various reactions (each has at least one reactant and one product, but in the database we will allow more). Reactions belong to various biochemical processes; in case these reactions do not take place in the given biochemical processes, they cause various diseases with various names and primary_symptoms. Furthermore, they may or may not need a prosthetic group, coenzyme or cofactor in their structure. These are substances that the enzyme needs to obtain to become active and be able to function correctly. Enzymes are also located in various places of our body or cell; they are produced in one place, they act in another. And finally, they will be classified by which subject they are taught in here, for simple identification of the necessary enzymes for exams.

## Project Structure

### Database Files
- **create.sql** - SQL script that creates the database schema by removing any existing tables and sequences using PL/pgSQL functions, then setting up all necessary tables for storing enzyme data
- **insert.sql** - SQL script that cleans existing data from tables and resets sequences before populating the database with sample enzyme data

### XML & Documentation
- **main.xml** - Main project documentation file in XML format containing course information, author details, project title, full description, data models, relational models, queries, and references
- **sproject.dtd** - Document Type Definition that defines the valid structure and elements for the main.xml file, specifying allowed tags and their proper order

### Styling & Presentation
- **sproject_html.xsl** - XSLT stylesheet that transforms the XML file into HTML for web viewing
- **sproject_html.css** - CSS stylesheet that provides visual styling for the HTML output

### Schema Diagrams
- **conceptual_schema.png** - Visual diagram showing the conceptual database design with entities and their relationships
- **relational_schema.png** - Visual diagram showing the relational database design with tables and their connections

### Documentation
- **README.md** - This file - project overview and documentation

## Conceptual Schema

![Conceptual Schema](conceptual_schema.png)

The conceptual schema illustrates the database structure and relationships between key entities in the enzyme database system.