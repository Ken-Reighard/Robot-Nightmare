;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Data for the Trap Door
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TrapDoorXposSet				equ		$1F
TrapDoorYposSet				equ		$07

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Trap Door Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TrapDoorData	
						fcb		$A0,$B0,$C0,$D0,$A0,$B0,$C0,$D0
						fcb		$AF,$BF,$CF,$DF,$AF,$BF,$CF,$DF
						fcb		$AA,$BA,$CA,$DA,$A5,$B5,$C5,$D5
						fcb		$AF,$BA,$CF,$DA,$A5,$BF,$C5,$DF
						fcb		$AA,$BF,$CA,$DF,$AF,$B5,$CF,$D5
						fcb		$AA,$BA,$CA,$DA,$A5,$B5,$C5,$D5
						fcb		$AF,$BF,$CF,$DF,$AF,$BF,$CF,$DF
						fcb		$A0,$B0,$C0,$D0,$A0,$B0,$C0,$D0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Trap Door Graphic on current work screen
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseTrapDoor			tst		WorkNumber						; Check work screen
						beq		Work0?							; Is it screen 1
						ldx		TrapDoorErase2					; Set screen 2
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		TrapDoorErase2					; buffer
						bra		StartErase?						; Goto erase
Work0?					ldx		TrapDoorErase1					; Set screen 1
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		TrapDoorErase1					; buffer
StartErase?				ldb		#ObjLines						; Set number of lines for object as counter
						lda		#BlackBlock						; Set black box for erase
Next1?					sta		,x								; store first byte on line
						sta		1,x								; store second byte on line
						decb									; decrement counter
						beq		Exit?							; if done, exit
						leax	BytesPerLine,x					; go to next line
						bra 	Next1?							; process next line
Exit?					rts	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the Trap Door Graphic on current work screen
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawTrapDoor			lda     LevelEnd   						; Get control byte
						bne		DrawTrapDoor1?					; If not, exit
						rts
DrawTrapDoor1?			ldy		#TrapDoorData					; load man table address
						ldx		WorkScreen						; load current work screen address
						lda		TrapDoorXpos					; load x position
						adda	#ObjXOffset						; add x offset
						ldb		TrapDoorYpos					; load y position
						addb	#ObjYOffset						; add y offset
						bsr		FindAddessOffset				; get the address offset based on x,y
						leax	d,x								; add offset to screen
						tst		WorkNumber						; determine the work screen
						beq		Work0?							; to set the proper erase location 
						stx		TrapDoorErase2					; screen 2
						bra		CheckFrame?						; go get frame
Work0?					stx		TrapDoorErase1					; screen 1
CheckFrame?				lda		BotFrame						; get frame
GetFrame?				lsra									; divide
						lsra									;
						lsra									; by
						lsra									;
						lsra									; 64
						lsra									;
						leay	a,y								; get first part of address
						ldb		#ObjLines						; set number of lines as counter
Next1?					lda		,y								; get the first byte to send
						sta		,x								; set the first byte
						lda		4,y								; get the second byte (16 over in table)
						sta		1,x								; set the second byte
						decb									; decrement counter
						bne		Next0?							; if done, check timer
						rts
Next0?					leax	BytesPerLine,x					; Go to next screen line
						leay	8,y								; go to next group in man table
						bra 	Next1?							; process next line

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the Trap Door Graphic on current work screen
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManTrapDoorCollision	lda		LevelEnd						; If not in a level end status
						bne		CheckGameOver?					; exit
						rts
CheckGameOver?			lda		GameOver
						beq		CheckXPos?
						rts
CheckXPos?				lda		ManXpos							; Check X position
						cmpa	TrapDoorXpos
						beq		CheckYPos?						; If equal check Y
						rts
CheckYPos?				lda		ManYpos							; Check Y position
						cmpa	TrapDoorYpos
						beq		GoToNext?						; If equal go next level
						rts
GoToNext?				bsr		ScoreLevel
						bsr		IncrementLevel
						bsr		FlashMaze
						bsr		NewLevel
						rts
						
