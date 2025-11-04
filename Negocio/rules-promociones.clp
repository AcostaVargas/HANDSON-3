;; REGLAS DE NEGOCIO Y LÓGICA DE VOLUMEN (R11-R17)

;; CLASIFICACIÓN DE CLIENTES (Mayorista/Menudista)


(defrule R11-Clasificar-Mayorista
   "Clasifica la orden como mayorista (qty >= 10) usando la sintaxis de patrón explícito."
   ?p <- (pedido-rapido (marca ?m) (modelo ?mod) (qty ?q)) ;
   (test (>= ?q 10))
   =>
   (printout t "===================================================" crlf)
   (printout t "RAZONAMIENTO DE VOLUMEN: Cliente Clasificado como MAYORISTA." crlf)
   (assert (tipo-cliente mayorista))
   (assert (oferta-especial-pendiente ?mod mayorista))
   (retract ?p)
)

(defrule R12-Clasificar-Menudista
   "Clasifica la orden como menudista (qty < 10) usando la sintaxis de patrón explícito."
   ?p <- (pedido-rapido (marca ?m) (modelo ?mod) (qty ?q)) ; <<-- CORRECCIÓN (Sintaxis robusta)
   (test (and (> ?q 0) (< ?q 10)))
   =>
   (printout t "===================================================" crlf)
   (printout t "RAZONAMIENTO DE VOLUMEN: Cliente Clasificado como MENUDISTA." crlf)
   (assert (tipo-cliente menudista))
   (assert (oferta-especial-pendiente ?mod menudista))
   (retract ?p)
)

;; ----------------------------------------------------------------------
;; OFERTAS Y DESCUENTOS POR VOLUMEN
;; ----------------------------------------------------------------------

(defrule R13-Oferta-Mayorista-Descuento-Alto
    "IMPRIME: Oferta de 20% de Descuento por Volumen (Mayorista)."
    (oferta-especial-pendiente ?mod mayorista)
    =>
    (printout t "APLICAN OFERTAS: 20% de Descuento por Volumen Mayorista." crlf)
    (assert (descuento-aplicado bulk 0.20))
)

(defrule R14-Oferta-Menudista-Regalo
    "IMPRIME: Oferta de accesorio gratis para menudistas."
    (oferta-especial-pendiente ?mod menudista)
    =>
    (printout t "APLICAN OFERTAS: Regalo de Accesorio (Funda/Mica) gratis." crlf)
    (assert (regalo-aplicado funda-mica))
)

;; ----------------------------------------------------------------------
;; RECOMENDACIONES
;; ----------------------------------------------------------------------

(defrule R16-Recomendacion-Mayorista-Financiamiento
   "IMPRIME: Recomendación especial para clientes mayoristas."
   (tipo-cliente mayorista)
   =>
   (printout t "RECOMENDACIONES: Considere nuestro plan de FINANCIAMIENTO para grandes volúmenes." crlf)
)

(defrule R17-Recomendacion-Menudista-Seguro
   "IMPRIME: Recomendación para clientes menudistas."
   (tipo-cliente menudista)
   =>
   (printout t "RECOMENDACIONES: Ofrecer SEGURO contra daños y robo por unidad." crlf)
)


;; ----------------------------------------------------------------------
;; ACTUALIZACIÓN DE STOCK
;; ----------------------------------------------------------------------

(defrule R15-Actualizar-Stock
   "Actualiza y imprime el stock después de la orden (Asume iPhone16 = S-100)."
   ?old_stock <- (stock (sku S-100) (cantidad ?old_qty))
   (tipo-cliente ?clase)
   (oferta-especial-pendiente iphone16 (tipo ?t))
   (pedido-rapido (marca ?m) (modelo iphone16) (qty ?q)) ; <<-- CORRECCIÓN (Sintaxis robusta)
   =>
   (bind ?new_qty (- ?old_qty ?q))
   (retract ?old_stock)
   (assert (stock (sku S-100) (cantidad ?new_qty)))
   (printout t "STOCK ACTUALIZADO: iPhone16 (S-100) tiene " ?new_qty " unidades restantes." crlf)
)

;; ======================================================================
;; REGLAS PROMOCIONALES P01-P10
;; ======================================================================

(defrule P01-Meses-Sin-Intereses-iPhone16-Banamex
   "Ofrece 24 MSI al comprar iPhone16 con Tarjeta Banamex"
   ?o <- (order (order-number ?num) (customer-id ?id))
   (line-item (order-number ?num) (product-sku ?sku))
   (smartphone (sku ?sku) (marca apple) (modelo iPhone16))
   (tarjetacred (titular-id ?id) (banco banamex))
   =>
   (printout t "PROMOCION P01: Orden " ?num " califica para 24 MSI con Banamex." crlf)
   (assert (promo-aplicada ?num "24MSI_Banamex_iPhone16"))
)

(defrule P02-Meses-Sin-Intereses-SamsungNote21-Liverpool
   "Ofrece 12 MSI al comprar Samsung Note 21 con tarjeta Liverpool VISA"
   ?o <- (order (order-number ?num) (customer-id ?id))
   (line-item (order-number ?num) (product-sku ?sku))
   (smartphone (sku ?sku) (marca samsung) (modelo Note21))
   (tarjetacred (titular-id ?id) (banco liverpool) (grupo visa))
   =>
   (printout t "PROMOCION P02: Orden " ?num " califica para 12 MSI con Liverpool VISA." crlf)
   (assert (promo-aplicada ?num "12MSI_Liverpool_Note21"))
)

(defrule P03-Vales-por-Compra-Combo-Contado
   "Ofrece $100 en vales por cada $1000 de compra (MacBook Air + iPhone16, Contado)"
   ?o <- (order (order-number ?num) (customer-id ?id) (tipo-pago contado))
   (line-item (order-number ?num) (product-sku ?s_sku))
   (line-item (order-number ?num) (product-sku ?c_sku))
   (smartphone (sku ?s_sku) (modelo iPhone16) (precio ?s_precio))
   (compu (sku ?c_sku) (modelo macbookair) (precio ?c_precio))
   =>
   (bind ?total (+ ?s_precio ?c_precio))
   (bind ?vales (* 100 (div ?total 1000)))
   (printout t "PROMOCION P03: Combo Contado! Orden " ?num " recibe $" ?vales " en vales." crlf)
   (assert (vale-generado ?num ?vales))
)

(defrule P04-Descuento-Accesorios-por-Smartphone
   "Si compra un Smartphone, ofrece funda y mica con 15% de descuento sobre accesorios."
   ?o <- (order (order-number ?num) (customer-id ?id))
   (line-item (order-number ?num) (product-sku ?s_sku))
   (smartphone (sku ?s_sku))
   ?li_acc <- (line-item (order-number ?num) (product-sku A-302))
   (accesorio (sku A-302) (precio ?acc_precio))
   =>
   (bind ?descuento (* ?acc_precio 0.15))
   (printout t "PROMOCION P04: Orden " ?num " aplica 15% de descuento ($" ?descuento ") en Funda y Mica." crlf)
   (assert (descuento-aplicado ?num A-302 0.15))
)

(defrule P05-Descuento-Clientes-VIP
   "Clientes con ID 101 obtienen 5% de descuento adicional en toda la orden."
   ?c <- (customer (customer-id 101) (name ?cn))
   ?o <- (order (order-number ?num) (customer-id 101))
   =>
   (printout t "PROMOCION P05: Cliente VIP " ?cn " recibe 5% de descuento adicional en orden " ?num "." crlf)
   (assert (descuento-aplicado ?num "Toda-Orden" 0.05))
)

(defrule P06-Envio-Gratis-Compra-Mayor-a-50000
   "Si el total de la orden supera los 50,000, el envío es gratis."
   ?o <- (order (order-number ?num))
   (total-orden (order-number ?num) (total-bruto ?total&>50000))
   =>
   (printout t "PROMOCION P06: ¡Envío Gratis! Orden " ?num " supera los $50,000." crlf)
   (assert (envio-gratis ?num))
)

(defrule P07-Alerta-Stock-Bajo-Smartphone
   "Genera alerta si se compra un smartphone con precio superior a $25,000."
   (line-item (product-sku ?sku) (quantity ?q&>0))
   (smartphone (sku ?sku) (precio ?p&>25000))
   =>
   (printout t "ALERTA P07: Smartphone de alto valor (" ?sku ") vendido. Revisar stock." crlf)
   (assert (alerta-stock ?sku "Alto-Valor"))
)

(defrule P08-Venta-Cruzada-Cargador-Adicional
   "Si se compra una Compu Apple, ofrece un cargador adicional con 10% de descuento."
   ?o <- (order (order-number ?num) (customer-id ?id))
   (line-item (order-number ?num) (product-sku ?c_sku))
   (compu (sku ?c_sku) (marca apple))
   (not (line-item (order-number ?num) (product-sku A-303)))
   =>
   (printout t "PROMOCION P08: Sugerir Cargador Adicional A-303 (10% OFF) para orden " ?num "." crlf)
)

(defrule P09-Doble-Vale-Por-Vale-Porcentaje
   "Si un cliente usa un vale de 'porcentaje', se le genera un vale de 'monto' por lealtad."
   ?o <- (order (order-number ?num) (customer-id ?id))
   (vale-usado (order-number ?num) (codigo ?vale_codigo)) 
   (vale (codigo ?vale_codigo) (tipo porcentaje))
   (not (vale-generado ?num ?any_val))
   =>
   (printout t "PROMOCION P09: Se genera un vale de $200 por lealtad tras usar vale de porcentaje." crlf)
   (assert (vale-generado ?num 200 "Lealtad"))
)

(defrule P10-Alerta-Tarjeta-No-Bancaria
   "Alerta si se usa una tarjeta que no es de un banco principal (Banamex o BBVA)."
   ?t <- (tarjetacred (banco ?b) (titular-id ?id))
   (test (and (neq ?b banamex) (neq ?b bbva)))
   (customer (customer-id ?id) (name ?n))
   =>
   (printout t "ALERTA P10: Cliente " ?n " usará tarjeta " ?b ". Verificar límites." crlf)
   (assert (alerta-pago ?id ?b "Verificar-limite"))
)