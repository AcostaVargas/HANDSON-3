;; Archivo: facts.clp
;; ----------------------------------------------------------------------
;; DEFFACts: Define los hechos iniciales al ejecutar (reset)
;; ----------------------------------------------------------------------

(deffacts clientes
  (customer (customer-id 101) (name "Juan Perez") (address "Calle Falsa 123") (phone 3313073905))
  (customer (customer-id 102) (name "Maria Lopez") (address "Av. Siempre Viva 45") (phone 333222345))
  (customer (customer-id 103) (name "Bob Smith") (address "101 Main St") (phone 331567890))
)  	 

(deffacts productos
 	(smartphone (sku S-100) (marca apple) (modelo iPhone16) (color rojo) (precio 27000))
 	(smartphone (sku S-101) (marca samsung) (modelo Note21) (color negro) (precio 22000)) ; Note 21 para regla P02
 	(compu (sku C-200) (marca apple) (modelo macbookair) (ram 16GB) (precio 47000)) ; Macbook Air para regla P03
 	(compu (sku C-201) (marca dell) (modelo inspiron) (ram 8GB) (precio 15000))
    (accesorio (sku A-300) (nombre "Audifonos BT") (precio 1500))
    (accesorio (sku A-302) (nombre "Funda y Mica") (precio 500)) ; Accesorio para regla P04
    (accesorio (sku A-303) (nombre "Cargador Apple Extra") (precio 800)) ; Accesorio para regla P08
)

(deffacts tarjetas-y-vales
    (tarjetacred (grupo visa) (banco bbva) (numero 1234) (exp-date 01-26) (titular-id 101))
    (tarjetacred (grupo visa) (banco banamex) (numero 9012) (exp-date 05-27) (titular-id 102)) ; Banamex para regla P01
    (tarjetacred (grupo visa) (banco liverpool) (numero 5678) (exp-date 12-25) (titular-id 103)) ; Liverpool para regla P02
    (vale (codigo VALE10) (tipo porcentaje) (valor 10) (expiracion 12-24))
    (vale (codigo DESC500) (tipo monto) (valor 500) (expiracion 06-25))
)

(deffacts ordenes 
	(order (order-number 300) (customer-id 102) (tipo-pago tarjeta)) ; Maria: Tarjeta, compra Note 21
	(order (order-number 301) (customer-id 101) (tipo-pago contado)) ; Juan: Contado, compra Combo
	(order (order-number 302) (customer-id 103) (tipo-pago tarjeta)) ; Bob: Compra solo para disparar P02
)

(deffacts items-list
	; Maria (102) - Dispara P01 (iPhone 16)
	(line-item (order-number 300) (customer-id 102) (product-sku S-100) (quantity 1)) ; iPhone 16
    (line-item (order-number 300) (customer-id 102) (product-sku A-302) (quantity 1)) ; Funda y Mica (para P04)
	
    ; Juan (101) - Dispara P03 (Combo Contado) y P05 (VIP)
	(line-item (order-number 301) (customer-id 101) (product-sku S-100) (quantity 1)) ; iPhone 16
    (line-item (order-number 301) (customer-id 101) (product-sku C-200) (quantity 1)) ; MacBook Air
    (total-orden (order-number 301) (total-bruto 74000)) ; iPhone (27k) + MBAir (47k) = 74k (para P03 y P06)
    (vale-usado (order-number 301) (codigo VALE10)) ; Para regla P09
    
    ; Bob (103) - Dispara P02 (Note 21 con Liverpool)
    (line-item (order-number 302) (customer-id 103) (product-sku S-101) (quantity 1)) ; Samsung Note 21
    (total-orden (order-number 302) (total-bruto 22000))
)