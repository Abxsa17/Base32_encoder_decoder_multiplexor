; Programa PicoBlaze para codificación/decodificación Base32
; Registros principales
NAMEREG s0, temp        ; Registro temporal para operaciones
NAMEREG s1, txreg       ; Buffer de transmisión
NAMEREG s2, rxreg       ; Buffer de recepción
NAMEREG s3, contbit     ; Contador de bits de datos
NAMEREG s4, cont1       ; Contador de retardo 1
NAMEREG s5, cont2       ; Contador de retardo 2
NAMEREG s6, opcion      ; Guarda la opción seleccionada
NAMEREG s7, address     ; Dirección para puntero de mensajes

; Constantes de periféricos
CONSTANT perif_upper, 81        ; Puerto para Upper
CONSTANT perif_coder_out1, 82   ; Primer puerto de salida del codificador
CONSTANT perif_coder_out2, 83   ; Segundo puerto de salida del codificador
CONSTANT perif_decoder, 84      ; Puerto para función decoder
CONSTANT rs232, FF              ; Puerto RS232

; Direcciones de mensajes en RAM (según la nueva RAM proporcionada)
CONSTANT MSG_INPUT_TEXT, 00     ; "INTRODUCE UNA PALABRA :)"
CONSTANT MSG_OPTION_CODER, 19   ; "CODE:Y/N"
CONSTANT MSG_OPTION_DECODER, 22 ; "DECODE:Y/N"
CONSTANT MSG_OPTION_MAGIC, 2D   ; "MAGIC:Y/N"
CONSTANT MSG_CODER_HEADER, 37   ; "CODIFICADOB32: "
CONSTANT MSG_DECODER_HEADER, 47 ; "DCODIFICADOB32: "
CONSTANT MSG_COMP9, 58          ; "COMP9:"
CONSTANT MSG_START, 5F	;DIRECCION INICIAL PARA ALMACENAR LA CONSTRASEÑA
CONSTANT MSG_PASSWORD_READY, 70 ; "PASSWORD:"

; Caracteres especiales
CONSTANT ENTER, 0D              ; Código ASCII para ENTER
CONSTANT CHAR_Y, 59             ; Código ASCII para 'Y'
CONSTANT CHAR_N, 4E             ; Código ASCII para 'N'

CONSTANT MAX_CHARS, 07 
CONSTANT MAX_PASS_CHAR, 10 ;16 caracteres en la memoria oara enseñar


; Inicio del programa
ADDRESS 00
start:

    ; Preguntar si desea codificar
    LOAD address, MSG_OPTION_CODER
    CALL print_message
    CALL recibe               ; Recibir respuesta (Y/N)
    LOAD opcion, rxreg
    
    ; Salto de línea
    CALL SALTO_LINEA
    
    ; Hacer eco de la opción recibida
    LOAD txreg, rxreg
    CALL transmite
    
    ; Comprobar si la respuesta fue Y
    LOAD temp, opcion
    SUB temp, CHAR_Y          ; Si es 'Y', entonces temp = 0
    JUMP Z, coder_selected
    
    ; Salto de línea
    CALL SALTO_LINEA

    ; Preguntar si desea decodificar
    LOAD address, MSG_OPTION_DECODER
    CALL print_message
    CALL recibe               ; Recibir respuesta (Y/N)
    LOAD opcion, rxreg
    
    ; Salto de línea
    CALL SALTO_LINEA
    
    ; Hacer eco de la opción recibida
    LOAD txreg, rxreg
    CALL transmite
    
    ; Comprobar si la respuesta fue Y
    LOAD temp, opcion
    SUB temp, CHAR_Y          ; Si es 'Y', entonces temp = 0
    JUMP Z, decoder_selected
    
    ; Salto de línea
    CALL SALTO_LINEA

    ; Si llegamos aquí, ofrecemos la opción magic
    LOAD address, MSG_OPTION_MAGIC
    CALL print_message
    CALL recibe               ; Recibir respuesta (Y/N)
    
    ; Salto de línea
    CALL SALTO_LINEA
    
    ; Hacer eco de la opción recibida
    LOAD txreg, rxreg
    CALL transmite
    
    ; En este caso, vamos a magic sin importar la respuesta
    JUMP magic_function
    
coder_selected:
    LOAD opcion 00
    LOAD address, MSG_START

    LOAD temp, 10 ; 16 posiciones a dejar en blanco
    ;limpio lo que esta en memoria
clear_memory:
    LOAD  rxreg, 00
    OUTPUT rxreg, address; escribo 0 en la memoria en la que apunto
    ADD    address, 01
    SUB   temp,01
    JUMP  NZ,clear_memory; mientras que no haya terminado, sigue limpiando

    ;recibimos caracteres

    ; Mostrar mensaje de codificación
    ; Salto de línea después de eco
    CALL SALTO_LINEA
    
    LOAD address, MSG_INPUT_TEXT
    CALL print_message
    
    ; Salto de línea
    CALL SALTO_LINEA
    LOAD address, MSG_START ;vuelvo a cargar la posicion de la memoria
coder_loop:
    CALL recibe               ; Recibir un carácter
    LOAD txreg, rxreg         ; Hacer eco del carácter recibido
    CALL transmite
    
    ; Salto de línea después de eco
   ; CALL SALTO_LINEA

    ; Comprobar si es ENTER para terminar
    LOAD temp, rxreg
    SUB temp, ENTER           ; Si es ENTER, entonces temp = 0
    JUMP Z, process_code             ; Si es ENTER, volver al menú principal
encode:
	;procesar con el periferico conversor
	OUTPUT rxreg, perif_upper
	INPUT  txreg, perif_upper
	LOAD   rxreg, txreg
    ; Procesar con el periférico codificador
    OUTPUT rxreg, perif_coder_out1  ; Enviar carácter al codificador
   ;ahora ests estan en la salida del periferico
    CALL store_password_char; meto en la memoria
	ADD		opcion, 01 ;un bucle ya hecho
	 ;verificamos que tengamos los 8 caracteres
    LOAD temp, opcion ;opcion vale cero aqui
    SUB  temp, 08; 
    JUMP z, process_code
    ;en caso de que no sea ninguno
    JUMP   coder_loop ;continuamos asi hasta que sean 8 caracteres o el usuario quiera terminar
process_code:
	CALL  SALTO_LINEA
	CALL  SALTO_LINEA
    ; Primero mostrar mensaje de encabezado antes de los resultados
    LOAD address, MSG_CODER_HEADER
    CALL print_message

    CALL SALTO_LINEA
    ;AHORA ENSEÑO LOS resultados
    LOAD   address, MSG_START ;RECARGO LA POSICION INICIAL DEL MENSAJE
    LOAD   opcion,10 ;como aqui ya termine con opcion ya lo puedo usar, LO CARGO CON 16
    JUMP   show_psw ;este termina en main una vez se acaba

decoder_selected:
    ;limpio la memoria
    LOAD opcion 00
    LOAD address, MSG_START

    LOAD temp, 10 ; 16 posiciones a dejar en blanco
    ;limpio lo que esta en memoria
clear_memory_two:
    LOAD   rxreg, 00
    OUTPUT rxreg, address; escribo 0 en la memoria en la que apunto
    ADD    address, 01
    SUB   temp,01
    JUMP  NZ,clear_memory_two; mientras que no haya terminado, sigue limpiando

    ;recibimos caracteres

    ; Salto de línea
    CALL SALTO_LINEA

    ; Solicitar texto a decodificar
    LOAD address, MSG_INPUT_TEXT
    CALL print_message

    ; Salto de línea
    CALL SALTO_LINEA
    LOAD address, MSG_START
decoder_loop:
    CALL recibe               ; Recibir un carácter
    LOAD txreg, rxreg         ; Hacer eco del carácter recibido
    CALL transmite

    ; Salto de línea después de eco
    ;CALL SALTO_LINEA
    
    ; Comprobar si es ENTER para terminar
    LOAD temp, rxreg
    SUB temp, ENTER           ; Si es ENTER, entonces temp = 0
    JUMP Z, process_decode             ; Si es ENTER, devuelve lo decodificado

	;convierte a MAYUSCULA para evitar fallos
	;procesar con el periferico conversor
	OUTPUT rxreg, perif_upper
	INPUT  txreg, perif_upper
	LOAD   rxreg, txreg
    ; Procesar con el periférico decodificador
    OUTPUT rxreg, perif_decoder     ; Enviar carácter al decodificador
  ;  ADD     opcion, 01
    CALL recibe               ; Recibir un segundo carácter
    LOAD txreg, rxreg         ; Hacer eco del carácter recibido
    CALL transmite

	;procesar con el periferico conversor
	OUTPUT rxreg, perif_upper
	INPUT  txreg, perif_upper
	LOAD   rxreg, txreg
	OUTPUT rxreg, perif_decoder     ; Enviar segundo carácter al decodificador
    ; Salto de línea después de eco
  ;  CALL SALTO_LINEA
	ADD     opcion,01
    ;ahora esta en la salida del perif
    CALL    store_solved_char
	;verificamos que tengamos los 16 caracteres segundo caso
    LOAD temp, opcion ;opcion vale cero aqui
    SUB  temp, 08; le quito 8 pares
    JUMP z, process_decode
    ;en caso de que no sea ninguno

    JUMP    decoder_loop ;continuamos hasta tener los 16 caracteres
process_decode:
	CALL SALTO_LINEA
	CALL SALTO_LINEA
    ; Mostrar mensaje de decodificación
    LOAD address, MSG_DECODER_HEADER
    CALL print_message
    
    LOAD address, MSG_START
    LOAD opcion, 08
    CALL show_decoded_text

store_solved_char: 
    INPUT   temp, perif_decoder ;leer resultado decodificador
    OUTPUT  temp, address
    add     address,01 ;siguiente posicion
RETURN
show_decoded_text:
	ADD  opcion, 00
	JUMP Z, decode_complete ; salta si opcion es cero
	INPUT txreg, address
	CALL  transmite
	ADD	  address, 01
	SUB   opcion, 01
	JUMP  show_decoded_text
decode_complete:
CALL SALTO_LINEA
JUMP start
;RETURN
;;;;;;;
magic_function:
   LOAD	opcion,00 	     ;lo cargo para empezar a contar hasta 8
   LOAD address, MSG_START ; puntero de donde empezamos a escribir la contraseña
	;aantes de continuar tenemos que limpiar si hay algo ya alli
   LOAD temp, 10	;16 posiciones a dejar en blaco
   LOAD cont1,MSG_START ;no uso address porque perderia el puntero
clear_password_memory:
   LOAD,rxreg,00	;uso rxreg como temporal
   OUTPUT rxreg, address  ;escribo 0 en la memoria a la que apunto
   ADD	address,01
   SUB  temp,01
   JUMP NZ, clear_password_memory ;mientras que no hayamos terminado temp=0 seguimos

   CALL SALTO_LINEA

   ;ahora el usuario escribe, 8 caractere
    
    LOAD address, MSG_INPUT_TEXT
    CALL print_message
    CALL  SALTO_LINEA
    LOAD address, MSG_START ; puntero de donde empezamos a escribir la contraseña, fuera de magic loop
magic_loop:
CALL    recibe
LOAD 	txreg,rxreg
CALL    transmite

;CALL  SALTO_LINEA
;comprobamos que no sea enter
   LOAD temp, rxreg
   SUB  temp, ENTER
   JUMP Z, process_password ; si es enter procesar la contraseña

;verificamos que tengamos los 8 caracteres 
   LOAD temp, opcion ;aqui opcion no lo habiamos tocado asi q es 0
   SUB  temp, 07;MAX_CHARS contamos desde el 0
   JUMP z, process_password; si ya hay 8 enseñamos

  ;si no es ninguno, conseguimos el caracter cifrado en cascada
  CALL	cipher_cascade
	
  ;almacenar en memoria
  CALL  store_password_char

 ADD opcion, 01
 JUMP	magic_loop
;todo proceso de lectura/escriura de memoria tiene que ser con address
process_password: 
;rutina auxiliar para enseñar la contraseña generadaa
 CALL   SALTO_LINEA
 LOAD address, MSG_PASSWORD_READY
 CALL print_message
 CALL  SALTO_LINEA

 LOAD   address, MSG_START 
 LOAD  	opcion,MAX_PASS_CHAR ;como aqui ya termine con opcion ya lo puedo usar, LO CARGO CON 16

show_psw:
 ADD 	opcion, 00
 JUMP Z, password_completa
 
 INPUT txreg, address	;leo caracter de mem
 CALL  transmite
 ADD   address,01 ;siguiente pos
 SUB   opcion, 01 ;enseño el caracter en esa pos
 JUMP  show_psw

password_completa:
 CALL  SALTO_LINEA
 JUMP  start
	

cipher_cascade:
    ;PRIMERO RESPONDER (INSTRUCCION)
    RESPONDER rxreg ;a lo que introdujo el usuario
    LOAD  temp, rxreg ;cargo en temp

   ;a eso le aplico B32
   ;procesar con el periferico conversor
	OUTPUT temp, perif_upper
	INPUT  temp, perif_upper
	;LOAD   temp, txreg
   OUTPUT temp, perif_coder_out1

   ;los resultados estan en el puerto de salida del perif
   RETURN
;mirar si realmente puedo sacar del periferico con temp
store_password_char:
  INPUT temp, perif_coder_out1  ;saco el primer valor codificado
  OUTPUT temp, address		;aqui tengo el puntero
  ADD    address,01  ;siguiente posicion
	
;leo segundo caracter
 INPUT temp, perif_coder_out2
 OUTPUT temp, address
 ADD   address,01

RETURN


;tiene que ser con address si no se vuelve loco


; Subrutina para imprimir mensajes
print_message:
print_loop:
    INPUT txreg, address      ; Cargar caracter desde la memoria
    ADD txreg, 00             ; Setear flags (Z=1 si txreg=0)
    JUMP Z, print_end         ; Si es 0, terminar
    CALL transmite            ; Transmitir caracter
    ADD address, 01           ; Incrementar dirección
    JUMP print_loop           ; Siguiente carácter
print_end:
    RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina de recepción de caracteres
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
recibe:     
    INPUT     rxreg, rs232
    AND       rxreg, 80
    JUMP      NZ, recibe
    CALL      wait_05bit
    LOAD      contbit, 09
next_rx_bit:
    CALL      wait_1bit
    SR0       rxreg
    INPUT     s0, rs232
    AND       s0, 80
    OR        rxreg, s0
    SUB       contbit, 01
    JUMP      NZ, next_rx_bit
    RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutina de transmisión de caracteres
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
transmite:  
    LOAD      s0, 00
    OUTPUT    s0, rs232
    CALL      wait_1bit
    LOAD      contbit, 08
next_tx_bit:
    OUTPUT    txreg, rs232
    CALL      wait_1bit
    SR0       txreg
    SUB       contbit, 01
    JUMP      NZ, next_tx_bit
    LOAD      s0, FF
    OUTPUT    s0, rs232
    CALL      wait_1bit
    RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;            SALTO DE LINEA                ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SALTO_LINEA:
    LOAD      txreg, 0A
    CALL      transmite
    LOAD      txreg, 0D
    CALL      transmite
    RETURN

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Rutinas de espera
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
wait_1bit:  
    LOAD      cont1, 03  
espera2:    
    LOAD      cont2, 22
espera1:    
    SUB       cont2, 01
    JUMP      NZ, espera1
    SUB       cont1, 01
    JUMP      NZ, espera2
    RETURN

wait_05bit: 
    LOAD      cont1, 03 
espera4:    
    LOAD      cont2, 10
espera3:    
    SUB       cont2, 01
    JUMP      NZ, espera3
    SUB       cont1, 01
    JUMP      NZ, espera4
    RETURN
; Fin del programa