CREATE DATABASE IF NOT EXISTS campuscar;
USE campuscar;

DROP TABLE IF EXISTS detalle_venta;
DROP TABLE IF EXISTS Servicio;
DROP TABLE IF EXISTS Venta;
DROP TABLE IF EXISTS Inventario;
DROP TABLE IF EXISTS Vehiculo;
DROP TABLE IF EXISTS Vendedor;
DROP TABLE IF EXISTS Cliente;

CREATE TABLE Cliente (
id_cliente INT AUTO_INCREMENT PRIMARY KEY,
nombre VARCHAR(100) NOT NULL,
telefono VARCHAR(20) NOT NULL,
correo_electronico VARCHAR(120) NOT NULL,
cireccion  VARCHAR(200) NOT NULL,
CONSTRAINT chk_cliente_correo CHECK (correo_electronico LIKE '%@.%')


);

CREATE TABLE Vendedor(
id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
numero_empleado VARCHAR(20) NOT NULL UNIQUE,
nombre VARCHAR(100) NOT NULL,
fecha_contratacion DATE NOT NULL

);

CREATE TABLE Vehiculo (
id_vehiculo  INT AUTO_INCREMENT PRIMARY KEY,
vin CHAR(17) NOT NULL UNIQUE,
marca VARCHAR(50) NOT NULL,
modelo VARCHAR(50) NOT NULL,
anio SMALLINT NOT NULL,
precio DECIMAL (12,2) NOT NULL,
color VARCHAR(30) NOT NULL,
tipo_combustible ENUM ('gasolina','diesel','electrico','hibrido','gas') NOT NULL,
tipo_transmision ENUM ('manual''automatico') NOT NULL,
estado ENUM('nuevo''usado') NOT NULL,
CONSTRAINT chk_vehiculo_precio CHECK (precio >=0),
CONSTRAINT chk_vehiculo_anio CHECK (anio BETWEEN 1900 AND 2100),
CONSTRAINT chk_vehiculo_vin CHECK (CHAR_LENGTH(VIN) = 17 )

);
CREATE TABLE Venta(
id_venta INT AUTO_INCREMENT PRIMARY KEY,
id_cliente INT NOT NULL,
id_vendedor INT NOT NULL,
fecha_venta DATE NOT NULL,
total DECIMAL (12,2) NOT NULL DEFAULT 0,
metodo_pago ENUM ('tarjeta',' transferencia', 'efectivo','otro') NOT NULL,
CONSTRAINT chk_venta_total CHECK (total >= 0),
CONSTRAINT fk_venta_cliente
FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
ON DELETE RESTRICT ON UPDATE CASCADE ,
CONSTRAINT fk_venta_vendedor
FOREIGN KEY (id_vendedor) REFERENCES Vendedor(id_vendedor)
ON DELETE RESTRICT ON UPDATE CASCADE

);
CREATE TABLE Detalle_Venta (
id_venta INT NOT NULL,
id_vehiculo INT NOT NULL,
precio_venta DECIMAL (12,2) NOT NULL,
PRIMARY KEY (id_venta, id_vehiculo),
UNIQUE KEY uq_vehiculo_vendido (id_vehiculo),
CONSTRAINT chk_detalle_precio CHECK (precio_venta >= 0 ),
CONSTRAINT fk_detalle_venta
FOREIGN KEY (id_venta) REFERENCES Venta(id_venta)
ON DELETE RESTRICT ON UPDATE CASCADE,
CONSTRAINT fk_detalle_vehiculo
FOREIGN KEY (id_vehiculo) REFERENCES vehiculo(id_vehiculo)
ON DELETE RESTRICT ON UPDATE CASCADE

);
CREATE TABLE Servicio (
id_servicio INT AUTO_INCREMENT PRIMARY KEY,
id_vehiculo INT NOT NULL,
id_cliente INT NULL,
tipo_servicio ENUM('preventico','correctivo','otro') NOT NULL,
costo DECIMAL (10,2) NOT NULL,
CONSTRAINT chk_servicio_costo CHECK (costo >= 0),
CONSTRAINT fk_servicio_vehiculo
FOREIGN KEY (id_vehiculo) REFERENCES vehiculo(id_vehiculo)
ON DELETE RESTRICT ON UPDATE CASCADE,
CONSTRAINT fk_servicio_cliente
FOREIGN KEY (id_cliente)REFERENCES Cliente(id_cliente)
ON DELETE RESTRICT ON UPDATE CASCADE
);
DELIMITER $$
CREATE TRIGGER  trg_detalle_validar_disponible
BEFORE INSERT ON Detalle_Venta FOR EACH ROW
BEGIN
IF NOT EXISTS (SELECT 1 FROM Inventario
WHERE id_vehiculo = NEW.id_vehiculo AND disponibilidad = 'disponible') THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El vehiculo no esta disponible para la venta';
END IF;
END$$

CREATE TRIGGER trg_detalles_despues_insertar
AFTER INSERT ON Detalle_Venta FOR EACH ROW
BEGIN
UPDATE Inventario SET disponibilidad = 'no disponible ' WHERE id_vehiculo = NEW.id_vehiculo;
UPDATE Venta SET total = total + NEW.precio_venta WHERE id_venta = NEW.id_venta;
END$$

DELIMITER ;















