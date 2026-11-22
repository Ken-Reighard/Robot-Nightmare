;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Letter Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
LetterLines				equ		5
LetterWidth				equ		3

GameOverLocation		equ		($2A*BytesPerLine)+$03
LevelTextLocation		equ		($2A*BytesPerLine)+$09
BonusTextLocation		equ		($18*BytesPerLine)+$03

GameOverText			fcn		"GAME OVER"
LevelText				fcn		"LEVEL"
BonusText				fcn		"BONUS"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Letter Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Letters
		fcb		$00,$0F,$0F,$0F,$0F,$0F,$0F,$0A,$0F,$00,$0A,$0A,$0A,$0A,$05,$0F,$05,$0F,$05,$0F,$0A,$0A,$0A,$0A,$0A,$0F,$0A,$0F,$0F,$0F,$0F,$0F,$0F,$00,$0F,$00,$00,$00,$00,$00,$0F,$0F,$0A,$0F,$0F,$0F,$00,$00,$00,$00,$00,$0F,$00,$00,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$00,$0A,$0A,$00,$00,$00,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A
		fcb		$05,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$00,$00,$0A,$0A,$0F,$0F,$0A,$0A,$0A,$0A,$0A,$00,$0A,$05,$0A,$05,$0A,$00,$05,$00,$00,$00,$00,$00,$00,$00,$0A,$00,$05,$00,$05,$00,$00,$00,$05,$00,$00,$0A,$00,$05,$00,$05,$00,$05,$00,$0A,$00,$0A,$00,$00,$00,$0A,$00,$0A,$00,$00,$0A,$0A,$0A,$0A,$00,$0A,$00,$00,$0A,$00,$0A,$00,$0A,$00
		fcb		$0A,$0F,$0A,$0A,$0F,$0F,$0A,$0F,$00,$00,$0F,$0A,$0A,$0A,$0A,$0F,$0A,$0F,$05,$00,$0A,$05,$0A,$00,$05,$00,$00,$0F,$00,$00,$0A,$0A,$0F,$0F,$0A,$00,$0A,$00,$0A,$0A,$00,$0F,$05,$0F,$0F,$0A,$00,$05,$0A,$0A,$0F,$0A,$0A,$00,$00,$0A,$00,$00,$0A,$0A,$00,$0A,$00,$00,$0A,$0A,$0A,$00,$00,$00,$00,$00,$0A,$00,$0A,$00,$00,$00
		fcb		$0F,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$00,$00,$0A,$05,$05,$05,$00,$05,$0F,$00,$00,$00,$00,$00,$00,$00,$0A,$00,$05,$00,$00,$05,$00,$00,$05,$0A,$00,$0A,$00,$05,$05,$05,$0A,$00,$0A,$0A,$00,$0A,$00,$00,$0A,$0A,$00,$0A,$00,$00,$0A,$0A,$0A,$00,$00,$00,$0A,$00,$0A,$00,$00,$00,$00,$00
		fcb		$0A,$0F,$0F,$0F,$0F,$0A,$0F,$0A,$0F,$0F,$0A,$0F,$0A,$0A,$05,$0A,$05,$0A,$0F,$00,$05,$00,$05,$0A,$00,$0F,$00,$0F,$0F,$0F,$0F,$00,$0F,$00,$0F,$0F,$00,$0F,$00,$00,$0F,$00,$0A,$05,$0F,$0A,$0F,$0A,$05,$00,$0A,$0F,$0A,$00,$0A,$00,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$00,$00,$0A,$0A,$00,$00,$00,$00,$00,$0A,$00,$0A

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw text on the current work screen
; Text pointed by u
; Location in d
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawTextWorkScreen		ldx		WorkScreen						; get work screen
						leax	d,x								; set pointer to offset
NextLetter?				lda		,u+								; get letter
						bne		FindLetter?						; hit 0, end of text
						rts
FindLetter?				suba	#$41							; set value to an offset
						bcs		Skip?							; less than, not a letter
						ldy		#Letters						; load man table address
						leay	a,y								; set to the first byte of the Letter
						pshs	x								; save start location of letter
						bsr		DrawLetter
ReadyNextLetter?		puls	x								; restore start location of letter
						leax	3,x								; Move to next letter
						bra		NextLetter?						; get next letter
Skip?					leax	2,x								; move over 2/3 a letter
						bra		NextLetter?


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw a letter
; Letter pointed to by y
; Location pointed to by x
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawLetter				ldb		#LetterLines					; Get the Letter of lines in a Letter
Next1?					lda		,y								; get the first byte to send
						ora		LetterColor						; set color
						sta		,x								; set the first byte on page 1
						lda		26,y							; get the second byte (10 over in table)
						ora		LetterColor						; set the color
						sta		1,x								; set the second byte on page 1
						lda		52,y							; get the second byte (10 over in table)
						ora		LetterColor						; set the color
						sta		2,x								; set the second byte on page 1
						decb									; decrement counter
						beq		Exit?							; if done, exit
						leax	BytesPerLine,x					; Go to next screen line
						leay	78,y							; go to next group in man table
						bra 	Next1?							; process next line
Exit?					rts						

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase text on the current work screen
; Text pointed by u
; Location in d
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseTextWorkScreen		ldx		WorkScreen						; get work screen
						leax	d,x								; set pointer to offset
NextLetter?				lda		,u+								; get letter
						bne		FindLetter?						; hit 0, end of text
						rts
FindLetter?				ldb		#LetterLines					; Get the Letter of lines in a Letter
						pshs	x								; save start location of letter
Next1?					lda		#BlackBlock						; get the first byte to send
						sta		,x								; set the first byte on page 1
						sta		1,x								; set the second byte on page 1
						sta		2,x								; set the second byte on page 1
						decb									; decrement counter
						beq		ReadyNextLetter?				; if done, exit
						leax	BytesPerLine,x					; Go to next screen line
						bra 	Next1?							; process next line
ReadyNextLetter?		puls	x								; restore start location of letter
						leax	3,x								; Move to next letter
						bra		NextLetter?						; get next letter

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Undeline text on the current work screen
; Text pointed by u
; Location in d
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
UnderlineTextWorkScreen	ldx		WorkScreen						; get work screen
						leax	d,x								; set pointer to offset
						leax	BytesPerLine*6,x
NextLetter?				lda		,u+								; get letter
						bne		FindLetter?						; hit 0, end of text
						rts
FindLetter?				ldb		#LetterLines					; Get the Letter of lines in a Letter
						pshs	x								; save start location of letter
Next1?					lda		#$0F							; get the first byte to send
						ora		LetterColor
						sta		,x								; set the first byte on page 1
						sta		1,x								; set the second byte on page 1
						lda		#$06							; get the first byte to send
						ora		LetterColor
						sta		2,x								; set the second byte on page 1
ReadyNextLetter?		puls	x								; restore start location of letter
						leax	3,x								; Move to next letter
						bra		NextLetter?						; get next letter
