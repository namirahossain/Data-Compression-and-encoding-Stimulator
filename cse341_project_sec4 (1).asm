
; user input ta display kortese
PRINT MACRO msg

    LEA DX,msg
    MOV AH,09H
    INT 21H

    LEA DX,msg
    CALL WRITE_STRING_TO_FILE

ENDM


; character display kortese
PRINT_CHAR MACRO

    MOV log_char,DL

    MOV AH,02H
    INT 21H

    CALL WRITE_CHAR_TO_FILE

ENDM



.MODEL SMALL
 
.STACK 100H

.DATA

; declare variables here

    starting_msg DB 0DH,0AH, '===== DATA COMPRESSION AND ENCODING SIMULATOR ====='
                 DB 0DH,0AH, '1. Character Frequency Analysis'
                 DB 0DH,0AH, '2. Runtime Length Encoding'
                 DB 0DH,0AH, '3. Runtime Length Decoding'
                 DB 0DH,0AH, '4. Binary Encoding'
                 DB 0DH,0AH, '5. Binary Decoding'
                 DB 0DH,0AH, '6. Error Detection Using Parity Bits'
                 DB 0DH,0AH, '7. Exit'
                 DB 0DH,0AH, 'Enter Your Choice:$'
    
    
    input_msg  DB 0DH,0AH, 'Enter text: $'
    rle_msg    DB 0DH,0AH, 'Enter compressed data: $'
    binary_msg DB 0DH,0AH, 'Enter binary data: $'
    
    result        DB 0DH,0AH, 'Result: $'
    chr_frequency DB 0DH,0AH, 'Character Frequency : $' 
    
    ;ARRAY
    input_txt DB 80 DUP(?) ;EKHANE INPUT SAVE HOBE
    frequency DB 256 DUP(?) 
    
    ;VARIABLES
    choice DB ?  
    charValue DB ?
    
    
    ; Feature 5: Parity Bit Error Detection
    parity_msg DB 0DH,0AH,'--- Parity Bit Error Detection ---',0DH,0AH,'$'
    parity_input_msg DB 0DH,0AH,'Enter text (max 80 characters): $'
    position_msg DB 0DH,0AH,'Enter character position (1-9): $'
    bit_msg DB 0DH,0AH,'Enter bit position (0-7): $'
    original_msg DB 0DH,0AH,'Original parity bit: $'
    flip_msg DB 0DH,0AH,'Bit flipped successfully.',0DH,0AH,'$'
    error_msg DB 0DH,0AH,'ERROR DETECTED!',0DH,0AH,'$'
    no_error_msg DB 0DH,0AH,'No error detected.',0DH,0AH,'$'
    invalid_msg DB 0DH,0AH,'Invalid position!',0DH,0AH,'$'

    parity_txt DB 81 DUP(?)
    parity_len DB ?
    parity_bit DB ?
    char_pos DB ?
    bit_pos DB ?

    ; Feature 6: File-Based Input and Output
    
    ; Input file handling
    input_method_msg DB 0DH,0AH,'Choose Input Method:',0DH,0AH
                 DB '1. Manual Input',0DH,0AH
                 DB '2. File Input',0DH,0AH
                 DB 'Enter Your Choice: $'
    invalid_method_msg DB 0DH,0AH,'Invalid input method!',0DH,0AH,'$'
    input_filename_msg DB 0DH,0AH,'Enter input filename: $'
    input_filename DB 128 DUP(0)
    file_error_msg DB 0DH,0AH,'File operation failed!',0DH,0AH,'$'
    input_mode DB ?
    file_dest DW ?
    file_limit DW ?
    file_handle DW ?
    
    ; Output file handling
    output_file_msg DB 0DH,0AH,'Enter output filename: $'
    output_success_msg DB 0DH,0AH,'Output saved successfully!',0DH,0AH,'$'
    output_error_msg DB 0DH,0AH,'Could not create output file!',0DH,0AH,'$'
    output_filename DB 128 DUP(0)
    output_handle DW ?
    capture_flag DB 0
    log_char DB ?
    
    
        
.CODE
MAIN PROC
    
; initialize DS

MOV AX,@DATA
MOV DS,AX
 
; enter your code here

DISPLAY:

    PRINT starting_msg
    
    ;read user choice
    MOV AH,1
    INT 21H
    
    MOV choice, AL ;INPUT TA CHOICE E NILAM
    
    CMP choice,'1'
    JE FEATURE1

    CMP choice,'2'
    JE FEATURE2

    CMP choice,'3'
    JE FEATURE3

    CMP choice,'4'
    JE FEATURE4

    CMP choice,'5'
    JE FEATURE5 
    
    CMP choice,'6'
    JE FEATURE6

    CMP choice,'7'
    JE EXIT_PROGRAM



    JMP DISPLAY ;notun kore choose korar option dicche

FEATURE1:
    CALL START_OUTPUT_CAPTURE
    CALL FREQUENCY_ANALYSIS
    CALL STOP_OUTPUT_CAPTURE
    JMP DISPLAY


FEATURE2:
    CALL START_OUTPUT_CAPTURE
    CALL RLE_ENCODING
    CALL STOP_OUTPUT_CAPTURE
    JMP DISPLAY
    
    
FEATURE3:
   CALL START_OUTPUT_CAPTURE
   CALL RLE_DECODING
   CALL STOP_OUTPUT_CAPTURE
   JMP DISPLAY 
               
               
FEATURE4:
   CALL START_OUTPUT_CAPTURE
   CALL BINARY_ENCODING
   CALL STOP_OUTPUT_CAPTURE
   JMP DISPLAY
   
   
FEATURE5:
   CALL START_OUTPUT_CAPTURE
   CALL BINARY_DECODING
   CALL STOP_OUTPUT_CAPTURE
   JMP DISPLAY  
   

FEATURE6:
    CALL START_OUTPUT_CAPTURE
    CALL PARITY_ERROR_DETECTION
    CALL STOP_OUTPUT_CAPTURE
    JMP DISPLAY
    

EXIT_PROGRAM:
    MOV AX,4C00H
    INT 21H                
               
;exit to DOS
               
MOV AX,4C00H
INT 21H

MAIN ENDP 

;========================================
; WRITE A STRING INTO OUTPUT FILE
;========================================

WRITE_STRING_TO_FILE PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    CMP capture_flag,1
    JNE WRITE_STRING_DONE

    MOV SI,DX

WRITE_STRING_LOOP:

    MOV AL,[SI]

    CMP AL,'$'
    JE WRITE_STRING_DONE

    MOV log_char,AL

    MOV BX,output_handle
    MOV CX,1
    LEA DX,log_char
    MOV AH,40H
    INT 21H

    JC WRITE_STRING_DONE

    INC SI
    JMP WRITE_STRING_LOOP

WRITE_STRING_DONE:

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    RET

WRITE_STRING_TO_FILE ENDP


;========================================
; WRITE A SINGLE CHARACTER INTO FILE
;========================================

WRITE_CHAR_TO_FILE PROC

    CMP capture_flag,1
    JNE WRITE_CHAR_DONE

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX,output_handle
    MOV CX,1
    LEA DX,log_char
    MOV AH,40H
    INT 21H

    POP DX
    POP CX
    POP BX
    POP AX

WRITE_CHAR_DONE:

    RET

WRITE_CHAR_TO_FILE ENDP

;========================================
; CREATE OUTPUT FILE
;========================================

START_OUTPUT_CAPTURE PROC

    MOV capture_flag,0

    PRINT output_file_msg

    LEA SI,output_filename
    MOV CX,0

OUTPUT_NAME_LOOP:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE OUTPUT_NAME_END

    CMP CX,127
    JAE OUTPUT_NAME_END

    MOV [SI],AL
    INC SI
    INC CX

    JMP OUTPUT_NAME_LOOP


OUTPUT_NAME_END:

    MOV BYTE PTR [SI],0

    ; Create output file

    MOV AH,3CH
    MOV CX,0
    LEA DX,output_filename
    INT 21H

    JC OUTPUT_CREATE_FAILED

    MOV output_handle,AX
    MOV capture_flag,1
    RET


OUTPUT_CREATE_FAILED:

    PRINT output_error_msg

    RET

START_OUTPUT_CAPTURE ENDP

;========================================
; CLOSE OUTPUT FILE
;========================================

STOP_OUTPUT_CAPTURE PROC

    CMP capture_flag,1
    JNE STOP_OUTPUT_DONE

    MOV capture_flag,0

    MOV BX,output_handle
    MOV AH,3EH
    INT 21H

    PRINT output_success_msg

STOP_OUTPUT_DONE:

    RET

STOP_OUTPUT_CAPTURE ENDP

;===================================================
;FEATURE 1
;=====================================================

FREQUENCY_ANALYSIS PROC
    
    LEA DI,frequency ;stores starting address of frequency array
    MOV CX,128 ;128 times loop cholbe

    ; frequency array te shobar value 0 kore dibo
    LOOP1:

        MOV BYTE PTR [DI],0 

        INC DI

        LOOP LOOP1 
     
     
    ; Choose input method

        LEA DI,input_txt
        MOV CX,80
        CALL SELECT_INPUT

        CMP input_mode,'E'
        JE FREQUENCY_END

        CMP input_mode,'F'
        JE INPUT_READY

    ; Manual input

        PRINT input_msg

        LEA SI,input_txt
        MOV CX,80

        INPUT_LOOP:
            MOV AH,01H
            INT 21H

            CMP AL,13
            JE INPUT_END
        
            MOV [SI],AL
            INC SI

            LOOP INPUT_LOOP

        INPUT_END:
            MOV BYTE PTR [SI],0

        INPUT_READY:
         
         
    ; Calculate the number of characters entered

        LEA SI,input_txt

        MOV CX,0 ;cx diye count rakhtesi
    
    COUNT_INPUT:

        CMP BYTE PTR [SI],0 ;0 mane input nawa sesh
        JE INPUT_DONE

        INC CX
        INC SI

        JMP COUNT_INPUT 
        
    INPUT_DONE:
        
    ;count frequencies
        
        LEA SI, input_txt
        MOV DX,CX ;CX = DX = total input character count
        

    COUNT:

        CMP DX,0  ;go through kora sesh hoile frrquency display hobe
        JE DISPLAY_FREQUENCY 

        MOV BL,[SI] ;copies current character to BL

        ;printable ASCII characters between 32 and 126.

        ;CMP BL,32   
        ;JB NEXT_CHAR

        ;CMP BL,126
        ;JA NEXT_CHAR

        MOV BH,0

        INC frequency[BX] ;increases the value stored at the frequency array position            
    
    NEXT_CHAR:

        INC SI

        DEC DX

        JMP COUNT 
        
        
    
    ;DISPLAY FREQUENCY RESULTS
    DISPLAY_FREQUENCY:

        PRINT chr_frequency

        
        
        MOV BX,0 ;position dekhtese

    DISPLAY_LOOP:

        CMP BX,128
        JAE FREQUENCY_END

        MOV AL,frequency[BX];loads frequency FROM bx location to AL

        CMP AL,0
        JE SKIP_DISPLAY ;0 mane character ta e nai

        ; Display character

        ;MOV DX,BX
        MOV DL,BL

        PRINT_CHAR ;DL e ja thakbe tai print hobe

        ; Display separator

        MOV DL,':'

        PRINT_CHAR

        ; Display frequency number

        MOV AL,frequency[BX]

        MOV AH,0

        CALL PRINT_NUMBER

        ;PRINT newline 
        
        MOV DL,';'

        PRINT_CHAR


    SKIP_DISPLAY:

        INC BX

        JMP DISPLAY_LOOP
    
    FREQUENCY_END:
        RET
        
FREQUENCY_ANALYSIS ENDP


;=========================
;FEATURE2 - RLE ENCODING
;======================        

RLE_ENCODING PROC

    ; Choose input method

    LEA DI,input_txt
    MOV CX,80
    CALL SELECT_INPUT

    CMP input_mode,'E'
    JE RLE_END

    CMP input_mode,'F'
    JE RLE_INPUT_READY

    ; Manual input

    PRINT input_msg

    LEA SI,input_txt
    MOV CX,80

RLE_INPUT:
    MOV AH,01H
    INT 21H

    CMP AL,13
    JE RLE_INPUT_END

    MOV [SI],AL
    INC SI

    LOOP RLE_INPUT

RLE_INPUT_END:
    MOV BYTE PTR [SI],0

RLE_INPUT_READY:

    ; Calculate input length

    LEA SI,input_txt

    MOV CX,0 ;CX will count the total number of characters.    
    
RLE_LENGTH:
    CMP BYTE PTR [SI],0
    JE RLE_LENGTH_END

    INC CX ;CX counts the total number of characters.
    INC SI

    JMP RLE_LENGTH

RLE_LENGTH_END:

    MOV DI,CX ;DI total input length

    MOV SI,0

    ; Display result

    PRINT result
    

RLE_LOOP:

    CMP SI,DI ;Compares the current position with the total input length.
    JAE RLE_END ;all characters have been processed.

    ; Get current character

    MOV AL,input_txt[SI] ;Loads the current character from the input array into AL.

    MOV charValue,AL

    ; Initialize count

    MOV BX,1 ;repition counter 1 as already to paisi ekta

    INC SI
    

RLE_COUNT:

    CMP SI,DI ;whether the current position has reached the end of the input
    JAE RLE_DISPLAY ;all chr dekha sesh

    MOV AL,input_txt[SI]

    CMP AL,charValue
    
    JNE RLE_DISPLAY

    INC BX

    INC SI

    JMP RLE_COUNT
    
    
RLE_DISPLAY:

    ; Display character

    MOV DL,charValue

    PRINT_CHAR


    MOV DL,':'

    PRINT_CHAR

    ; Displaying total repitition count

    MOV AX,BX

    CALL PRINT_NUMBER

    ; Display semicolon if not finished

    CMP SI,DI ;sesh hoise kina check kortesi
    JAE RLE_LOOP 

    MOV DL,';'

    PRINT_CHAR

    JMP RLE_LOOP


RLE_END:

    ;PRINT newline

    RET
        
            
    
    
RLE_ENCODING ENDP    

    ; SI = current position
    ; DI = input length



;==========================================;
;FEATURE 3 : RLE DECODING
;=========================================

RLE_DECODING PROC

    ; Choose input method

    LEA DI,input_txt
    MOV CX,80
    CALL SELECT_INPUT

    CMP input_mode,'E'
    JE DECODE_END

    CMP input_mode,'F'
    JE RLE_DECODE_INPUT_READY

    ; Manual input

    PRINT rle_msg

    MOV SI,0

RLE_DECODE_INPUT:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE RLE_DECODE_INPUT_END

    MOV input_txt[SI],AL
    INC SI

    JMP RLE_DECODE_INPUT

RLE_DECODE_INPUT_END:

    MOV BYTE PTR input_txt[SI],0


RLE_DECODE_INPUT_READY:

    ; Calculate input length

    LEA SI,input_txt
    MOV DI,0

RLE_FILE_LENGTH:

    CMP BYTE PTR [SI],0
    JE RLE_LENGTH_DONE

    INC DI
    INC SI

    JMP RLE_FILE_LENGTH

RLE_LENGTH_DONE:

    MOV SI,0

    PRINT result

DECODE_LOOP:

    CMP SI,DI ;si hocche current position and di is total input length
    JAE DECODE_END ;entire input has been processed

    ; Read character

    MOV AL,input_txt[SI] ;read character

    MOV charValue,AL ;store character
        
    ADD SI,2 ;colon bad dilam

    MOV BX,0 ;bx = repitition count


READ_COUNT:

    CMP SI,DI
    JAE PRINT_DECODED

    MOV AL,input_txt[SI] ;read count digit

    CMP AL,';' ;repitition count ended
    JE PRINT_DECODED

    ; Convert ASCII digit into number

    SUB AL,'0'  ;let,4 = 34h-30h=4h

    MOV AH,0

    ; BX = BX * 10 + digit

    PUSH AX

    MOV AX,BX ;copies current count

    MOV CX,10

    MUL CX

    MOV BX,AX

    POP AX

    ADD BX,AX

    INC SI

    JMP READ_COUNT


PRINT_DECODED:

    ; Print character count times

    MOV CX,BX ;copies repitition count

PRINT_REPEAT:

    CMP CX,0
    JE CHECK_NEXT

    MOV DL,charValue

    PRINT_CHAR

    DEC CX ;one repitition has been completed

    JMP PRINT_REPEAT


CHECK_NEXT: ;moving to the next character-count pair


    CMP SI,DI
    JAE DECODE_LOOP

    INC SI ;ignores semicolon

    JMP DECODE_LOOP


DECODE_END:

    ;PRINT newline

    RET

RLE_DECODING ENDP





;========================================
; FEATURE 4 - BINARY ENCODING
;========================================

BINARY_ENCODING PROC

    ; Choose input method

    LEA DI,input_txt
    MOV CX,80
    CALL SELECT_INPUT

    CMP input_mode,'E'
    JE ENCODE_END

    CMP input_mode,'F'
    JE BINARY_INPUT_READY

    ; Manual input

    PRINT input_msg

    LEA SI,input_txt
    MOV CX,80

BINARY_INPUT:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE BINARY_INPUT_END

    MOV [SI],AL
    INC SI

    LOOP BINARY_INPUT

BINARY_INPUT_END:

    MOV BYTE PTR [SI],0

BINARY_INPUT_READY:

    PRINT result

    LEA SI,input_txt ; input array er starting address abar nibo

ENCODE_LOOP:

    MOV AL,[SI] ;current character AL e nibo from array

    CMP AL,0   ;string sesh kina check, 0 mears array faka
    JE ENCODE_END

    MOV BL,AL    ;ASCII value BL e store korbo
    MOV CX,8    ; as encoded in ascii and for that 8 bits, so BIT_LOOP 8bar ghurbe

BIT_LOOP:

    SHL BL,1      ; shifts each bit 1 position left and that bit is placed into CF- carry flag
    JC PRINT_ONE  ; Jump if Carry,, If CF = 1, jump to PRINT_ONE.

    MOV DL,'0'      ; dl e 0 so that PRINT_BIT e 0 print hoy
    JMP PRINT_BIT

PRINT_ONE:

    MOV DL,'1'    ; dl e 1 to print

PRINT_BIT:

    PRINT_CHAR      ; display

    LOOP BIT_LOOP   ;continue for 8bit

    MOV DL,' '     ; space after each character
    PRINT_CHAR

    INC SI

    JMP ENCODE_LOOP

ENCODE_END:

    ;PRINT newline

    RET  ;Returns control to the main program??????????????????????????????

BINARY_ENCODING ENDP 


;========================================
; BINARY DECODING
;========================================

BINARY_DECODING PROC

    ; Choose input method

    LEA DI,input_txt
    MOV CX,80
    CALL SELECT_INPUT

    CMP input_mode,'E'
    JE DECODE_BINARY_END

    CMP input_mode,'F'
    JE BINARY_DECODE_INPUT_READY

    ; Manual input

    PRINT binary_msg

    LEA SI,input_txt
    MOV CX,80

DECODE_INPUT:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE DECODE_INPUT_END

    MOV [SI],AL
    INC SI

    LOOP DECODE_INPUT

DECODE_INPUT_END:

    MOV BYTE PTR [SI],0

BINARY_DECODE_INPUT_READY:    ;input string er sesh indicate kore

    PRINT result

    LEA SI,input_txt

    MOV BX,0      ; binary value that will be converted to char, removing previous binary
    MOV CX,0      ;8 ta binary digit count korbe

DECODE_BINARY_LOOP:

    MOV AL,[SI]  ;current binary digit AL e nibo

    CMP AL,0   ;input sesh kina check
    JE DECODE_BINARY_END

    INC SI

    ; Ignore spaces

    CMP AL,' '  ;space kina check
    JE DECODE_BINARY_LOOP  ;space hole back to loop

    ; Check for valid binary digits

    CMP AL,'0'   ;digit 0 kina check
    JE ZERO_BIT

    CMP AL,'1'   ;digit 1 kina check
    JE ONE_BIT

    JMP DECODE_BINARY_END      ;invalid character hole decoding sesh


ZERO_BIT:

    SHL BL,1    ;ekta ekta bit add hoite thakbe, as bl e store kortesi
    INC CX      ;binary digit count 1 barabo

    JMP CHECK_BYTE

ONE_BIT:

    SHL BL,1
    INC BL ;current bit 1 hbe, tyy inc
    INC CX

CHECK_BYTE:

    CMP CX,8    ;8 ta bit complete hoise kina check
    JNE DECODE_BINARY_LOOP    ;8 bit na hole aro digit nibo

    ; Print decoded character

    MOV DL,BL   ;8-bit binary value DL e nibo
    PRINT_CHAR  ;corresponding ASCII character display 


    MOV BX,0    ;next character er jonno binary value reset

    MOV CX,0     ;bit counter abar 0 korbo

    JMP DECODE_BINARY_LOOP

DECODE_BINARY_END:

    ;PRINT newline

    RET

BINARY_DECODING ENDP

;====================================================
;FEATURE 6
;==================================================


PARITY_ERROR_DETECTION PROC

    PRINT parity_msg

    ; Choose input method

    LEA DI,parity_txt
    MOV CX,80
    CALL SELECT_INPUT

    CMP input_mode,'E'
    JE PARITY_DONE

    CMP input_mode,'F'
    JE PARITY_INPUT_READY

    ; Manual input

    PRINT parity_input_msg

    LEA SI,parity_txt
    MOV CX,0

PARITY_INPUT:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE PARITY_INPUT_END

    CMP CX,80
    JAE PARITY_INPUT_END

    MOV [SI],AL
    INC SI
    INC CX

    JMP PARITY_INPUT

PARITY_INPUT_END:

    MOV BYTE PTR [SI],0


PARITY_INPUT_READY:

    ; Calculate input length

    LEA SI,parity_txt
    MOV CX,0

PARITY_LENGTH:

    CMP BYTE PTR [SI],0
    JE PARITY_LENGTH_END

    INC CX
    INC SI

    JMP PARITY_LENGTH

PARITY_LENGTH_END:

    MOV parity_len,CL

    ; Check if input is empty
    CMP CX,0
    JE PARITY_DONE

    ; Ask for character position
    PRINT position_msg

    MOV AH,01H
    INT 21H
    SUB AL,'1' ;converts a human-readable position into a zero-based array index.

    CMP AL,0
    JL PARITY_INVALID

    CMP AL,8
    JG PARITY_INVALID

    CMP AL,parity_len
    JGE PARITY_INVALID

    MOV char_pos,AL ;Saves the selected character's array index in char_pos.

    ; Find selected character
    MOV SI,OFFSET parity_txt
    MOV AL,char_pos
    MOV AH,0
    ADD SI,AX

    ; Calculate even parity bit
    MOV BL,[SI]
    MOV CX,8
    MOV DL,0

PARITY_COUNT:
    SHR BL,1
    JNC PARITY_NEXT
    INC DL

PARITY_NEXT:
    LOOP PARITY_COUNT

    ; If number of 1s is odd, parity bit = 1
    AND DL,1
    MOV parity_bit,DL

    PRINT original_msg

    MOV DL,parity_bit
    ADD DL,'0'
    PRINT_CHAR

    ; Ask which bit to flip
    PRINT bit_msg

    MOV AH,01H
    INT 21H
    SUB AL,'0'

    CMP AL,0
    JL PARITY_INVALID

    CMP AL,7
    JG PARITY_INVALID

    MOV bit_pos,AL

    ; Generate bit mask
    MOV CL,bit_pos
    MOV AL,1
    SHL AL,CL

    ; Flip selected bit
    MOV SI,OFFSET parity_txt
    MOV BL,char_pos
    MOV BH,0
    ADD SI,BX

    XOR [SI],AL

    PRINT flip_msg

    ; Count 1s in modified character
    MOV BL,[SI]
    MOV CX,8
    MOV DL,0

PARITY_CHECK:
    SHR BL,1
    JNC PARITY_CHECK_NEXT
    INC DL

PARITY_CHECK_NEXT:
    LOOP PARITY_CHECK

    ; Add original parity bit
    ADD DL,parity_bit

    ; Check whether total number of 1s is even
    TEST DL,1
    JNZ PARITY_ERROR_FOUND

    PRINT no_error_msg
    JMP PARITY_DONE

PARITY_ERROR_FOUND:
    PRINT error_msg
    JMP PARITY_DONE

PARITY_INVALID:
    PRINT invalid_msg

PARITY_DONE:
    RET

PARITY_ERROR_DETECTION ENDP

;===================================================
;FEATURE 7
;=====================================================

    ; INPUT METHOD SELECTION

SELECT_INPUT PROC

    ; Save the destination array and size
    MOV file_dest,DI
    MOV file_limit,CX

INPUT_METHOD:

    PRINT input_method_msg

    MOV AH,01H
    INT 21H

    CMP AL,'1'
    JE MANUAL_INPUT

    CMP AL,'2'
    JE FILE_INPUT

    PRINT invalid_method_msg
    JMP INPUT_METHOD


MANUAL_INPUT:

    MOV input_mode,'M'
    RET


FILE_INPUT:

    CALL READ_INPUT_FILE
    RET

SELECT_INPUT ENDP



    ; READ DATA FROM FILE

READ_INPUT_FILE PROC

    PRINT input_filename_msg

    LEA SI,input_filename
    MOV BX,0

FILE_NAME_LOOP:

    MOV AH,01H
    INT 21H

    CMP AL,13
    JE FILE_NAME_END

    CMP BX,127
    JAE FILE_NAME_END

    MOV [SI],AL
    INC SI
    INC BX

    JMP FILE_NAME_LOOP


FILE_NAME_END:

    MOV BYTE PTR [SI],0

    ; Open input file
    MOV AX,3D00H
    LEA DX,input_filename
    INT 21H

    JC FILE_INPUT_ERROR

    MOV file_handle,AX

    ; Read file contents directly into destination array
    MOV BX,file_handle
    MOV AH,3FH
    MOV CX,file_limit
    MOV DX,file_dest
    INT 21H

    JC FILE_READ_ERROR

    ; Add zero terminator after actual bytes read
    MOV BX,file_dest
    ADD BX,AX
    MOV BYTE PTR [BX],0

    ; Close input file
    MOV BX,file_handle
    MOV AH,3EH
    INT 21H

    MOV input_mode,'F'
    RET


FILE_READ_ERROR:

    MOV BX,file_handle
    MOV AH,3EH
    INT 21H


FILE_INPUT_ERROR:

    PRINT file_error_msg
    MOV input_mode,'E'
    RET

READ_INPUT_FILE ENDP

    

     
;USED FOR FEATURE 1 AND 2
;DECIMAL VALUE MORE THAN 1 HOL

PRINT_NUMBER PROC
    
    PUSH BX 
    MOV  BX , 10
    MOV  CX , 0 ; digit counter

PN_DIVIDE : ;AX E RESULT RAKHA 

    MOV DX , 0
    DIV BX ; AX = AX /10 , DX = remainder
    PUSH DX
    INC CX
    CMP AX , 0
    JNE PN_DIVIDE ;JNZ                    
    
;Already CX e kotobar ghurte hobe save ase
PN_PRINT:

    POP DX
    ADD DL,30H

    PRINT_CHAR

    LOOP PN_PRINT
   
   POP BX
   RET
PRINT_NUMBER ENDP                        

    
    END MAIN


