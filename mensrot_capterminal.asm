

** Al ejecutarse este programa se debe abrir la terminal,
** después se debe oprimir cualquier tecla,
** una vez heho esto,se le pedirá al usuario que introduzca
** el texto a desplegar en forma rotatoria,
** finalizando oprimiendo la tecla <enter>.

** Después de esto se presentará en el LCD el texto en forma rotatoria
** e indefinidamente.

** Por: Antonio Salvá Calleja
** Octubre 5 de 2023.

inimens equ $00a8
fin16esp1 equ $00b8
finmens equ $a6
contespfi equ $a5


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
 
** Envía mensaje al usuario donde se le pide que introduzca el texto a colocar en el LCD

            jsr rxsci
            ldhx #menscaptex
            jsr rutenvmen

** Coloca texto en RAM con abanderamiento de 16 espacios al inicio y al final

Capttext:   ldhx #inimens
            lda #$20 ;a <-- ascii del espacio
otroesp:    sta ,x
            aix #$01 
            cphx #fin16esp1
            bne otroesp

capcar:    jsr rxsci
           jsr txsci
           cmp #$0d
           beq fintexto 
           
    
           cmp #$08 ;Checa si el usuario tecleó 'BACK SPACE' para corregir
           bne sigcar ;Si no es el caso prosigue,
           aix #$ff   ;si no,decrementa el apuntador de colocación de caracteres en RAM
           bra capcar 

sigcar:    sta ,x
           aix #$01
           bra capcar

fintexto:  sthx finmens
            mov #$10,contespfi
            lda #$20
otroesp2    sta ,x
            aix #$01
            dec contespfi
            bne otroesp2

		
** Despliega texto en el LCD en forma rotatoria e indefinidamente hasta que se de RESET al MCU.

inicio:      ldhx #inimens 
otraven:     lda #$80
             jsr copiadis

             pshh
             pshx
             ldhx #$0200
             jsr retnms  ;Espera 512 mS
             pulx
             pulh

             aix #$01  ;h:x <-- h:x +1
             cphx finmens
             bne otraven
             bra inicio

$include "c:\Libs_aux_chipbas8\conop_iics08sh.asm" ;Ojo,aquí hay que poner la ruta donde esté el archivo
;                                                      en la computadora donde se trabaje

$include "c:\Libs_aux_chipbas8\iic-lcd_pcf8574.asm" ;Ojo,aquí hay que poner la ruta donde esté el archivo
;                                                      en la computadora donde se trabaje


$include "c:\Libs_aux_chipbas8\sub_retnms.asm" ;Ojo,aquí hay que poner la ruta donde esté el archivo
;                                                      en la computadora donde se trabaje

$include "c:\Libs_aux_chipbas8\txsci_rxsci.asm" ;Ojo,aquí hay que poner la ruta donde esté el archivo
;                                                      en la computadora donde se trabaje


$include "c:\Libs_aux_chipbas8\rutenvmen.asm" ;Ojo,aquí hay que poner la ruta donde esté el archivo
;                                                      en la computadora donde se trabaje


menscaptex:     fcc "Introduzca texto a desplegar en el LCD,finalícelo con <enter> "
                db $0d,$0d,$3e,$04
