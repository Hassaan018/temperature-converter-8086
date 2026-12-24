.MODEL SMALL
.STACK 100H

.DATA
    MENU DB 0DH,0AH,0DH,0AH,'=== TEMPERATURE CONVERTER ==='
         DB 0DH,0AH,'1) Celsius to Fahrenheit'
         DB 0DH,0AH,'2) Fahrenheit to Celsius'
         DB 0DH,0AH,'3) Celsius to Kelvin'
         DB 0DH,0AH,'4) Kelvin to Celsius'
         DB 0DH,0AH,'5) Exit'
         DB 0DH,0AH,'Enter choice: $'
    ASK  DB 0DH,0AH,'Enter temperature: $'
    RES  DB 0DH,0AH,'Result = $'
    BAD  DB 0DH,0AH,'Invalid choice!$'
    TEMP DW 0                    ; stores the answer
    NEG_FLAG DB 0                ; 1 = user typed '-'

.CODE
MAIN PROC
    MOV AX, @DATA                ; load data segment address
    MOV DS, AX                   ; DS points to our variables
    CALL CLEAR_SCREEN            ; clear screen (INT 10h)

MENU_LOOP:
    LEA DX, MENU                 ; address of menu text
    CALL PRINT_STR               ; show the menu
    MOV AH, 01H                  ; DOS: read one key
    INT 21H                      ; AL = key pressed

    CMP AL, '1'                  ; pressed 1?
    JE  OPTION1                  ; Celsius -> Fahrenheit
    CMP AL, '2'                  ; pressed 2?
    JE  OPTION2                  ; Fahrenheit -> Celsius
    CMP AL, '3'                  ; pressed 3?
    JE  OPTION3                  ; Celsius -> Kelvin
    CMP AL, '4'                  ; pressed 4?
    JE  OPTION4                  ; Kelvin -> Celsius
    CMP AL, '5'                  ; pressed 5?
    JE  EXIT_PROG                ; exit

    LEA DX, BAD                  ; any other key
    CALL PRINT_STR               ; "Invalid choice!"
    JMP MENU_LOOP                ; show menu again

OPTION1:                         ; F = C * 9 / 5 + 32
    CALL READ_NUM                ; AX = Celsius
    MOV BX, 9                    ; multiply by 9
    IMUL BX                      ; AX = C * 9
    MOV BX, 5                    ; divide by 5
    IDIV BX                      ; AX = C * 9 / 5
    ADD AX, 32                   ; AX = Fahrenheit
    JMP SHOW                     ; print it

OPTION2:                         ; C = (F - 32) * 5 / 9
    CALL READ_NUM                ; AX = Fahrenheit
    SUB AX, 32                   ; AX = F - 32
    MOV BX, 5                    ; multiply by 5
    IMUL BX                      ; AX = (F - 32) * 5
    MOV BX, 9                    ; divide by 9
    IDIV BX                      ; AX = Celsius
    JMP SHOW                     ; print it

OPTION3:                         ; K = C + 273
    CALL READ_NUM                ; AX = Celsius
    ADD AX, 273                  ; AX = Kelvin
    JMP SHOW                     ; print it

OPTION4:                         ; C = K - 273
    CALL READ_NUM                ; AX = Kelvin
    SUB AX, 273                  ; AX = Celsius

SHOW:
    MOV TEMP, AX                 ; save answer in memory
    LEA DX, RES                  ; "Result = "
    CALL PRINT_STR               ; (this changes AX)
    MOV AX, TEMP                 ; get answer back
    CALL PRINT_NUM               ; print the answer
    JMP MENU_LOOP                ; show menu again

EXIT_PROG:
    MOV AH, 4CH                  ; DOS: end program
    INT 21H                      ; back to DOS
MAIN ENDP

; ----------------------------------------------------------
; READ_NUM: asks for a temperature, reads digits until
;           Enter is pressed. A '-' makes it negative.
;           Answer comes back in AX.
; ----------------------------------------------------------
READ_NUM PROC
    LEA DX, ASK                  ; "Enter temperature: "
    CALL PRINT_STR               ; show prompt
    MOV BX, 0                    ; BX = number so far
    MOV NEG_FLAG, 0              ; assume positive
NEXT_KEY:
    MOV AH, 01H                  ; DOS: read one key
    INT 21H                      ; AL = key pressed
    CMP AL, 0DH                  ; Enter key?
    JE  READ_DONE                ; yes -> finished
    CMP AL, '-'                  ; minus sign?
    JNE DIGIT                    ; no -> it is a digit
    MOV NEG_FLAG, 1              ; remember: negative
    JMP NEXT_KEY                 ; read next key
DIGIT:
    SUB AL, '0'                  ; '7' -> 7
    MOV AH, 0                    ; AX = digit
    MOV CX, AX                   ; CX = digit
    MOV AX, BX                   ; AX = number so far
    MOV DX, 10                   ; multiply by 10
    MUL DX                       ; AX = number * 10
    ADD AX, CX                   ; add the new digit
    MOV BX, AX                   ; save number
    JMP NEXT_KEY                 ; read next key
READ_DONE:
    MOV AX, BX                   ; answer in AX
    CMP NEG_FLAG, 1              ; was '-' typed?
    JNE READ_EXIT                ; no -> keep positive
    NEG AX                       ; yes -> make negative
READ_EXIT:
    RET                          ; back to caller
READ_NUM ENDP

; ----------------------------------------------------------
; PRINT_NUM: prints the number in AX (can be negative).
;   Digits come out last-first when we divide by 10,
;   so we PUSH them and POP them to print in order.
; ----------------------------------------------------------
PRINT_NUM PROC
    CMP AX, 0                    ; is it negative?
    JGE POSITIVE                 ; no -> go print digits
    PUSH AX                      ; keep number (AH changes below)
    MOV DL, '-'                  ; minus sign
    MOV AH, 02H                  ; DOS: print character
    INT 21H                      ; print '-'
    POP AX                       ; number back
    NEG AX                       ; make it positive
POSITIVE:
    MOV BX, 10                   ; divide by 10
    MOV CX, 0                    ; CX = digit count
SPLIT:
    MOV DX, 0                    ; clear DX before DIV
    DIV BX                       ; AX = AX / 10, DX = last digit
    PUSH DX                      ; put digit on stack
    INC CX                       ; count it
    CMP AX, 0                    ; any digits left?
    JNE SPLIT                    ; yes -> repeat
PRINT_DIGIT:
    POP DX                       ; take digit off stack
    ADD DL, '0'                  ; 7 -> '7'
    MOV AH, 02H                  ; DOS: print character
    INT 21H                      ; print digit
    LOOP PRINT_DIGIT             ; repeat for all digits
    RET                          ; back to caller
PRINT_NUM ENDP

; ----------------------------------------------------------
; PRINT_STR: prints the '$' ended text at DX
; ----------------------------------------------------------
PRINT_STR PROC
    MOV AH, 09H                  ; DOS: print string
    INT 21H                      ; print it
    RET                          ; back to caller
PRINT_STR ENDP

; ----------------------------------------------------------
; CLEAR_SCREEN: text mode 80x25 (this clears the screen)
; ----------------------------------------------------------
CLEAR_SCREEN PROC
    MOV AH, 00H                  ; BIOS: set video mode
    MOV AL, 03H                  ; mode 3 = 80x25 text
    INT 10H                      ; screen is cleared
    RET                          ; back to caller
CLEAR_SCREEN ENDP

END MAIN