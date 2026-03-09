

IF OBJECT_ID('dbo.Transaccion', 'U') IS NOT NULL DROP TABLE dbo.Transaccion;
IF OBJECT_ID('dbo.Cuenta', 'U') IS NOT NULL DROP TABLE dbo.Cuenta;
IF OBJECT_ID('dbo.Cliente', 'U') IS NOT NULL DROP TABLE dbo.Cliente;
GO

CREATE TABLE dbo.Cliente
(
    ClienteId           INT IDENTITY(1,1) PRIMARY KEY,
    Identificacion      VARCHAR(20) NOT NULL UNIQUE,
    Nombres             VARCHAR(100) NOT NULL,
    Apellidos           VARCHAR(100) NOT NULL,
    Correo              VARCHAR(150) NULL,
    Telefono            VARCHAR(20) NULL,
    Estado              BIT NOT NULL DEFAULT 1,
    FechaCreacion       DATETIME NOT NULL DEFAULT GETDATE(),
    FechaActualizacion  DATETIME NULL
);
GO

CREATE TABLE dbo.Cuenta
(
    CuentaId            INT IDENTITY(1,1) PRIMARY KEY,
    ClienteId           INT NOT NULL,
    NumeroCuenta        VARCHAR(20) NOT NULL UNIQUE,
    Saldo               DECIMAL(18,2) NOT NULL DEFAULT 0,
    Estado              BIT NOT NULL DEFAULT 1,
    FechaCreacion       DATETIME NOT NULL DEFAULT GETDATE(),
    FechaActualizacion  DATETIME NULL,
    CONSTRAINT FK_Cuenta_Cliente FOREIGN KEY (ClienteId)
        REFERENCES dbo.Cliente(ClienteId)
);
GO

CREATE TABLE dbo.Transaccion
(
    TransaccionId       INT IDENTITY(1,1) PRIMARY KEY,
    CuentaId            INT NOT NULL,
    TipoTransaccion     CHAR(1) NOT NULL, -- C = Credito, D = Debito
    Monto               DECIMAL(18,2) NOT NULL,
    SaldoAnterior       DECIMAL(18,2) NOT NULL,
    SaldoNuevo          DECIMAL(18,2) NOT NULL,
    Descripcion         VARCHAR(250) NULL,
    FechaTransaccion    DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Transaccion_Cuenta FOREIGN KEY (CuentaId)
        REFERENCES dbo.Cuenta(CuentaId),
    CONSTRAINT CK_Transaccion_Tipo CHECK (TipoTransaccion IN ('C', 'D')),
    CONSTRAINT CK_Transaccion_Monto CHECK (Monto > 0)
);
GO



INSERT INTO dbo.Cliente (Identificacion, Nombres, Apellidos, Correo, Telefono)
VALUES
('0911111111', 'Juan', 'Perez', 'juan@email.com', '0991111111'),
('0922222222', 'Maria', 'Lopez', 'maria@email.com', '0992222222');
GO

INSERT INTO dbo.Cuenta (ClienteId, NumeroCuenta, Saldo)
VALUES
(1, '1000000001', 500.00),
(1, '1000000002', 1200.00),
(2, '1000000003', 300.00);
GO



IF OBJECT_ID('dbo.GestionarCliente', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GestionarCliente;
GO

CREATE PROCEDURE dbo.GestionarCliente
(
    @Accion             CHAR(1),
    @ClienteId          INT = NULL,
    @Identificacion     VARCHAR(20) = NULL,
    @Nombres            VARCHAR(100) = NULL,
    @Apellidos          VARCHAR(100) = NULL,
    @Correo             VARCHAR(150) = NULL,
    @Telefono           VARCHAR(20) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 'C'
    BEGIN
        INSERT INTO dbo.Cliente
        (
            Identificacion,
            Nombres,
            Apellidos,
            Correo,
            Telefono
        )
        VALUES
        (
            @Identificacion,
            @Nombres,
            @Apellidos,
            @Correo,
            @Telefono
        );

        SELECT SCOPE_IDENTITY() AS ClienteId;
        RETURN;
    END

    IF @Accion = 'R'
    BEGIN
        SELECT *
        FROM dbo.Cliente
        WHERE ClienteId = @ClienteId
          AND Estado = 1;
        RETURN;
    END

    IF @Accion = 'L'
    BEGIN
        SELECT *
        FROM dbo.Cliente
        WHERE Estado = 1
        ORDER BY ClienteId DESC;
        RETURN;
    END

    IF @Accion = 'U'
    BEGIN
        UPDATE dbo.Cliente
        SET Identificacion = @Identificacion,
            Nombres = @Nombres,
            Apellidos = @Apellidos,
            Correo = @Correo,
            Telefono = @Telefono,
            FechaActualizacion = GETDATE()
        WHERE ClienteId = @ClienteId;

        SELECT @ClienteId AS ClienteId;
        RETURN;
    END

    IF @Accion = 'D'
    BEGIN
        UPDATE dbo.Cliente
        SET Estado = 0,
            FechaActualizacion = GETDATE()
        WHERE ClienteId = @ClienteId;

        SELECT @ClienteId AS ClienteId;
        RETURN;
    END

    RAISERROR('Accion no valida.', 16, 1);
END
GO


IF OBJECT_ID('dbo.ObtenerClientePorIdentificacion', 'P') IS NOT NULL
    DROP PROCEDURE dbo.ObtenerClientePorIdentificacion;
GO

CREATE PROCEDURE dbo.ObtenerClientePorIdentificacion
(
    @Identificacion VARCHAR(20)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        c.ClienteId,
        c.Identificacion,
        c.Nombres,
        c.Apellidos,
        c.Correo,
        c.Telefono,
        cu.CuentaId,
        cu.NumeroCuenta,
        cu.Saldo
    FROM dbo.Cliente c
    LEFT JOIN dbo.Cuenta cu
        ON c.ClienteId = cu.ClienteId
       AND cu.Estado = 1
    WHERE c.Identificacion = @Identificacion
      AND c.Estado = 1;
END
GO



IF OBJECT_ID('dbo.InsertarTransaccion', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertarTransaccion;
GO

CREATE PROCEDURE dbo.InsertarTransaccion
(
    @CuentaId            INT,
    @TipoTransaccion     CHAR(1), -- C o D
    @Monto               DECIMAL(18,2),
    @Descripcion         VARCHAR(250) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SaldoActual DECIMAL(18,2);
    DECLARE @SaldoNuevo  DECIMAL(18,2);

    BEGIN TRY
        BEGIN TRAN;

        IF @TipoTransaccion NOT IN ('C', 'D')
        BEGIN
            RAISERROR('Tipo de transaccion invalido. Solo C o D.', 16, 1);
        END

        IF @Monto <= 0
        BEGIN
            RAISERROR('El monto debe ser mayor a cero.', 16, 1);
        END

        SELECT @SaldoActual = Saldo
        FROM dbo.Cuenta WITH (UPDLOCK, ROWLOCK)
        WHERE CuentaId = @CuentaId
          AND Estado = 1;

        IF @SaldoActual IS NULL
        BEGIN
            RAISERROR('La cuenta no existe o esta inactiva.', 16, 1);
        END

        IF @TipoTransaccion = 'C'
            SET @SaldoNuevo = @SaldoActual + @Monto;
        ELSE
            SET @SaldoNuevo = @SaldoActual - @Monto;

        IF @SaldoNuevo < 0
        BEGIN
            RAISERROR('Saldo insuficiente para realizar el debito.', 16, 1);
        END

        UPDATE dbo.Cuenta
        SET Saldo = @SaldoNuevo,
            FechaActualizacion = GETDATE()
        WHERE CuentaId = @CuentaId;

        INSERT INTO dbo.Transaccion
        (
            CuentaId,
            TipoTransaccion,
            Monto,
            SaldoAnterior,
            SaldoNuevo,
            Descripcion
        )
        VALUES
        (
            @CuentaId,
            @TipoTransaccion,
            @Monto,
            @SaldoActual,
            @SaldoNuevo,
            @Descripcion
        );

        COMMIT TRAN;

        SELECT 
            SCOPE_IDENTITY() AS TransaccionId,
            @CuentaId AS CuentaId,
            @SaldoActual AS SaldoAnterior,
            @SaldoNuevo AS SaldoNuevo;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        THROW;
    END CATCH
END
GO