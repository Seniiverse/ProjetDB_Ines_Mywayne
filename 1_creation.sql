DROP DATABASE IF EXISTS ctf;
CREATE DATABASE ctf;
USE ctf;

CREATE TABLE PAYS (
    code_pays CHAR(2)     NOT NULL,             
    nom_pays  VARCHAR(60) NOT NULL,
    CONSTRAINT pk_pays PRIMARY KEY (code_pays),
    CONSTRAINT uq_pays_nom UNIQUE (nom_pays)
);

CREATE TABLE DOMAINE (
    nom_domaine         VARCHAR(50)  NOT NULL,
    description_domaine VARCHAR(500),
    CONSTRAINT pk_domaine PRIMARY KEY (nom_domaine)
);

CREATE TABLE PARTICIPANT (
    id_participant   INT          NOT NULL AUTO_INCREMENT,
    pseudo           VARCHAR(30)  NOT NULL,
    email            VARCHAR(255) NOT NULL,
    mdp_hash         CHAR(64)     NOT NULL,
    date_inscription DATE         NOT NULL,
    code_pays        CHAR(2),
    CONSTRAINT pk_participant PRIMARY KEY (id_participant),
    CONSTRAINT uq_participant_pseudo UNIQUE (pseudo),
    CONSTRAINT uq_participant_email UNIQUE (email),
    CONSTRAINT fk_participant_pays FOREIGN KEY (code_pays) REFERENCES PAYS(code_pays)
);

CREATE TABLE ORGANISATEUR (
    id_participant INT NOT NULL,
    CONSTRAINT pk_organisateur PRIMARY KEY (id_participant),
    CONSTRAINT fk_organisateur_participant FOREIGN KEY (id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE JOUEUR (
    id_participant INT  NOT NULL,
    id_equipe      INT,
    date_adhesion  DATE,
    CONSTRAINT pk_joueur PRIMARY KEY (id_participant),
    CONSTRAINT fk_joueur_participant FOREIGN KEY (id_participant) REFERENCES PARTICIPANT(id_participant)
);

CREATE TABLE EQUIPE (
    id_equipe     INT         NOT NULL AUTO_INCREMENT,
    nom_equipe    VARCHAR(50) NOT NULL,
    date_creation DATE        NOT NULL,
    id_capitaine  INT         NOT NULL,
    CONSTRAINT pk_equipe PRIMARY KEY (id_equipe),
    CONSTRAINT uq_equipe_nom UNIQUE (nom_equipe),
    CONSTRAINT uq_equipe_capitaine UNIQUE (id_capitaine),
    CONSTRAINT fk_equipe_capitaine FOREIGN KEY (id_capitaine) REFERENCES JOUEUR(id_participant)
);

ALTER TABLE JOUEUR
    ADD CONSTRAINT fk_joueur_equipe FOREIGN KEY (id_equipe) REFERENCES EQUIPE(id_equipe);

CREATE TABLE EVENEMENT (
    id_evenement          INT          NOT NULL AUTO_INCREMENT,
    nom_evenement         VARCHAR(100) NOT NULL,
    description_evenement VARCHAR(1000),
    debut                 DATETIME     NOT NULL,
    fin                   DATETIME     NOT NULL,
    id_organisateur       INT          NOT NULL,
    CONSTRAINT pk_evenement PRIMARY KEY (id_evenement),
    CONSTRAINT fk_evenement_organisateur FOREIGN KEY (id_organisateur) REFERENCES ORGANISATEUR(id_participant),
    CONSTRAINT ck_evenement_dates CHECK (fin > debut)
);

CREATE TABLE EPREUVE (
    id_epreuve    INT           NOT NULL AUTO_INCREMENT,
    titre         VARCHAR(100)  NOT NULL,
    enonce        VARCHAR(2000) NOT NULL,
    difficulte    VARCHAR(10)   NOT NULL,
    points        INT           NOT NULL,
    flag_hash     CHAR(64)      NOT NULL,
    id_evenement  INT           NOT NULL,
    nom_domaine   VARCHAR(50)   NOT NULL,
    id_concepteur INT           NOT NULL,
    CONSTRAINT pk_epreuve PRIMARY KEY (id_epreuve),
    CONSTRAINT fk_epreuve_evenement FOREIGN KEY (id_evenement) REFERENCES EVENEMENT(id_evenement),
    CONSTRAINT fk_epreuve_domaine FOREIGN KEY (nom_domaine) REFERENCES DOMAINE(nom_domaine),
    CONSTRAINT fk_epreuve_concepteur FOREIGN KEY (id_concepteur) REFERENCES ORGANISATEUR(id_participant),
    CONSTRAINT ck_epreuve_difficulte CHECK (difficulte IN ('facile', 'moyen', 'difficile')),
    CONSTRAINT ck_epreuve_points CHECK (points > 0)
);

CREATE TABLE INDICE (
    id_indice    INT          NOT NULL AUTO_INCREMENT,
    texte_indice VARCHAR(500) NOT NULL,
    cout         INT          NOT NULL DEFAULT 0,
    id_epreuve   INT          NOT NULL,
    CONSTRAINT pk_indice PRIMARY KEY (id_indice),
    CONSTRAINT fk_indice_epreuve FOREIGN KEY (id_epreuve) REFERENCES EPREUVE(id_epreuve),
    CONSTRAINT ck_indice_cout CHECK (cout >= 0)
);

CREATE TABLE PIECE_JOINTE (
    id_piece    INT          NOT NULL AUTO_INCREMENT,
    nom_fichier VARCHAR(255) NOT NULL,
    url         VARCHAR(500) NOT NULL,
    sha256      CHAR(64)     NOT NULL,
    id_epreuve  INT          NOT NULL,
    CONSTRAINT pk_piece_jointe PRIMARY KEY (id_piece),
    CONSTRAINT fk_piece_epreuve FOREIGN KEY (id_epreuve) REFERENCES EPREUVE(id_epreuve)
);

CREATE TABLE INSCRIPTION (
    id_equipe             INT          NOT NULL,
    id_evenement          INT          NOT NULL,
    date_inscription      DATETIME     NOT NULL,
    id_disqualifieur      INT,
    date_disqualification DATETIME,
    motif                 VARCHAR(255),
    CONSTRAINT pk_inscription PRIMARY KEY (id_equipe, id_evenement),
    CONSTRAINT fk_inscription_equipe FOREIGN KEY (id_equipe) REFERENCES EQUIPE(id_equipe),
    CONSTRAINT fk_inscription_evenement FOREIGN KEY (id_evenement) REFERENCES EVENEMENT(id_evenement),
    CONSTRAINT fk_inscription_disqualifieur FOREIGN KEY (id_disqualifieur) REFERENCES ORGANISATEUR(id_participant)
);

CREATE TABLE SOUMISSION (
    id_soumission         INT          NOT NULL AUTO_INCREMENT,
    date_heure_soumission DATETIME     NOT NULL,
    flag_propose          VARCHAR(255) NOT NULL,
    est_valide            BOOLEAN      NOT NULL,
    id_joueur             INT          NOT NULL,
    id_epreuve            INT          NOT NULL,
    id_equipe             INT          NOT NULL,
    CONSTRAINT pk_soumission PRIMARY KEY (id_soumission),
    CONSTRAINT fk_soumission_joueur FOREIGN KEY (id_joueur) REFERENCES JOUEUR(id_participant),
    CONSTRAINT fk_soumission_epreuve FOREIGN KEY (id_epreuve) REFERENCES EPREUVE(id_epreuve),
    CONSTRAINT fk_soumission_equipe FOREIGN KEY (id_equipe) REFERENCES EQUIPE(id_equipe)
);

CREATE TABLE DEBLOQUER (
    id_equipe      INT      NOT NULL,
    id_indice      INT      NOT NULL,
    date_deblocage DATETIME NOT NULL,
    CONSTRAINT pk_debloquer PRIMARY KEY (id_equipe, id_indice),
    CONSTRAINT fk_debloquer_equipe FOREIGN KEY (id_equipe) REFERENCES EQUIPE(id_equipe),
    CONSTRAINT fk_debloquer_indice FOREIGN KEY (id_indice) REFERENCES INDICE(id_indice)
);

SHOW TABLES;
DESCRIBE PARTICIPANT;
DESCRIBE JOUEUR;
DESCRIBE EQUIPE;
DESCRIBE EPREUVE;
DESCRIBE INSCRIPTION;
DESCRIBE SOUMISSION;
