
USE Ventes;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

-- SAZOTECH SOLUTIONS
-- JEU DE SECOURS : 12 CLIENTS, 120 COMMANDES, 240 LIGNES
-- Aucun GPS. Ne modifie pas les clients existants.
-- Sauvegarder la base avant execution.

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE #ClientsDemo2
    (
        ClientId VARCHAR(5) PRIMARY KEY,
        NomSociete NVARCHAR(80),
        Adresse NVARCHAR(100),
        Ville NVARCHAR(50),
        Region NVARCHAR(50),
        CodePostal NVARCHAR(12),
        Pays NVARCHAR(30)
    );

    INSERT INTO #ClientsDemo2
    (ClientId, NomSociete, Adresse, Ville,
     Region, CodePostal, Pays)
    VALUES
    -- AUSTRALIE
    ('AUS11',N'SAZO Demo Cairns',
     N'Shields Street',N'Cairns',
     N'Queensland',N'4870',N'Australie'),

    ('AUS12',N'SAZO Demo Townsville',
     N'Flinders Street',N'Townsville',
     N'Queensland',N'4810',N'Australie'),

    ('AUS13',N'SAZO Demo Geelong',
     N'Moorabool Street',N'Geelong',
     N'Victoria',N'3220',N'Australie'),

    -- MADAGASCAR
    ('MDG05',N'SAZO Demo Fianarantsoa',
     N'Centre-ville',N'Fianarantsoa',
     N'Haute Matsiatra',N'301',N'Madagascar'),

    ('MDG06',N'SAZO Demo Antsiranana',
     N'Rue Colbert',N'Antsiranana',
     N'Diana',N'201',N'Madagascar'),

    ('MDG07',N'SAZO Demo Toliara',
     N'Centre-ville',N'Toliara',
     N'Atsimo-Andrefana',N'601',N'Madagascar'),

    -- ARABIE SAOUDITE
    ('SAU06',N'SAZO Demo Taif',
     N'Shubra District',N'Taif',
     N'Makkah',N'',N'Arabie saoudite'),

    ('SAU07',N'SAZO Demo Tabuk',
     N'King Fahd Road',N'Tabuk',
     N'Tabuk',N'',N'Arabie saoudite'),

    ('SAU08',N'SAZO Demo Abha',
     N'King Fahd Road',N'Abha',
     N'Asir',N'',N'Arabie saoudite'),

    -- CANADA
    ('CAN11',N'SAZO Demo Saskatoon',
     N'2nd Avenue North',N'Saskatoon',
     N'Saskatchewan',N'',N'Canada'),

    ('CAN12',N'SAZO Demo Regina',
     N'Victoria Avenue',N'Regina',
     N'Saskatchewan',N'',N'Canada'),

    ('CAN13',N'SAZO Demo Kelowna',
     N'Bernard Avenue',N'Kelowna',
     N'British Columbia',N'',N'Canada');

    -- CONTROLES AVANT INSERTION

    IF (SELECT COUNT(*) FROM #ClientsDemo2) <> 12
        THROW 54001, 'Nombre de clients incorrect.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.Client c
        JOIN #ClientsDemo2 d ON c.ClientId = d.ClientId
    )
        THROW 54002,
        'Identifiants deja presents. Aucune insertion.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM #ClientsDemo2 d
        WHERE
            DATALENGTH(CONVERT(VARCHAR(MAX),d.NomSociete))
                > COL_LENGTH('dbo.Client','NomSociete')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Adresse))
                > COL_LENGTH('dbo.Client','Adresse')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Ville))
                > COL_LENGTH('dbo.Client','Ville')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Region))
                > COL_LENGTH('dbo.Client','Region')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.CodePostal))
                > COL_LENGTH('dbo.Client','CodePostal')
         OR DATALENGTH(CONVERT(VARCHAR(MAX),d.Pays))
                > COL_LENGTH('dbo.Client','Pays')
    )
        THROW 54003,
        'Une colonne de Client est trop courte.', 1;

    IF (SELECT COUNT(*)
        FROM dbo.Produit
        WHERE PrixUnitaire > 0) < 2
        THROW 54004, 'Produits insuffisants.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Employe)
        THROW 54005, 'Aucun employe.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.Transporteur)
        THROW 54006, 'Aucun transporteur.', 1;

    -- INSERTION CLIENTS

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
    FROM #ClientsDemo2;

    -- PREPARATION DES COMMANDES

    DECLARE @NbEmployes INT =
        (SELECT COUNT(*) FROM dbo.Employe);

    DECLARE @NbTransporteurs INT =
        (SELECT COUNT(*) FROM dbo.Transporteur);

    DECLARE @NbProduits INT =
        (SELECT COUNT(*) FROM dbo.Produit
         WHERE PrixUnitaire > 0);

    DECLARE @i INT = 0;
    DECLARE @ClientId VARCHAR(5);
    DECLARE @EmployeId INT;
    DECLARE @TransporteurId INT;
    DECLARE @CommandeId INT;
    DECLARE @Produit1 INT;
    DECLARE @Produit2 INT;
    DECLARE @Prix1 DECIMAL(18,4);
    DECLARE @Prix2 DECIMAL(18,4);
    DECLARE @DateCommande DATETIME;

    WHILE @i < 120
    BEGIN
        -- Chaque client recoit 10 commandes

        SELECT @ClientId = ClientId
        FROM
        (
            SELECT ClientId,
                   ROW_NUMBER() OVER
                   (ORDER BY ClientId) AS rn
            FROM #ClientsDemo2
        ) x
        WHERE rn = (@i % 12) + 1;

        SELECT @EmployeId = EmployeId
        FROM
        (
            SELECT EmployeId,
                   ROW_NUMBER() OVER
                   (ORDER BY EmployeId) AS rn
            FROM dbo.Employe
        ) x
        WHERE rn = (@i % @NbEmployes) + 1;

        SELECT @TransporteurId = TransporteurId
        FROM
        (
            SELECT TransporteurId,
                   ROW_NUMBER() OVER
                   (ORDER BY TransporteurId) AS rn
            FROM dbo.Transporteur
        ) x
        WHERE rn = (@i % @NbTransporteurs) + 1;

        SET @DateCommande =
            DATEADD(DAY, @i,
                    CONVERT(DATETIME,'20250101',112));

        INSERT INTO dbo.Commande
        (
            ClientId, EmployeId, DateCommande,
            DateDemandee, DateExpedition,
            TransporteurId, Transport
        )
        VALUES
        (
            @ClientId, @EmployeId, @DateCommande,
            DATEADD(DAY,12,@DateCommande),
            DATEADD(DAY,3,@DateCommande),
            @TransporteurId,
            CAST(25 + (@i % 8)*5 AS DECIMAL(18,2))
        );

        SET @CommandeId = CONVERT(INT,SCOPE_IDENTITY());

        SELECT @Produit1 = ProduitId,
               @Prix1 = PrixUnitaire
        FROM
        (
            SELECT ProduitId, PrixUnitaire,
                   ROW_NUMBER() OVER
                   (ORDER BY ProduitId) AS rn
            FROM dbo.Produit
            WHERE PrixUnitaire > 0
        ) x
        WHERE rn = (@i % @NbProduits) + 1;

        SELECT @Produit2 = ProduitId,
               @Prix2 = PrixUnitaire
        FROM
        (
            SELECT ProduitId, PrixUnitaire,
                   ROW_NUMBER() OVER
                   (ORDER BY ProduitId) AS rn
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
            5 + (@i % 12), 0.05
        ),
        (
            @CommandeId, @Produit2, @Prix2,
            3 + (@i % 9), 0.10
        );

        SET @i = @i + 1;
    END;

    -- VERIFICATION AVANT COMMIT

    IF (
        SELECT COUNT(*)
        FROM dbo.Commande o
        JOIN #ClientsDemo2 d
            ON d.ClientId = o.ClientId
    ) <> 120
        THROW 54007, 'Erreur nombre commandes.', 1;

    IF (
        SELECT COUNT(*)
        FROM dbo.LigneCommandes l
        JOIN dbo.Commande o
            ON o.CommandeId = l.CommandeId
        JOIN #ClientsDemo2 d
            ON d.ClientId = o.ClientId
    ) <> 240
        THROW 54008, 'Erreur nombre lignes.', 1;

    COMMIT TRANSACTION;

    PRINT 'SUCCES : 12 clients, 120 commandes, 240 lignes.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

-- VERIFICATION FINALE PAR PAYS

SELECT
    c.Pays,
    COUNT(DISTINCT c.ClientId) AS Clients,
    COUNT(DISTINCT o.CommandeId) AS Commandes,
    COUNT(l.ProduitId) AS LignesVente
FROM dbo.Client c
LEFT JOIN dbo.Commande o
    ON o.ClientId = c.ClientId
LEFT JOIN dbo.LigneCommandes l
    ON l.CommandeId = o.CommandeId
WHERE c.ClientId IN
(
    'AUS11','AUS12','AUS13',
    'MDG05','MDG06','MDG07',
    'SAU06','SAU07','SAU08',
    'CAN11','CAN12','CAN13'
)
GROUP BY c.Pays
ORDER BY c.Pays;
GO
