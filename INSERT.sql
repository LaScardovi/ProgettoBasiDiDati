USE BOSTARTER;
# POPOLARE IL DB

# SKILL Competenze
INSERT INTO SKILL(competenza) VALUES ('AI'), ('Machine Learning'), ('Programmazione'), ('Elettronica'), ('Robotica');

# UTENTE con Stored Procedure per evitare duplicati
#CALL InserisciUtente('sofia@email.com', 'Sofia', 'Scardovi', 'SofiaS', 2003, 'Imola', '123');
#CALL InserisciUtente('alessia@email.com', 'Alessia', 'Dietti', 'AlessiaD', 2003, 'Bologna', '456');
#CALL InserisciUtente('antonella@email.com', 'Antonella', 'Candia', 'AntonellaC', 2000, 'Argentina', '789');

# AMMINISTRATORI
#INSERT INTO AMMINISTRATORE (emailUtente, codiceSicurezza) VALUES ('sofia@email.com', 'SEC123');
#INSERT INTO AMMINISTRATORE (emailUtente, codiceSicurezza) VALUES ('alessia@email.com', 'SEC456');

# CREATORI
#INSERT INTO CREATORE (emailUtente) VALUES ('sofia@email.com'), ('alessia@email.com');

# INSERIMENTO PROGETTI con Stored Procedure
#CALL InserisciProgetto('Progetto AI', 'Sviluppo di un modello AI avanzato.', 5000, '2025-06-01','sofia@email.com');
#CALL InserisciProgetto('Robot Domestico', 'Creazione di un robot per la casa.', 8000, '2025-07-01', 'sofia@email.com');
#CALL InserisciProgetto('App Fitness', 'Applicazione per monitorare gli allenamenti.', 3000, '2025-08-01', 'alessia@email.com');
#CALL InserisciProgetto('Drone Intelligente', 'Drone con capacità AI per sorveglianza.', 10000, '2025-09-01', 'alessia@email.com');

# PROGETTI HARDWARE E SOFTWARE
#INSERT INTO SOFTWARE (nomeProgetto) VALUES ('Progetto AI'), ('App Fitness');
#INSERT INTO HARDWARE (nomeProgetto) VALUES ('Robot Domestico'), ('Drone Intelligente');

# PROFILI progetti Software
#INSERT INTO PROFILO (nome, nomeProgettoSoftware) VALUES ('AI Developer', 'Progetto AI');
#INSERT INTO PROFILO (nome, nomeProgettoSoftware) VALUES ('Programmatore Python', 'App Fitness');

# SKILL UTENTE con Stored Procedure
#CALL InserisciSkillUtente('sofia@email.com', 'Elettronica', 5);
#CALL InserisciSkillUtente('alessia@email.com', 'Programmazione', 4);
#CALL InserisciSkillUtente('antonella@email.com', 'Elettronica', 3);
#CALL InserisciSkillUtente('antonella@email.com', 'Programmazione', 5);

# SKILL RICHIESTE per i Profili
#INSERT INTO RICHIESTA (nomeProfilo, competenzaSkill, livelloRichiesto) VALUES ('AI Developer', 'AI', 4);
#INSERT INTO RICHIESTA (nomeProfilo, competenzaSkill, livelloRichiesto) VALUES ('Programmatore Python', 'Programmazione', 3);

# REWARD per i Progetti
#CALL InserisciReward('REW001', 'Accesso anticipato al prodotto', 'reward1.jpg', 'Progetto AI');
#CALL InserisciReward('REW002', 'Maglietta esclusiva', 'reward2.jpg', 'Robot Domestico');
#CALL InserisciReward('REW003', 'Tazza personalizzata', 'reward3.jpg', 'App Fitness');
#CALL InserisciReward('REW004', 'Sconto speciale sul prodotto finale', 'reward4.jpg', 'Drone Intelligente');

#FINANZIAMENTI con Stored Procedure
#CALL EffettuaFinanziamento('antonella@email.com', 200, 'Progetto AI', 'REW001');
#CALL EffettuaFinanziamento('alessia@email.com', 500, 'Robot Domestico', 'REW002');
#CALL EffettuaFinanziamento('sofia@email.com', 150, 'App Fitness', 'REW003');
#CALL EffettuaFinanziamento('sofia@email.com', 300, 'Drone Intelligente', 'REW004');

# CANDIDATURE con Stored Procedure
#CALL InserisciCandidatura('antonella@email.com', 'AI Developer');
#CALL InserisciCandidatura('alessia@email.com', 'Programmatore Python');
#CALL InserisciCandidatura('sofia@email.com', 'AI Developer');
#CALL InserisciCandidatura('antonella@email.com', 'Programmatore Python');


# COMMENTI sui Progetti con Stored Procedure
#CALL InserisciCommentoProgetto('alessia@email.com', 'Progetto AI', 'Ottima idea!');
#CALL InserisciCommentoProgetto('sofia@email.com', 'App Fitness', 'Interessante progetto');

# RISPOSTA al Commento con ID 1
#CALL InserisciRispostaCommento(1, 'Grazie per il feedback!');

#CALL InserisciCompetenza('CSS3');
#CALL InserisciCompetenza('JavaScript');
#CALL InserisciCompetenza('MySQL');
#CALL InserisciCompetenza('PHP');

#CALL visualizzaCommentiPerCreatore('alessia@email.com');
#CALL visualizzaCommentiPerCreatore('sofia@email.com');

#CALL VisualizzaCandidatureCreatore('alessia@email.com');