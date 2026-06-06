** Proyecto 6 - LCD Rotatorio N veces

inimens     equ $00a8
fin16esp1   equ $00b8
finmens     equ $a6	
contespfi   equ $a5

**EQUs agregados para el proy
claveusr    equ $a0     ;tecla oprimida en el paso 2
contN       equ $a1     ;contador de rotaciones pendientes

**** Equ's del sci1 *******
scibdh equ $38
scibdl equ $39
scic2  equ $3b
scis1  equ $3c
scid   equ $3f

********************************

            org $8000

            jsr init_icc
            jsr inilcd

** PASO 2: espera cualquier tecla y la guarda para saber cuantas rotaciones hacer
** (en el original solo se descarta la primera tecla)

paso2:      ldhx #menspaso2
            jsr rutenvmen       ;pide al usuario que oprima tecla del 1 al 5

            jsr rxsci           ;espera la tecla del usuario
            sta claveusr        ;guarda la tecla para verificarla en el paso 4
            jsr txsci           ;hace eco en la terminal

** PASO 3: pide al usuario que introduzca el texto a desplegar en el LCD

            ldhx #menscaptex
            jsr rutenvmen

** Coloca texto en RAM con abanderamiento de 16 espacios al inicio y al final

Capttext:   ldhx #inimens
            lda #$20 ;a <-- ascii del espacio
otroesp:    sta ,x
            aix #$01
            cphx #fin16esp1
            bne otroesp

capcar:     jsr rxsci
            jsr txsci
            cmp #$0d
            beq fintexto

            cmp #$08 ;Checa si el usuario tecleo 'BACK SPACE' para corregir
            bne sigcar ;Si no es el caso prosigue,
            aix #$ff   ;si no,decrementa el apuntador de colocacion de caracteres en RAM
            bra capcar

sigcar:     sta ,x ;guarda el caracter capturado (en A) en la
            aix #$01 ;incrementa H:X en 1, apunta al siguiente
            bra capcar ;regresa a capturar el siguiente caracter

fintexto:   sthx finmens ;guarda H:X en finmens: H va a $a6 y X a $a7 y 
            mov #$10,contespfi ;carga 16 ($10) en contespfi ($a5) sera el contador regresivo para los
            lda #$20 ;carga en A el codigo ASCII del espacio (' ')

otroesp2:   sta ,x ;escribe un espacio en la posicion apuntada por H:X
            aix #$01     ;avanza H:X al siguiente byte del buffer
            dec contespfi ;decrementa el contador de espacios finales
            bne otroesp2 ;si contespfi != 0, repite (escribe otro espacio)

** PASO 4: verifica la tecla del paso 2
**  se despliega N veces en renglon 2 segun la tecla 1-5 oprimida

            lda claveusr
            cmp #$31 ;¿menor que ASCII de '1'?
            blo noesp ;tecla invalida: no despliega nada, regresa paso 2
            cmp #$35  ;¿mayor que ASCII de '5'?
            bhi noesp ;tecla invalida: no despliega nada, regresa paso 2

            sub #$30 ;convierte ASCII a numero: '1'->1 ... '5'->5
            sta contN ;guarda el numero de rotaciones a realizar

** Despliega texto en el LCD en forma rotatoria N veces en el renglon 2
** (renglon 2 con lda #$c0, N veces con rotloop/contN)

rotloop:    ldhx #inimens
otraven:    lda #$c0 ;renglon 2 del LCD (inspirador usa #$80 para renglon 1)
            jsr copiadis

            pshh
            pshx
            ldhx #$0200
            jsr retnms ;Espera 512 mS
            pulx
            pulh

            aix #$01 ;h:x <-- h:x +1
            cphx finmens
            bne otraven

            dec contN ;termino una rotacion, descuenta
            bne rotloop ;si quedan rotaciones, repite desde ldhx #inimens

** Limpia el LCD al terminar las N rotaciones antes de regresar al paso 2

            lda #$01 ;byte comando $01 = borrar LCD
            jsr escom4

noesp:      bra paso2 ;regresa al paso 2

$include "c:\Libs_aux_chipbas8\conop_iics08sh.asm" ;ruta donde este el archivo en esta PC
$include "c:\Libs_aux_chipbas8\iic-lcd_pcf8574.asm" ;ruta donde este el archivo en esta PC
$include "c:\Libs_aux_chipbas8\sub_retnms.asm" ;ruta donde este el archivo en esta PC
$include "c:\Libs_aux_chipbas8\txsci_rxsci.asm" ;ruta donde este el archivo en esta PC
$include "c:\Libs_aux_chipbas8\rutenvmen.asm" ;ruta donde este el archivo en esta PC

menspaso2:  fcc "Oprima una tecla del 1 al 5:"
            db $0d,$0d,$3e,$04

menscaptex: fcc "Introduzca texto a desplegar en el LCD, y presione <enter> "
            db $0d,$0d,$3e,$04