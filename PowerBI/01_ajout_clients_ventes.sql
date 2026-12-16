
USE Ventes;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

/*
 SAZOTECH SOLUTIONS
 29 clients fictifs
 290 commandes
 580 lignes de vente

 Sans GPS - Compatible avec la cartographie
 basée sur AdresseComplete dans Power BI.

 Faire une sauvegarde avant execution.
*/

BEGIN TRY

    BEGIN TRANSACTION;

    CREATE TABLE #DemoClients (
        ClientId VARCHAR(5) NOT NULL PRIMARY KEY,
        NomSociete NVARCHAR(80) NOT NULL,
        Adresse NVARCHAR(120) NOT NULL,
        Ville NVARCHAR(50) NOT NULL,
        Region NVARCHAR(50) NOT NULL,
        Pays NVARCHAR(30) NOT NULL,
        CodePostal NVARCHAR(12) NOT NULL
    );

    INSERT INTO #DemoClients
    (ClientId, NomSociete, Adresse, Ville, Region, Pays, CodePostal)
    VALUES

    -- AUSTRALIE : 10 CLIENTS
    ('AUS01','Australie Demo - Sydney',
     '1 Martin Place','Sydney','New South Wales','Australie','2000'),

    ('AUS02','Australie Demo - Melbourne',
     '440 Collins Street','Melbourne','Victoria','Australie','3000'),

    ('AUS03','Australie Demo - Brisbane',
     '261 Queen Street','Brisbane','Queensland','Australie','4000'),

    ('AUS04','Australie Demo - Perth',
     '66 St Georges Terrace','Perth','Western Australia','Australie','6000'),

    ('AUS05','Australie Demo - Adelaide',
     '10 Franklin Street','Adelaide','South Australia','Australie','5000'),

    ('AUS06','Australie Demo - Canberra',
     '53 Alinga Street','Canberra',
     'Australian Capital Territory','Australie','2600'),

    ('AUS07','Australie Demo - Hobart',
     '9 Elizabeth Street','Hobart','Tasmania','Australie','7000'),

    ('AUS08','Australie Demo - Darwin',
     '48 Cavenagh Street','Darwin','Northern Territory','Australie','0800'),

    ('AUS09','Australie Demo - Newcastle',
     'Hunter Street','Newcastle','New South Wales','Australie','2300'),

    ('AUS10','Australie Demo - Gold Coast',
     'Cavill Avenue, Surfers Paradise','Gold Coast',
     'Queensland','Australie','4217'),

    -- MADAGASCAR : 4 CLIENTS
    ('MDG01','Madagascar Demo - Antananarivo',
     'Avenue de l Independence','Antananarivo',
     'Analamanga','Madagascar','101'),

    ('MDG02','Madagascar Demo - Toamasina',
     'Boulevard Joffre','Toamasina',
     'Atsinanana','Madagascar','501'),

    ('MDG03','Madagascar Demo - Antsirabe',
     'Avenue de l Independence','Antsirabe',
     'Vakinankaratra','Madagascar','110'),

    ('MDG04','Madagascar Demo - Mahajanga',
     'Avenue de France','Mahajanga',
     'Boeny','Madagascar','401'),

    -- ARABIE SAOUDITE : 5 CLIENTS
    ('SAU01','Arabie saoudite Demo - Riyadh',
     'Olaya Street','Riyadh','Riyadh','Arabie saoudite',''),

    ('SAU02','Arabie saoudite Demo - Jeddah',
     'Prince Mohammed Bin Abdulaziz Street','Jeddah',
     'Makkah','Arabie saoudite',''),

    ('SAU03','Arabie saoudite Demo - Dammam',
     'King Fahd Road','Dammam',
     'Eastern Province','Arabie saoudite',''),

    ('SAU04','Arabie saoudite Demo - Makkah',
     'Ibrahim Al Khalil Road','Makkah',
     'Makkah','Arabie saoudite',''),

    ('SAU05','Arabie saoudite Demo - Madinah',
     'King Faisal Road','Madinah',
     'Madinah','Arabie saoudite',''),

    -- CANADA : 10 CLIENTS
    ('CAN01','Canada Demo - Toronto',
     'Yonge Street','Toronto','Ontario','Canada',''),

    ('CAN02','Canada Demo - Montreal',
     'Rue Sainte-Catherine Ouest','Montreal','Quebec','Canada',''),

    ('CAN03','Canada Demo - Vancouver',
     'Robson Street','Vancouver','British Columbia','Canada',''),

    ('CAN04','Canada Demo - Ottawa',
     'Rideau Street','Ottawa','Ontario','Canada',''),

    ('CAN05','Canada Demo - Calgary',
     'Stephen Avenue','Calgary','Alberta','Canada',''),

    ('CAN06','Canada Demo - Edmonton',
     'Jasper Avenue','Edmonton','Alberta','Canada',''),

    ('CAN07','Canada Demo - Quebec',
     'Rue Saint-Jean','Quebec','Quebec','Canada',''),

    ('CAN08','Canada Demo - Winnipeg',
     'Portage Avenue','Winnipeg','Manitoba','Canada',''),

    ('CAN09','Canada Demo - Halifax',
     'Barrington Street','Halifax','Nova Scotia','Canada',''),

    ('CAN10','Canada Demo - Victoria',
     'Government Street','Victoria',
     'British Columbia','Canada','');

    -- VERIFICATION DES 29 CLIENTS
    IF (SELECT COUNT(*) FROM #DemoClients) <> 29
        THROW 53001, 'Jeu de donnees incomplet.', 1;

    -- EVITER LES DOUBLONS
    IF EXISTS (
        SELECT 1
        FROM dbo.Client c
        INNER JOIN #DemoClients d
            ON c.ClientId = d.ClientId
    )
        THROW 53002,
        'Un ou plusieurs ClientId existent deja. Insertion annulee.', 1;

    -- VERIFICATION DES LONGUEURS
    IF EXISTS (
        SELECT 1
        FROM #DemoClients d
        WHERE
            DATALENGTH(CONVERT(VARCHAR(MAX),d.NomSociete))
                > COL_LENGTH('dbo.Client','NomSociete')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Adresse))
                > COL_LENGTH('dbo.Client','Adresse')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Ville))
                > COL_LENGTH('dbo.Client','Ville')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Region))
                > COL_LENGTH('dbo.Client','Region')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Pays))
                > COL_LENGTH('dbo.Client','Pays')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.CodePostal))
                > COL_LENGTH('dbo.Client','CodePostal')
    )
        THROW 53003,
        'Un champ texte de dbo.Client est trop court.', 1;

    -- VERIFICATION DES TABLES NECESSAIRES
    IF (SELECT COUNT(*) FROM dbo.Produit WHERE PrixUnitaire > 0) < 2
        THROW 53004, 'Il faut au moins deux produits.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Employe)
        THROW 53005, 'Aucun employe disponible.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Transporteur)
        THROW 53006, 'Aucun transporteur disponible.', 1;

    -- INSERTION DES CLIENTS
    INSERT INTO dbo.Client
    (
        ClientId, NomSociete, ContactNom, ContactTitre,
        Adresse, Ville, Region, CodePostal,
        Pays, Telephone, Fax
    )
    SELECT
        ClientId, NomSociete, NULL, NULL,
        Adresse, Ville, Region, CodePostal,
        Pays, NULL, NULL
    FROM #DemoClients;

    -- PREPARATION DES COMMANDES
    DECLARE
        @NbEmployes INT = (SELECT COUNT(*) FROM dbo.Employe),
        @NbTransporteurs INT = (SELECT COUNT(*) FROM dbo.Transporteur),
        @NbProduits INT = (
            SELECT COUNT(*)
            FROM dbo.Produit
            WHERE PrixUnitaire > 0
        );

    DECLARE
        @i INT = 0,
        @ClientId VARCHAR(5),
        @EmployeId INT,
        @TransporteurId INT,
        @CommandeId INT,
        @Produit1 INT,
        @Produit2 INT,
        @Prix1 DECIMAL(18,4),
        @Prix2 DECIMAL(18,4),
        @DateCommande DATETIME;

    -- 290 COMMANDES / 580 LIGNES
    WHILE @i < 290
    BEGIN

        SELECT @ClientId = ClientId
        FROM (
            SELECT ClientId,
                   ROW_NUMBER() OVER(ORDER BY ClientId) AS rn
            FROM #DemoClients
        ) x
        WHERE rn = (@i % 29) + 1;

        SET @DateCommande =
            DATEADD(DAY, @i, CONVERT(DATETIME,'20250101',112));

        SELECT @EmployeId = EmployeId
        FROM (
            SELECT EmployeId,
                   ROW_NUMBER() OVER(ORDER BY EmployeId) AS rn
            FROM dbo.Employe
        ) x
        WHERE rn = (@i % @NbEmployes) + 1;

        SELECT @TransporteurId = TransporteurId
        FROM (
            SELECT TransporteurId,
                   ROW_NUMBER() OVER(ORDER BY TransporteurId) AS rn
            FROM dbo.Transporteur
        ) x
        WHERE rn = (@i % @NbTransporteurs) + 1;

        INSERT INTO dbo.Commande
        (
            ClientId, EmployeId, DateCommande,
            DateDemandee, DateExpedition,
            TransporteurId, Transport
        )
        VALUES
        (
            @ClientId,
            @EmployeId,
            @DateCommande,
            DATEADD(DAY,12,@DateCommande),
            DATEADD(DAY,2+(@i%5),@DateCommande),
            @TransporteurId,
            CAST(20+(@i%9)*7.5 AS DECIMAL(18,2))
        );

        SET @CommandeId = CONVERT(INT,SCOPE_IDENTITY());

        SELECT @Produit1 = ProduitId,
               @Prix1 = PrixUnitaire
        FROM (
            SELECT ProduitId, PrixUnitaire,
                   ROW_NUMBER() OVER(ORDER BY ProduitId) AS rn
            FROM dbo.Produit
            WHERE PrixUnitaire > 0
        ) x
        WHERE rn = (@i % @NbProduits) + 1;

        SELECT @Produit2 = ProduitId,
               @Prix2 = PrixUnitaire
        FROM (
            SELECT ProduitId, PrixUnitaire,
                   ROW_NUMBER() OVER(ORDER BY ProduitId) AS rn
            FROM dbo.Produit
            WHERE PrixUnitaire > 0
        ) x
        WHERE rn = ((@i+1) % @NbProduits) + 1;

        INSERT INTO dbo.LigneCommandes
        (
            CommandeId, ProduitId,
            PrixUnitaire, Quantite, Remise
        )
        VALUES
        (
            @CommandeId, @Produit1, @Prix1,
            4+(@i%13),
            CAST((@i%4)*0.05 AS DECIMAL(5,2))
        ),
        (
            @CommandeId, @Produit2, @Prix2,
            3+((@i*3)%11),
            CAST((@i%3)*0.05 AS DECIMAL(5,2))
        );

        SET @i = @i + 1;

    END;

    -- CONTROLES AVANT VALIDATION
    IF (
        SELECT COUNT(*)
        FROM dbo.Client c
        INNER JOIN #DemoClients d ON d.ClientId = c.ClientId
    ) <> 29
        THROW 53007, 'Erreur controle clients.', 1;

    IF (
        SELECT COUNT(*)
        FROM dbo.Commande o
        INNER JOIN #DemoClients d ON d.ClientId = o.ClientId
    ) <> 290
        THROW 53008, 'Erreur controle commandes.', 1;

    IF (
        SELECT COUNT(*)
        FROM dbo.LigneCommandes l
        INNER JOIN dbo.Commande o ON o.CommandeId = l.CommandeId
        INNER JOIN #DemoClients d ON d.ClientId = o.ClientId
    ) <> 580
        THROW 53009, 'Erreur controle lignes.', 1;

    COMMIT TRANSACTION;

    PRINT 'SUCCES : 29 clients, 290 commandes, 580 lignes.';
    PRINT 'Actualiser Power BI.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
