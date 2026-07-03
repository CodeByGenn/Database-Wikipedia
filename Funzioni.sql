-- FUNZIONE PER CONTROLLARE IL RUOLO DELL'UTENTE PRIMA DI INSERIRE UNA PAGINA
CREATE OR REPLACE FUNCTION controllo_autore_funzione()
RETURNS TRIGGER AS $$
BEGIN
    -- Verifica se l'utente ha il ruolo di "Autore"
    IF (SELECT funzione FROM utente WHERE id_utente = NEW.id_autore) != 'Autore' THEN
        RAISE EXCEPTION 'Devi essere autore per creare una pagina.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- TRIGGER PER IL CONTROLLO DEL RUOLO DELL'AUTORE
CREATE TRIGGER controlloAutore
BEFORE INSERT ON pagina
FOR EACH ROW
EXECUTE FUNCTION controllo_autore_funzione();

-- FUNZIONE PER VERIFICARE CHE IL TESTO SIA CAMBIATO PRIMA DI UNA MODIFICA
CREATE OR REPLACE FUNCTION check_testo_funzione()
RETURNS TRIGGER AS $$
BEGIN
    -- Verifica che il testo sia cambiato
    IF NEW.vecchio_testo = NEW.nuovo_testo THEN
        RAISE EXCEPTION 'Il contenuto non è stato cambiato.';
    END IF;
    RETURN NEW; -- Restituisce il nuovo record per continuare l’operazione
END;
$$ LANGUAGE plpgsql;

-- TRIGGER PER IL CONTROLLO DEL TESTO NELLE MODIFICHE
CREATE TRIGGER checkTesto
BEFORE INSERT OR UPDATE ON Modifica
FOR EACH ROW
EXECUTE FUNCTION check_testo_funzione();



-- FUNZIONE PER CONTROLLARE LO USERNAME
CREATE OR REPLACE FUNCTION controlloUsername()
RETURNS TRIGGER AS $$
BEGIN
-- Controlla se esiste già un utente con lo stesso username
IF EXISTS (SELECT 1 FROM UTENTE WHERE username = NEW.username)
THEN
RAISE EXCEPTION 'L’utente con questo username è già registrato';
END IF;
-- Se lo username è unico, consenti l’inserimento
RETURN NEW;
END;

$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_controlloUsername
BEFORE INSERT ON UTENTE
FOR EACH ROW
EXECUTE FUNCTION controlloUsername();


-- FUNZIONE PER CALCOLARE LA REPUTAZIONE DELL’UTENTE
CREATE OR REPLACE FUNCTION calcolaReputazione(id_utente_param INT)
RETURNS FLOAT AS $$
DECLARE
    numeroPagine INT := 0;
    numeroModificheAcc INT := 0;
    numeroModificheProp INT := 0;
    reputazione FLOAT := 0;
BEGIN
    -- Conta il numero di pagine create dall'utente
    SELECT COUNT(*) INTO numeroPagine
    FROM PAGINA
    WHERE id_autore = id_utente_param;

    -- Conta il numero di modifiche accettate dell'utente
    SELECT SUM(n_modificheAcc) INTO numeroModificheAcc
    FROM REPUTAZIONE
    WHERE id_utente = id_utente_param;

    -- Conta il numero di modifiche proposte dell'utente
    SELECT SUM(n_modificheProp) INTO numeroModificheProp
    FROM REPUTAZIONE
    WHERE id_utente = id_utente_param;

    -- Gestisce i casi NULL
    IF numeroModificheAcc IS NULL THEN
        numeroModificheAcc := 0;
    END IF;

    IF numeroModificheProp IS NULL THEN
        numeroModificheProp := 0;
    END IF;

    -- Calcola la reputazione
    IF numeroModificheProp > 0 THEN
        reputazione := numeroModificheAcc::FLOAT / numeroModificheProp;
    ELSE
        reputazione := 0;
    END IF;

    -- Restituisce la reputazione
    RETURN reputazione;
END;
$$ LANGUAGE plpgsql;



CREATE OR REPLACE FUNCTION accettaRifiutaModifica()
RETURNS TRIGGER AS $$
DECLARE
    id_testo_var INT;
    nuovo_testo_var TEXT;  
    id_pagina_modificata INT;
    id_autore_pagina INT;
    id_autore_modifica INT;
BEGIN
    -- Recuperiamo i dati della modifica
    SELECT t.id_testo, m.nuovo_testo, m.id_utente
    INTO id_testo_var, nuovo_testo_var, id_autore_modifica
    FROM MODIFICA m JOIN FRASE f ON f.id_frase = m.id_frase
	JOIN TESTO t ON t.id_testo = f.id_testo
    WHERE m.id_modifica = NEW.id_modifica;

    -- Verifichiamo se la modifica esiste
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Modifica non trovata.';
    END IF;

    -- Recuperiamo l’ID della pagina e il suo autore
    SELECT P.id_pagina, P.id_autore
    INTO id_pagina_modificata, id_autore_pagina
    FROM TESTO T
    JOIN PAGINA P ON T.id_pagina = P.id_pagina
    WHERE T.id_testo = id_testo_var;

    -- Verifica che l’utente sia autorizzato
    IF NEW.id_utente <> id_autore_pagina AND NEW.id_utente <> id_autore_modifica THEN
        RAISE EXCEPTION 'Solo l’autore della pagina o l’autore della modifica possono accettare o rifiutare.';
    END IF;

    -- Se la modifica viene accettata, aggiorniamo il testo della frase
    IF NEW.stato = 'Accettato' THEN
        UPDATE FRASE
        SET testo_frase = nuovo_testo_var  
        WHERE id_testo = id_testo_var;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_Modifica
BEFORE UPDATE ON MODIFICA
FOR EACH ROW
WHEN (OLD.stato IS DISTINCT FROM NEW.stato)
EXECUTE FUNCTION accettaRifiutaModifica()


CREATE OR REPLACE FUNCTION visualizza_pagineAutore(pag_id_autore INT)
RETURNS TABLE (
    id_pagina INT,
    titolo VARCHAR(50),
    data_creazione DATE,
    ora_creazione TIME
) AS $$
BEGIN
    RETURN QUERY
    SELECT p.id_pagina, p.titolo, p.data_creazione, p.ora_creazione
    FROM PAGINA p
    WHERE p.id_autore = pag_id_autore;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION cerca_pagina(titolo_pagina VARCHAR(50))
RETURNS TABLE(id_pagina INT, titolo VARCHAR(50), testo_corrente VARCHAR(255), collegamenti VARCHAR(255)) AS $$
BEGIN
    -- Restituiamo l'id della pagina, il titolo, il testo corrente e i collegamenti
    RETURN QUERY
    SELECT 
        P.id_pagina, 
        P.titolo, 
        F.testo_frase AS testo_corrente,
        L.url AS collegamenti
    FROM 
        PAGINA P
    JOIN TESTO T ON P.id_pagina = T.id_pagina
    JOIN FRASE F ON T.id_testo = F.id_testo
    LEFT JOIN Link L ON P.id_pagina = L.id_pagina
    WHERE P.titolo ILIKE '%' || titolo_pagina || '%'   -- Cerca per titolo (case-insensitive)
    ORDER BY P.id_pagina;  -- Ordina i risultati, se necessario
END;
$$ LANGUAGE plpgsql;

 
CREATE OR REPLACE FUNCTION visualizzaModificheAutore(pag_id_autore INT)
RETURNS TABLE (
   id_pagina INT,
   titolo VARCHAR(50),
   data_creazione DATE,
   ora_creazione TIME ) AS $$
BEGIN
   RETURN QUERY
   SELECT DISTINCT P.id_pagina, P.titolo, P.data_creazione, P.ora_creazione
   FROM PAGINA p
   JOIN TESTO t ON p.id_pagina = t.id_pagina
   JOIN FRASE f on f.id_testo = t.id_testo
   JOIN MODIFICA m ON F.id_frase = m.id_frase
   WHERE m.id_utente = pag_id_autore;
END;
$$ LANGUAGE plpgsql




