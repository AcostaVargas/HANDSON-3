;; Archivo: templates.clp
;; ======================================================================
;; PLANTILLAS DE LA TIENDA (Generales)
;; ======================================================================
(deftemplate customer
  (slot customer-id)
  (multislot name)
  (multislot address)
  (slot phone)
)

(deftemplate order
  (slot order-number)
  (slot customer-id)
  (slot tipo-pago) ; Añadido para la regla de pago al contado
)

(deftemplate line-item
  (slot order-number)
  (slot product-sku) ; Referencia al SKU del producto específico
  (slot customer-id)
  (slot quantity (default 1)))

;; ----------------------------------------------------------------------
;; PLANTILLAS DE PRODUCTOS ESPECÍFICOS Y COMPLEMENTOS
;; ----------------------------------------------------------------------
(deftemplate smartphone
  (slot sku)
  (slot marca)
  (slot modelo)
  (slot color)
  (slot precio)
)

(deftemplate compu
  (slot sku)
  (slot marca)
  (slot modelo)
  (slot ram)
  (slot precio)
)

(deftemplate accesorio
  (slot sku)
  (slot nombre)
  (slot precio)
)

(deftemplate tarjetacred
  (slot grupo)      ; Visa, Mastercard, etc.
  (slot banco)      ; BBVA, Banamex, Liverpool
  (slot numero)     
  (slot exp-date)   
  (slot titular-id) 
)

(deftemplate vale
  (slot codigo)
  (slot tipo)        ; porcentaje o monto fijo
  (slot valor)       
  (slot expiracion)
)

(deftemplate total-orden ; Plantilla auxiliar para guardar totales (necesaria para P06)
    (slot order-number)
    (slot total-bruto)
)

(deftemplate vale-usado ; Plantilla auxiliar para saber si se aplicó un vale (necesaria para P09)
    (slot order-number)
    (slot codigo)
)