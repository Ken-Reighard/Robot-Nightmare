;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Number Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
NumberLines					equ		5
NumberWidth					equ		2
;NumberColor					fcb		$80
;NumberLoc					fdb		ScoreLine

ScoreLine					equ		$59*BytesPerLine
LevelLine					equ		$30*BytesPerLine
BonusLine					equ		$18*BytesPerLine

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Number Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Numbers
		fcb		$0F,$05,$0F,$0F,$0A,$0F,$0F,$0F,$0F,$0F,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A
		fcb		$0A,$05,$00,$00,$0A,$0A,$0A,$00,$0A,$0A,$0A,$00,$0A,$0A,$0A,$00,$00,$0A,$0A,$0A
		fcb		$0A,$05,$0F,$05,$0F,$0F,$0F,$00,$0F,$0F,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A
		fcb		$0A,$05,$0A,$00,$00,$00,$0A,$00,$0A,$00,$0A,$00,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A
		fcb		$0F,$05,$0F,$0F,$00,$0F,$0F,$00,$0F,$00,$0A,$00,$0A,$0A,$0A,$0A,$0A,$0A,$0A,$0A

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the number
; a position
; b digit
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawNumber				pshs	a,b								; save a and b
						ldd		NumberLoc						; get the offset for the numbers
						ldx		#Screen1Loc						; get work screen
						leax	d,x								; set pointer to offset
						puls	a,b								; restore a and b
						lsla	a								; multiply by 2 
						leax	a,x								; add the offset for the digit
						ldy		#Numbers						; load man table address
						leay	b,y								; set to the first byte of the number
						ldb		#NumberLines					; Get the number of lines in a number
Next1?					lda		,y								; get the first byte to send
						ora		NumberColor						; set color
						sta		,x								; set the first byte on page 1
						sta		ScreenSize,x					; set the first byte on page 2
						lda		10,y							; get the second byte (10 over in table)
						ora		NumberColor						; set the color
						sta		1,x								; set the second byte on page 1
						sta		(ScreenSize+1),x				; set the second byte on page 2
						decb									; decrement counter
						beq		Exit?							; if done, exit
						leax	BytesPerLine,x					; Go to next screen line
						leay	20,y							; go to next group in man table
						bra 	Next1?							; process next line
Exit?					rts	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display a two digit number
; Color in TempByte1
; Location in TempByte2
; Value in TempByte3
; used a,.b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayTwoDigit			lda		TempByte1					; get color
						sta		NumberColor
						lda		TempByte2					; get location
						ldb		TempByte3					; get value
						lsrb
						lsrb
						lsrb
						lsrb
						bsr		DrawNumber					; digit 1	
						lda		TempByte2					; location
						inca								; digit 2
						ldb		TempByte3
						andb	#$0F					
						bsr		DrawNumber
						rts
