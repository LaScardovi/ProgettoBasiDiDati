#sql relativo al modello E/R e alle tabelle
DROP DATABASE IF EXISTS BOSTARTER;
CREATE DATABASE IF NOT EXISTS BOSTARTER;
USE BOSTARTER;

# COSTRUZIONE DB
CREATE TABLE UTENTE(
	email VARCHAR(150) PRIMARY KEY NOT NULL,
    nome VARCHAR(50) NOT NULL,
    cognome VARCHAR(50) NOT NULL,
    nickname VARCHAR(50) NOT NULL,
    annoN INT NOT NULL,
    luogoN VARCHAR(50) NOT NULL,
    passwordUtente VARCHAR(255) NOT NULL
)ENGINE="INNODB";

CREATE TABLE SKILL(
    competenza VARCHAR(150) PRIMARY KEY NOT NULL
)ENGINE="INNODB";

CREATE TABLE INDICAZIONE(
    emailUtente VARCHAR(150) NOT NULL,
    competenzaSkill VARCHAR(150) NOT NULL,
    livello INT CHECK (livello BETWEEN 0 AND 5),
    PRIMARY KEY (emailUtente, competenzaSkill),
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE,
    FOREIGN KEY (competenzaSkill) REFERENCES SKILL(competenza) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE AMMINISTRATORE(
    emailUtente VARCHAR(150) PRIMARY KEY NOT NULL,
    codiceSicurezza VARCHAR(50) NOT NULL,
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE CREATORE(
    emailUtente VARCHAR(150) PRIMARY KEY NOT NULL,
    nr_progetti INT DEFAULT 0,
    affidabilita DECIMAL(5,2) DEFAULT 0.00, 
    # decimale con max 5 cifre totali, di cui 2 dopo la virgola (serve per la 1° statistica)
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE PROGETTO(
    nome VARCHAR(50) PRIMARY KEY,
    descrizione VARCHAR(255) NOT NULL,
    dataInserimento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP(),
    budget DECIMAL(10,2) NOT NULL,
    dataLimite DATE NOT NULL,
    stato ENUM('aperto', 'chiuso') NOT NULL DEFAULT 'aperto',
    emailUtenteCreatore VARCHAR(255) NOT NULL,
    budgetResiduo DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (emailUtenteCreatore) REFERENCES CREATORE(emailUtente) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE REWARD(
    codice VARCHAR(50) PRIMARY KEY,
    descrizione VARCHAR(255) NOT NULL,
    foto VARCHAR(255) NOT NULL,
    nomeProgetto VARCHAR(50) NOT NULL,
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE FINANZIAMENTO(
    dataFinanziamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP(), 
    # (es. 2024-12-01 09:15:45) nel caso di non inserimento prende di default l'istantaneo durante la registrazione
    emailUtente VARCHAR(150) NOT NULL,
    importo DECIMAL(10,2) NOT NULL,
    nomeProgetto VARCHAR(50) NOT NULL,
    codiceReward VARCHAR(50) NOT NULL,
    PRIMARY KEY (dataFinanziamento, emailUtente, nomeProgetto),
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE,
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE,
    FOREIGN KEY (codiceReward) REFERENCES REWARD(codice) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE FOTO(
    foto VARCHAR(255) NOT NULL,
    nomeProgetto VARCHAR(50) NOT NULL,
    PRIMARY KEY (foto, nomeProgetto),
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE COMMENTO(
    id INT AUTO_INCREMENT PRIMARY KEY,
    dataCommento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP(),
    testo VARCHAR(255) NOT NULL,
    emailUtente VARCHAR(150) NOT NULL,
    emailUtenteCreatore VARCHAR(150) NOT NULL,
    nomeProgetto VARCHAR(50) NOT NULL,
    testoRisposta VARCHAR(255) NULL,
    dataRisposta DATETIME NULL DEFAULT CURRENT_TIMESTAMP(),
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE,
    FOREIGN KEY (emailUtenteCreatore) REFERENCES CREATORE(emailUtente) ON DELETE CASCADE,
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE HARDWARE(
    nomeProgetto VARCHAR(50) PRIMARY KEY,
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE SOFTWARE(
    nomeProgetto VARCHAR(50) PRIMARY KEY,
    FOREIGN KEY (nomeProgetto) REFERENCES PROGETTO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE COMPONENTE(
    nome VARCHAR(50) PRIMARY KEY,
    descrizione VARCHAR(255) NOT NULL,
    prezzo DECIMAL(10,2) NOT NULL CHECK(prezzo > 0), 
    quantita INT NOT NULL CHECK(quantita > 0) 
)ENGINE="INNODB";

CREATE TABLE COMPRENSIONE(
    nomeProgettoHardware VARCHAR(50) NOT NULL,
    nomeComponente VARCHAR(50) NOT NULL,
    PRIMARY KEY (nomeProgettoHardware, nomeComponente),
    FOREIGN KEY (nomeProgettoHardware) REFERENCES HARDWARE(nomeProgetto) ON DELETE CASCADE,
    FOREIGN KEY (nomeComponente) REFERENCES COMPONENTE(nome) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE PROFILO(
    nome VARCHAR(50) PRIMARY KEY NOT NULL,
    nomeProgettoSoftware VARCHAR(50) NOT NULL,
    FOREIGN KEY (nomeProgettoSoftware) REFERENCES SOFTWARE(nomeProgetto) ON DELETE CASCADE
)ENGINE="INNODB";

CREATE TABLE RICHIESTA(
    nomeProfilo VARCHAR(50) NOT NULL,
    competenzaSkill VARCHAR(50) NOT NULL,
    livelloRichiesto INT NOT NULL CHECK(livelloRichiesto BETWEEN 0 AND 5),
    PRIMARY KEY (nomeProfilo, competenzaSkill),
    FOREIGN KEY (nomeProfilo) REFERENCES PROFILO(nome) ON DELETE CASCADE,
    FOREIGN KEY (competenzaSkill) REFERENCES SKILL(competenza) ON DELETE CASCADE
) ENGINE=INNODB;

CREATE TABLE CANDIDATURA(
    emailUtente VARCHAR(150) NOT NULL,
    nomeProfilo VARCHAR(50) NOT NULL,
    stato ENUM('in attesa', 'accettata', 'rifiutata') DEFAULT 'in attesa',
    PRIMARY KEY (emailUtente, nomeProfilo),
    FOREIGN KEY (emailUtente) REFERENCES UTENTE(email) ON DELETE CASCADE,
    FOREIGN KEY (nomeProfilo) REFERENCES PROFILO(nome) ON DELETE CASCADE
)ENGINE="INNODB";

#---------------------------------------------------------------------------------------------------------------------------------------
# OPERAZIONI SUI DATI

# 1 - OPERAZIONI CHE RIGUARDANO TUTTI GLI UTENTI:

# Autenticazione/registrazione sulla piattaforma
DELIMITER $
CREATE PROCEDURE InserisciUtente(IN email VARCHAR(150), IN nome VARCHAR(50), IN cognome VARCHAR(50), IN nickname VARCHAR(50), IN annoN INT,
    IN luogoN VARCHAR(50), IN passwordUtente VARCHAR(255), IN ruolo VARCHAR(20), IN codiceSicurezza VARCHAR(100))
BEGIN
    INSERT INTO UTENTE(email, nome, cognome, nickname, annoN, luogoN, passwordUtente)
    VALUES (email, nome, cognome, nickname, annoN, luogoN, passwordUtente);

    IF ruolo = 'amministratore' THEN
        INSERT INTO AMMINISTRATORE(emailUtente, codiceSicurezza) VALUES (email, codiceSicurezza);
    ELSEIF ruolo = 'creatore' THEN
        INSERT INTO CREATORE(emailUtente) VALUES (email);
    END IF;
END 
$ DELIMITER ;

# Log-in per tipologia di utente (codice di sicurezza solo nel caso di utente admin)
DELIMITER $
CREATE PROCEDURE VerificaTipologiaUtente(IN email VARCHAR(150))
BEGIN
    DECLARE ruolo VARCHAR(20) DEFAULT 'utente';

    IF (SELECT COUNT(*) FROM AMMINISTRATORE WHERE emailUtente = email) > 0 THEN
        SET ruolo = 'admin';
    ELSEIF (SELECT COUNT(*) FROM CREATORE WHERE emailUtente = email) > 0 THEN
        SET ruolo = 'creatore';
    END IF;

    SELECT U.passwordUtente, ruolo AS ruolo, A.codiceSicurezza
    FROM UTENTE U LEFT JOIN AMMINISTRATORE A ON (U.email = A.emailUtente)
    WHERE (U.email = email);
END 
$ DELIMITER ;

# Inserimento delle proprie skill di curriculum
DELIMITER $
CREATE PROCEDURE InserisciSkillUtente(IN emailUtente VARCHAR(150), IN competenzaSkill VARCHAR(150), IN livello INT)
BEGIN
    DECLARE utenteEsistente INT;
    DECLARE competenzaEsistente INT;
    
    SET utenteEsistente = (SELECT COUNT(*) FROM UTENTE WHERE email = emailUtente);
    SET competenzaEsistente = (SELECT COUNT(*) FROM SKILL WHERE competenza = competenzaSkill);
    
    IF ((utenteEsistente > 0) AND (competenzaEsistente > 0)) THEN
        INSERT INTO INDICAZIONE (emailUtente, competenzaSkill, livello) VALUES (emailUtente, competenzaSkill, livello);
    END IF;
END 
$ DELIMITER ;

# visualizza tutti i progetti disponibili nella pagina di index
DELIMITER $
CREATE PROCEDURE VisualizzaProgettiIndex()
BEGIN
    SELECT *
    FROM PROGETTO
    WHERE (stato = 'aperto');
END
$ DELIMITER ;

# Visualizzazione dei progetti disponibili agli utenti
DELIMITER $
CREATE PROCEDURE VisualizzaProgetti(IN emailUtente VARCHAR(150))
BEGIN
    SELECT *
    FROM PROGETTO
    WHERE ((stato = 'aperto') AND (emailUtenteCreatore != emailUtente));
END 
$ DELIMITER ;

# Visualizzazione dei progetti per ogni utente creatore (bottone -I miei Progetti-)
DELIMITER $
CREATE PROCEDURE VisualizzaProgettiCreatore(IN emailUtente VARCHAR(150))
BEGIN
    SELECT *
    FROM PROGETTO
    WHERE (emailUtenteCreatore = emailUtente);
END 
$ DELIMITER ;

# Finanziamento di un progetto(aperto). Un utente può finanziare anche il progetto di cui è creatore.
DELIMITER $
CREATE PROCEDURE EffettuaFinanziamento(IN emailUtente VARCHAR(150), IN importo DECIMAL(10,2), IN nomeProgetto VARCHAR(50), IN codiceReward VARCHAR(50))
BEGIN
    DECLARE utenteEsistente INT;
    DECLARE progettoEsistente INT;
    DECLARE progettoAperto INT;
    DECLARE rewardEsistente INT;

    SET utenteEsistente = (SELECT COUNT(*) FROM UTENTE WHERE email = emailUtente);
    SET progettoEsistente = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgetto);
    SET progettoAperto = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgetto AND stato = 'aperto');
    SET rewardEsistente = (SELECT COUNT(*) FROM REWARD WHERE codice = codiceReward AND nomeProgetto = nomeProgetto);

    IF ((utenteEsistente > 0) AND (progettoEsistente > 0) AND (progettoAperto > 0) AND (rewardEsistente > 0)) THEN
        INSERT INTO FINANZIAMENTO (dataFinanziamento, emailUtente, importo, nomeProgetto, codiceReward)
        VALUES (CURRENT_TIMESTAMP(), emailUtente, importo, nomeProgetto, codiceReward);
    END IF;
END 
$ DELIMITER ;

# calcola il budget residuo percentuale di ogni progetto (serve per gestire la progress bar)
DELIMITER $
CREATE PROCEDURE FinanziamentoValPercentuale(IN nomeProgettoInput VARCHAR(50))
BEGIN
    SELECT ROUND((budget - budgetResiduo) / budget * 100, 1) AS percentualeFinanziata
    FROM PROGETTO
    WHERE nome = nomeProgettoInput;
END
$ DELIMITER ;

# visualizza i profili richiesti per un determinato progetto software
DELIMITER $ 
CREATE PROCEDURE VisualizzaProfiliRichiesti(IN nomeProgetto VARCHAR(50))
BEGIN
    SELECT P.nome AS nomeProfilo, R.competenzaSkill, R.livelloRichiesto
    FROM PROFILO P JOIN RICHIESTA R ON (P.nome = R.nomeProfilo)
    WHERE (P.nomeProgettoSoftware = nomeProgetto);
END 
$ DELIMITER ;

#Visualizza reward per progetto
DELIMITER $
CREATE PROCEDURE VisualizzaRewardProgetto(IN nomeProgettoInput VARCHAR(50))
BEGIN
    SELECT * 
    FROM REWARD 
    WHERE nomeProgetto = nomeProgettoInput;
END 
$ DELIMITER ;

# Visualizza commenti a progetti per utente creatore
DELIMITER $
CREATE PROCEDURE visualizzaCommentiPerCreatore(IN email_input VARCHAR(150))
BEGIN
    SELECT c.id, c.nomeProgetto, c.testo
    FROM COMMENTO c JOIN PROGETTO p ON c.nomeProgetto = p.nome
    WHERE ((p.emailUtenteCreatore = email_input) AND c.testoRisposta IS NULL)
    ORDER BY c.dataCommento DESC;
END
$ DELIMITER ;

# visualizza il budget residuo di un progetto
DELIMITER $
CREATE PROCEDURE VisualizzaBudgetResiduo(IN nomeProgettoInput VARCHAR(50))
BEGIN
    SELECT budgetResiduo
    FROM PROGETTO
    WHERE nome = nomeProgettoInput;
END
$ DELIMITER ;

# visualizza affidabilità per utente creatore
DELIMITER $
CREATE PROCEDURE VisualizzaAffidabilita(IN emailInput VARCHAR(255))
BEGIN
    SELECT affidabilita
    FROM CREATORE
    WHERE emailUtente = emailInput;
END 
$ DELIMITER ;

# Inserimento di un commento relativo ad un progetto
DELIMITER $
CREATE PROCEDURE InserisciCommentoProgetto(IN emailUtente VARCHAR(150), IN nomeProgetto VARCHAR(50), IN testoCommento VARCHAR(255))
BEGIN
    DECLARE utenteEsistente INT;
    DECLARE progettoEsistente INT;
    DECLARE emailCreatore VARCHAR(150);

    SET utenteEsistente = ( SELECT COUNT(*) FROM UTENTE WHERE email = emailUtente );
	SET progettoEsistente = ( SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgetto );
	SET emailCreatore = ( SELECT emailUtenteCreatore FROM PROGETTO WHERE nome = nomeProgetto );

    IF ((utenteEsistente > 0) AND (progettoEsistente > 0)) THEN
        INSERT INTO COMMENTO (dataCommento, testo, emailUtente, emailUtenteCreatore, nomeProgetto) VALUES (CURRENT_TIMESTAMP(), testoCommento, emailUtente, emailCreatore, nomeProgetto);
    END IF;
END 
$ DELIMITER ;

# inserire risposta ad un commento da parte di un creatore
DELIMITER $
CREATE PROCEDURE InserisciRispostaCommento(IN idCommento INT, IN testoRispostaInput VARCHAR(255))
BEGIN
    UPDATE COMMENTO
    SET testoRisposta = testoRispostaInput,
        dataRisposta = CURRENT_TIMESTAMP()
    WHERE (id = idCommento);
END 
$ DELIMITER ;

# Inserimento di una candidatura per un profilo rihiesto per la realizzazione di un progetto software
DELIMITER $
CREATE PROCEDURE InserisciCandidatura(IN inEmail VARCHAR(150), IN inProfilo VARCHAR(50))
BEGIN
    DECLARE utenteEsistente INT DEFAULT 0;
    DECLARE profiloEsistente INT DEFAULT 0;
    DECLARE skillMatch INT DEFAULT 0;
    DECLARE totalRequired INT DEFAULT 0;
    DECLARE candidaturaEsistente INT DEFAULT 0;

    SET utenteEsistente = (SELECT COUNT(*) FROM UTENTE WHERE email = inEmail);
    SET profiloEsistente = (SELECT COUNT(*) FROM PROFILO WHERE nome = inProfilo);

    IF (utenteEsistente > 0 AND profiloEsistente > 0) THEN
        SET candidaturaEsistente = (SELECT COUNT(*) FROM CANDIDATURA WHERE emailUtente = inEmail AND nomeProfilo = inProfilo);
        IF (candidaturaEsistente = 0) THEN
            SET skillMatch = (
                SELECT COUNT(*) 
                FROM RICHIESTA R 
                JOIN INDICAZIONE I ON R.competenzaSkill = I.competenzaSkill
                WHERE R.nomeProfilo = inProfilo AND I.emailUtente = inEmail AND I.livello >= R.livelloRichiesto
            );
            SET totalRequired = (SELECT COUNT(*) FROM RICHIESTA WHERE nomeProfilo = inProfilo);

            IF skillMatch = totalRequired THEN
                INSERT INTO CANDIDATURA (emailUtente, nomeProfilo, stato) VALUES (inEmail, inProfilo, 'in attesa');
            END IF;
        END IF;
    END IF;
END
$ DELIMITER ;
#----------------------------------------------------------------------------------------------------------------------------------------
# 2 - OPERAZIONI CHE RIGUARDANO SOLO GLI AMMINISTRATORI:

# Inserimento di una nuova stringa nella lista delle competenze
DELIMITER $
CREATE PROCEDURE InserisciCompetenza(IN nuovaCompetenza VARCHAR(150))
BEGIN
    DECLARE competenzaEsistente INT;
    SET competenzaEsistente = (SELECT COUNT(*) FROM SKILL WHERE competenza = nuovaCompetenza);
    
    IF competenzaEsistente = 0 THEN
        INSERT INTO SKILL (competenza) VALUES (nuovaCompetenza);
    END IF;
END
$ DELIMITER ;

# In fase di autenticazione, oltre ad username e password viene richiesto anche il codice di sicurezza
DELIMITER $
CREATE PROCEDURE AutenticazioneAmministratore(IN email VARCHAR(150), IN passwordUtente VARCHAR(255), IN codiceSicurezza VARCHAR(50))
BEGIN
    SELECT * 
    FROM UTENTE U JOIN AMMINISTRATORE A ON U.email = A.emailUtente
    WHERE ((U.email = email) AND (U.passwordUtente = passwordUtente) AND (A.codiceSicurezza = codiceSicurezza));
END 
$ DELIMITER ;
#-------------------------------------------------------------------------------------------------------------------------------------
# 3 - OPERAZIONI CHE RIGUARDANO SOLO GLI UTENTI CREATORI:

# Inserimento di un nuovo progetto
DELIMITER $
CREATE PROCEDURE InserisciProgetto(IN nome VARCHAR(50), IN descrizione VARCHAR(255), IN budget DECIMAL(10,2), IN dataLimite DATE, 
								   IN emailUtenteCreatore VARCHAR(150), IN budgetResiduo DECIMAL(10,2))
BEGIN
    DECLARE creatoreEsistente INT;
    SET creatoreEsistente = (SELECT COUNT(*) FROM CREATORE WHERE emailUtente = emailUtenteCreatore);
    IF creatoreEsistente > 0 THEN
        INSERT INTO PROGETTO (nome, descrizione, dataInserimento, budget, dataLimite, stato, emailUtenteCreatore, budgetResiduo)
        VALUES (nome, descrizione, CURRENT_TIMESTAMP(), budget, dataLimite, 'aperto', emailUtenteCreatore, budget);
    END IF;
END 
$ DELIMITER ;

# Inserimento di un progetto software
DELIMITER $
CREATE PROCEDURE InserisciSoftware(IN nomeProgettoSoftware VARCHAR(50))
BEGIN
    DECLARE progettoEsistente INT;
    SET progettoEsistente = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgettoSoftware);

    IF progettoEsistente > 0 THEN
        INSERT INTO SOFTWARE (nomeProgetto) VALUES (nomeProgettoSoftware);
    END IF;
END
$ DELIMITER ;

# Inserimento di un progetto hardware
DELIMITER $
CREATE PROCEDURE InserisciHardware(IN nomeProgettoHardware VARCHAR(50))
BEGIN
    DECLARE progettoEsistente INT;
    SET progettoEsistente = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgettoHardware);

    IF progettoEsistente > 0 THEN
        INSERT INTO HARDWARE (nomeProgetto) VALUES (nomeProgettoHardware);
    END IF;
END 
$ DELIMITER ;

# Inserimento delle reward per un progetto
DELIMITER $
CREATE PROCEDURE InserisciReward(IN codice VARCHAR(50), IN descrizione VARCHAR(255), IN foto VARCHAR(255), IN nomeProgetto VARCHAR(50))
BEGIN
    DECLARE progettoEsistente INT;
    SET progettoEsistente = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgetto);
    
    IF progettoEsistente > 0 THEN
        INSERT INTO REWARD (codice, descrizione, foto, nomeProgetto)
        VALUES (codice, descrizione, foto, nomeProgetto);
    END IF;
END 
$ DELIMITER ;

# inserimento di componenti per progetti hardware
DELIMITER $
CREATE PROCEDURE InserisciComponente(IN nomeComp VARCHAR(50), IN descrizioneComp VARCHAR(255), IN prezzoComp DECIMAL(10,2), IN quantitaComp INT)
BEGIN
    INSERT INTO COMPONENTE (nome, descrizione, prezzo, quantita) VALUES (nomeComp, descrizioneComp, prezzoComp, quantitaComp);
END 
$ DELIMITER ;

# inserire collegamento tra le due tabelle hardware e componente
DELIMITER $
CREATE PROCEDURE InserisciComprensione(IN nomeProgetto VARCHAR(50), IN nomeComponente VARCHAR(50))
BEGIN
    INSERT INTO COMPRENSIONE(nomeProgettoHardware, nomeComponente) VALUES (nomeProgetto, nomeComponente);
END 
$ DELIMITER ;

# modifica riga da indicazione per aggiornare livello competenza
DELIMITER $
CREATE PROCEDURE AggiornaLivelloCompetenza(IN userEmail VARCHAR(150), IN skill VARCHAR(150), IN nuovoLivello INT)
BEGIN
    UPDATE INDICAZIONE
    SET livello = nuovoLivello
    WHERE ((emailUtente = userEmail) AND (competenzaSkill = skill));
END 
$ DELIMITER ;

# visualizza se la competenza esiste già per quell'utente 
DELIMITER $
CREATE PROCEDURE EsisteCompetenzaUtente(IN email VARCHAR(150), IN competenza VARCHAR(150))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM INDICAZIONE
    WHERE ((emailUtente = email) AND (competenzaSkill = competenza));
END 
$ DELIMITER ;

# Inserimento di foto relative ad un progetto
DELIMITER $
CREATE PROCEDURE InserisciFotoProgetto(IN fotoPath VARCHAR(255), IN nomeProgetto VARCHAR(50))
BEGIN
    DECLARE progettoEsistente INT;
    SET progettoEsistente = (SELECT COUNT(*) FROM PROGETTO WHERE nome = nomeProgetto);

    IF progettoEsistente > 0 THEN
        INSERT INTO FOTO (foto, nomeProgetto) VALUES (fotoPath, nomeProgetto);
    END IF;
END 
$ DELIMITER ;

# Inserimento di un profilo -solo per la realizzazione di un progetto software
DELIMITER $
CREATE PROCEDURE InserisciProfilo(IN nomeProfilo VARCHAR(50), IN nomeProgettoSoftware VARCHAR(50), IN competenzaSkill VARCHAR(50), IN livelloRichiesto INT)
BEGIN
    DECLARE progettoEsistente INT;
    DECLARE skillEsistente INT;
    DECLARE profiloEsistente INT;
    DECLARE richiestaEsistente INT;

    SET progettoEsistente = (SELECT COUNT(*) 
							 FROM PROGETTO 
							 WHERE nome = nomeProgettoSoftware);
    SET skillEsistente = (SELECT COUNT(*) 
						  FROM SKILL 
						  WHERE competenza = competenzaSkill);

    IF (progettoEsistente > 0 AND skillEsistente > 0) THEN

        SET profiloEsistente = (SELECT COUNT(*) 
								FROM PROFILO 
								WHERE ((nome = nomeProfilo) AND (nomeProgettoSoftware = nomeProgettoSoftware)));
        IF (profiloEsistente = 0) THEN
            INSERT INTO PROFILO (nome, nomeProgettoSoftware) VALUES (nomeProfilo, nomeProgettoSoftware);
        END IF;

        SET richiestaEsistente = (SELECT COUNT(*) 
								  FROM RICHIESTA AS R
								  WHERE ((R.nomeProfilo = nomeProfilo) AND (R.competenzaSkill = competenzaSkill)));
        IF (richiestaEsistente = 0) THEN
            INSERT INTO RICHIESTA (nomeProfilo, competenzaSkill, livelloRichiesto) VALUES (nomeProfilo, competenzaSkill, livelloRichiesto);
        END IF;
    END IF;
END 
$ DELIMITER ;

#visualizza immagini per progetto
DELIMITER $
CREATE PROCEDURE VisualizzaFotoProgetto(IN nomeProgetto VARCHAR(50))
BEGIN
    SELECT F.foto
    FROM FOTO AS F
    WHERE F.nomeProgetto = nomeProgetto;
END 
$ DELIMITER ;

# Accettazione o meno di una candidatura
DELIMITER $
CREATE PROCEDURE GestisciCandidatura(IN emailUtente VARCHAR(150), IN nomeProfilo VARCHAR(50), IN stato ENUM('accettata', 'rifiutata'))
BEGIN
    UPDATE CANDIDATURA AS C
    SET C.stato = stato
    WHERE C.emailUtente = emailUtente AND C.nomeProfilo = nomeProfilo;
END 
$ DELIMITER ;

# visualizza se il progetto è già esistente
DELIMITER $
CREATE PROCEDURE EsisteProgetto(IN nomeInput VARCHAR(100))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM PROGETTO
    WHERE nome = nomeInput;
END
$ DELIMITER ;

# visualizza se la reward è già esistente
DELIMITER $
CREATE PROCEDURE EsisteReward(IN codiceInput VARCHAR(100))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM REWARD
    WHERE codice = codiceInput;
END
$ DELIMITER ;

# visualizza se l'utente esiste o no
DELIMITER $
CREATE PROCEDURE EsisteUtente(IN emailInput VARCHAR(150))
BEGIN
    SELECT (COUNT(*) > 0) AS esiste
    FROM UTENTE
    WHERE email = emailInput;
END
$ DELIMITER ;

# visualizza se il profilo è già esistente
DELIMITER $
CREATE PROCEDURE EsisteProfilo(IN nomeInput VARCHAR(100))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM PROFILO
    WHERE nome = nomeInput;
END
$ DELIMITER ;

# visualizza se la componente è già presente
DELIMITER $
CREATE PROCEDURE EsisteComponente(IN nomeComponente VARCHAR(100))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM COMPONENTE
    WHERE nome = nomeComponente;
END
$ DELIMITER ;

# visualizza se la competenza è già presente
DELIMITER $
CREATE PROCEDURE EsisteCompetenza(IN competenzaInput VARCHAR(150))
BEGIN
    SELECT COUNT(*) AS esiste
    FROM SKILL
    WHERE (competenza = competenzaInput);
END 
$ DELIMITER ;

# ritorna le competenze del singolo utente
DELIMITER $
CREATE PROCEDURE GetCompetenzeUtente(IN email VARCHAR(150))
BEGIN
    SELECT competenzaSkill, livello
    FROM INDICAZIONE
    WHERE emailUtente = email;
END
$ DELIMITER ;

# calcola il nr_progetti
DELIMITER $
CREATE PROCEDURE NumeroProgettiCreatore(IN email VARCHAR(150))
BEGIN
    SELECT nr_progetti
    FROM CREATORE
    WHERE emailUtente = email;
END 
$ DELIMITER ;

# visualizza candidature per utente creatore
DELIMITER $
CREATE PROCEDURE VisualizzaCandidatureCreatore(IN emailCreatore VARCHAR(150))
BEGIN
    SELECT P.nomeProgettoSoftware AS nomeProgetto, C.emailUtente, P.nome AS nomeProfilo, R.competenzaSkill, I.livello AS livelloUtente
    FROM CANDIDATURA C JOIN PROFILO P ON C.nomeProfilo = P.nome JOIN RICHIESTA R ON P.nome = R.nomeProfilo JOIN PROGETTO PR ON PR.nome = P.nomeProgettoSoftware
		JOIN INDICAZIONE I ON I.emailUtente = C.emailUtente AND I.competenzaSkill = R.competenzaSkill
    WHERE ((PR.emailUtenteCreatore = emailCreatore) AND (I.livello >= R.livelloRichiesto) AND (C.stato = 'in attesa'));
END $
DELIMITER ;

# visualizza i top 3 progetti che hanno ottenuto i maggior finanziamenti (utilizza la chiamata alla view Top3ProgettiFinanziati)
DELIMITER $
CREATE PROCEDURE VisualizzaTop3ProgettiFinanziati()
BEGIN
    SELECT nome, percentuale
    FROM Top3ProgettiFinanziati
    ORDER BY percentuale DESC;
END 
$ DELIMITER ;

# visualizza i top 3 utenti che hanno finanziato di più i progetti (utilizza la chiamata alla view Top3UtentiFinanziatori)
DELIMITER $
CREATE PROCEDURE VisualizzaTop3UtentiFin()
BEGIN
    SELECT nickname, totaleFinanziato
    FROM Top3UtentiFinanziatori
    ORDER BY totaleFinanziato DESC;
END 
$ DELIMITER ;

# visualizza i top 3 utenti creatori con maggior valore di affidabilità (utilizza la chiamata alla view Top3UtentiAffidabili)
DELIMITER $
CREATE PROCEDURE VisualizzaTop3UtentiAff()
BEGIN
    SELECT nickname, affidabilita
    FROM Top3UtentiAffidabili
    ORDER BY affidabilita DESC;
END
$ DELIMITER ;

# Visualizza competenze
DELIMITER $
CREATE PROCEDURE visualizzaCompetenza()
BEGIN
    SELECT competenza FROM SKILL ORDER BY competenza;
END
$ DELIMITER ;

#---------------------------------------------------------------------------------------------------------------------------------------
# 4 - STATISTICHE VISIBILI A TUTTI GLI UTENTI: 
# IMPLEMENTARE CON LE VISTE!!!!

# Visualizzare la classifica degli utenti creatori, in base al loro valore di affidabilità. Mostrare solo il nisckname dei primi 3 utenti
DELIMITER $
CREATE VIEW ClassificaCreatori AS
SELECT nickname, affidabilita 
FROM CREATORE C
JOIN UTENTE U ON C.emailUtente = U.email
GROUP BY nickname, affidabilita
HAVING COUNT(*) = (
    SELECT MAX(classifica) FROM (
        SELECT COUNT(*) AS classifica FROM CREATORE GROUP BY affidabilita
    ) AS subquery
)
ORDER BY affidabilita DESC;
$ DELIMITER ;

# I progetti aperti che sono più vicini al proprio completamento(=minore differenza tra budget richiesto e somma totale dei finanziamenti ricevuti).
# Mostrare solo i primi 3 progetti
DELIMITER $
CREATE VIEW Top3ProgettiFinanziati AS
SELECT nome, ROUND((budget - budgetResiduo) / budget * 100, 1) AS percentuale
FROM PROGETTO
WHERE stato = 'aperto' AND (budget - budgetResiduo) >= (
	SELECT MIN(valore) 
    FROM (
		SELECT DISTINCT (budget - budgetResiduo) AS valore
		FROM PROGETTO
		WHERE stato = 'aperto'
		ORDER BY valore DESC
		LIMIT 3
	) AS top3
);
$ DELIMITER ;

# La classifica degli utenti, ordinati in base al totale di finanziamenti erogati. Mostrare solo i nickname dei primi 3 utenti
DELIMITER $
CREATE VIEW Top3UtentiFinanziatori AS
SELECT U.nickname, COALESCE(SUM(F.importo), 0) AS totaleFinanziato
FROM UTENTE U LEFT JOIN FINANZIAMENTO F ON U.email = F.emailUtente
GROUP BY U.nickname
HAVING totaleFinanziato >= (
    SELECT MIN(valore) 
    FROM (
        SELECT DISTINCT COALESCE(SUM(F2.importo), 0) AS valore
        FROM UTENTE U2 LEFT JOIN FINANZIAMENTO F2 ON U2.email = F2.emailUtente
        GROUP BY U2.nickname
        ORDER BY valore DESC
        LIMIT 3
    ) AS top3
)
ORDER BY totaleFinanziato DESC;
$ DELIMITER ;

# La classifica dei top 3 utenti creatori con maggior % di affidabilità
DELIMITER $
CREATE VIEW Top3UtentiAffidabili AS
SELECT U.nickname, C.affidabilita
FROM CREATORE C JOIN UTENTE U ON C.emailUtente = U.email
WHERE C.affidabilita >= (
    SELECT MIN(valore)
    FROM (
        SELECT DISTINCT affidabilita AS valore
        FROM CREATORE
        ORDER BY valore DESC
        LIMIT 3
    ) AS top3
)
ORDER BY C.affidabilita DESC;
$ DELIMITER ;

#---------------------------------------------------------------------------------------------------------------------------------------
# TRIGGER

# trigger che aggiorna il budget residuo dopo ogni finanziamento per quel determinato progetto
DELIMITER $
CREATE TRIGGER aggiornaBudgetResiduo
AFTER INSERT ON FINANZIAMENTO
FOR EACH ROW
BEGIN
    UPDATE PROGETTO
    SET budgetResiduo = budgetResiduo - NEW.importo
    WHERE nome = NEW.nomeProgetto;
END
$ DELIMITER ;

# aggiorna affidabilità ogni volta che il creatore crea un nuovo progetto
DELIMITER $
CREATE TRIGGER AggiornaAffidabilitaDopoCreazioneProgetto
AFTER INSERT ON PROGETTO
FOR EACH ROW
BEGIN
    DECLARE numProgetti INT DEFAULT 0;
    DECLARE numFinanziati INT DEFAULT 0;

    SELECT COUNT(*) INTO numProgetti
    FROM PROGETTO
    WHERE emailUtenteCreatore = NEW.emailUtenteCreatore;

    SELECT COUNT(DISTINCT P.nome) INTO numFinanziati
    FROM PROGETTO P
    JOIN FINANZIAMENTO F ON P.nome = F.nomeProgetto
    WHERE P.emailUtenteCreatore = NEW.emailUtenteCreatore;

    UPDATE CREATORE
    SET affidabilita = IF(numProgetti > 0, (numFinanziati * 100.0) / numProgetti, 0)
    WHERE emailUtente = NEW.emailUtenteCreatore;
END 
$ DELIMITER ;

# aggiorna affidabilità ogni volta che un utente finanzia il progetto di quell'utente creatore
DELIMITER $
CREATE TRIGGER AggiornaAffidabilitaDopoFinanziamento
AFTER INSERT ON FINANZIAMENTO
FOR EACH ROW
BEGIN
    DECLARE creatoreEmail VARCHAR(255);
    DECLARE numProgetti INT DEFAULT 0;
    DECLARE numFinanziati INT DEFAULT 0;

    SELECT emailUtenteCreatore INTO creatoreEmail
    FROM PROGETTO
    WHERE nome = NEW.nomeProgetto;

    SELECT COUNT(*) INTO numProgetti
    FROM PROGETTO
    WHERE emailUtenteCreatore = creatoreEmail;

    SELECT COUNT(DISTINCT P.nome) INTO numFinanziati
    FROM PROGETTO P
    JOIN FINANZIAMENTO F ON P.nome = F.nomeProgetto
    WHERE P.emailUtenteCreatore = creatoreEmail;

    UPDATE CREATORE
    SET affidabilita = IF(numProgetti > 0, (numFinanziati * 100.0) / numProgetti, 0)
    WHERE emailUtente = creatoreEmail;
END 
$ DELIMITER ;

# Cambiare lo stato del progetto in 'chiuso' quando il budget è raggiunto
DELIMITER $
CREATE TRIGGER ChiudiProgettoQuandoFinanziato
AFTER INSERT ON FINANZIAMENTO
FOR EACH ROW
BEGIN
    DECLARE totalFunds DECIMAL(10,2);
    
    SELECT SUM(importo) INTO totalFunds 
    FROM FINANZIAMENTO 
    WHERE nomeProgetto = NEW.nomeProgetto;
    
    IF (totalFunds >= (SELECT budget FROM PROGETTO WHERE nome = NEW.nomeProgetto)) THEN
        UPDATE PROGETTO 
        SET stato = 'chiuso' 
        WHERE nome = NEW.nomeProgetto;
    END IF;
END
$ DELIMITER ;

#Incrementare il numero di progetti di un creatore
DELIMITER $
CREATE TRIGGER IncrementaNrProgetti
AFTER INSERT ON PROGETTO
FOR EACH ROW
BEGIN
    UPDATE CREATORE 
    SET nr_progetti = nr_progetti + 1
    WHERE emailUtente = NEW.emailUtenteCreatore;
END
$ DELIMITER ;

# EVENTO: Chiudere i progetti scaduti
DELIMITER $
CREATE EVENT ChiudiProgettiScaduti
ON SCHEDULE EVERY 1 DAY
DO
BEGIN
    UPDATE PROGETTO
    SET stato = 'chiuso'
    WHERE ((dataLimite < CURDATE()) AND (stato = 'aperto'));
END 
$ DELIMITER ;