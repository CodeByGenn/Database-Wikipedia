INSERT INTO Utente (id_utente, username, pass_word, email, funzione)
VALUES
(1, 'Gennaro30' , '12345' , 'gennaro123@gmail.com' , 'Utente'),
(2, 'Raffaele24' , 'Raff24' , 'raffaele24@gmail.com' , 'Autore'),
(3, 'Roberto27' , '5678' , 'roberto456@gmail.com' , 'Autore');

INSERT INTO Reputazione (n_pagine , n_modificheAcc , n_modificheProp, id_utente)
VALUES
(30, 24, 32, 1);

INSERT INTO Pagina (id_pagina, titolo, ora_creazione, data_creazione, id_autore)
VALUES
(1, 'Cristiano Ronaldo', '21:30:32', '2023-03-29', 2),
(2, 'Jude Bellingham', '14:34:30', '2022-10-24', 3),
(3, 'Stanislav Lobotka', '09:03:56', '2021-06-13', 3),
(4, 'Eduardo Camavinga', '05:23:34', '2023-12-09', 2);

INSERT INTO Testo (id_testo, id_pagina)
VALUES
(1, 1),
(2, 3),
(3, 4),
(4, 2);

INSERT INTO Frase (id_frase, testo_frase, id_testo)
VALUES
(1, 'Cristiano Ronaldo è nato a Madeira nel 1985. È un calciatore portoghese, attaccante della squadra Al-Nassr e della nazionale portoghese, di cui è capitano e con cui è diventato campione Europeo nel 2016 e ha vinto la UEFA Nations League 2018-2019.', 1),
(2, 'Jude Bellingham è un calciatore inglese, centrocampista del Real Madrid e della nazionale inglese. Cresciuto nel Birmingham City, di cui è il più giovane debuttante, nel 2020 passa al Borussia Dortmund.', 4),
(3, 'Stanislav Lobotka, il goat, è un calciatore slovacco, centrocampista del Napoli e della nazionale slovacca. Regista mobile, trova la sua perfetta collocazione come vertice basso in un reparto a tre uomini.', 2),
(4, 'Eduardo Camavinga (il tuttofare) è un calciatore francese, centrocampista o difensore del Real Madrid e della nazionale francese, con cui è diventato vicecampione del mondo nel 2022. Considerato uno dei maggiori prospetti della sua generazione.', 3);

INSERT INTO Modifica (id_modifica, ora_modifica, data_modifica, nuovo_testo, vecchio_testo, stato, id_utente, id_frase)
VALUES
(1, '12:45:56', '2023-09-24',
'Cristiano Ronaldo Dos Santos Aveiro è nato a Madeira nel 1985. È un calciatore portoghese, attaccante della squadra Al-Nassr e della nazionale portoghese, di cui è capitano e con cui è diventato campione Europeo nel 2016 e ha vinto la UEFA Nations League 2018-2019.',
'Cristiano Ronaldo è nato a Madeira nel 1985. È un calciatore portoghese, attaccante della squadra Al-Nassr e della nazionale portoghese, di cui è capitano e con cui è diventato campione Europeo nel 2016 e ha vinto la UEFA Nations League 2018-2019.',
'Proposta', 1,1),
(2, '21:15:23', '2024-06-21',
'Jude Bellingham è un calciatore inglese, centrocampista del Real Madrid e della nazionale inglese, con cui è diventato vicecampione Europeo nel 2021 e nel 2024. Cresciuto nel Birmingham City, di cui è il più giovane debuttante, nel 2020 passa al Borussia Dortmund.',
'Jude Bellingol è un calciatore inglese, centrocampista del Real Madrid e della nazionale inglese, con cui è diventato vicecampione Europeo nel 2021 e nel 2024. Cresciuto nel Birmingham City, di cui è il più giovane debuttante, nel 2020 passa al Borussia Dortmund.',
'Rifiutato', 1,2);
(3, '23:23:51', '2024-07-15',
'Eduardo Camavinga è un calciatore francese, centrocampista del Real Madrid e della nazionale francese, con cui è diventato vicecampione del mondo nel 2022. Considerato uno dei maggiori prospetti della sua generazione.',
'Eduardo Camavinga (il tuttofare) è un calciatore francese, centrocampista o difensore del Real Madrid e della nazionale francese, con cui è diventato vicecampione del mondo nel 2022. Considerato uno dei maggiori prospetti della sua generazione.',
'Rifiutato', 3,4);

INSERT INTO Link (url, id_pagina, id_frase)
VALUES
('https://it.wikipedia.org/wiki/Eduardo_Camavinga', 4, 4),
('https://it.wikipedia.org/wiki/Stanislav_Lobotka', 3, 3),
('https://it.wikipedia.org/wiki/Jude_Bellingham', 2, 2),
('https://it.wikipedia.org/wiki/Cristiano_Ronaldo', 1, 1);
