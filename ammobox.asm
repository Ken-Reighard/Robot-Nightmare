;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Data for the AmmoBox
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AmmoBoxOnTimerSet		equ		$0170
AmmoBoxOffTimerSet		equ		$0400

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; AmmoBox Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AmmoBoxData	
						fcb		$E0,$F0,$90,$80,$E0,$F0,$90,$80
						fcb		$E5,$F5,$95,$85,$EA,$FA,$9A,$8A
						fcb		$EF,$FF,$9F,$8F,$EF,$FF,$9F,$8F
						fcb		$EF,$F5,$95,$85,$EA,$FA,$9F,$8A
						fcb		$E5,$FF,$95,$85,$EA,$FF,$9A,$8A
						fcb		$E5,$F5,$9F,$85,$EF,$FA,$9A,$8A
						fcb		$EF,$FF,$9F,$8F,$EF,$FF,$9F,$8F
						fcb		$E0,$F0,$90,$80,$E0,$F0,$90,$80

AmmoBoxLocation			fdb		$0D07,$3107,$194F,$254F,$0D1F,$311F,$1F13,$1F2B
						

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the AmmoBox Graphic on current work screen
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseAmmoBox			tst		WorkNumber						; Check work screen
						beq		Work0?							; Is it screen 1
						ldx		AmmoBoxErase2					; Set screen 2
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		AmmoBoxErase2					; buffer
						bra		StartErase?						; Goto erase
Work0?					ldx		AmmoBoxErase1					; Set screen 1
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		AmmoBoxErase1					; buffer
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
; Draw the AmmoBox Graphic on current work screen
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawAmmoBox				lda     AmmoBoxActive   				; Get control byte
						bne		DrawAmmoBox1?					; If not, exit
						rts
DrawAmmoBox1?			bsr		DrawAmmoBox1
DecTimer?				ldx		AmmoBoxOnTimer					; decrement time
						leax	-1,x
						stx		AmmoBoxOnTimer
						bne		Exit?
						bsr		TurnOffAmmoBox
Exit?					rts	

DrawAmmoBox1			ldy		#AmmoBoxData					; load man table address
						ldx		WorkScreen						; load current work screen address
						lda		AmmoBoxXpos						; load x position
						adda	#ObjXOffset						; add x offset
						ldb		AmmoBoxYpos						; load y position
						addb	#ObjYOffset						; add y offset
						bsr		FindAddessOffset				; get the address offset based on x,y
						leax	d,x								; add offset to screen
						tst		WorkNumber						; determine the work screen
						beq		Work0?							; to set the proper erase location 
						stx		AmmoBoxErase2					; screen 2
						bra		CheckFrame?						; go get frame
Work0?					stx		AmmoBoxErase1					; screen 1
CheckFrame?				lda		AmmoBoxFrame					; get frame
						adda	#ObjFrameIncrement				; increment frame counter
						sta		AmmoBoxFrame					; save frame counter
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
						beq		Exit?						; if done, check timer
						leax	BytesPerLine,x					; Go to next screen line
						leay	8,y								; go to next group in man table
						bra 	Next1?							; process next line
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the AmmoBox 
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffAmmoBox			clr		AmmoBoxActive					; turn off active
						ldd		#AmmoBoxOffTimerSet				; reset off timer
						std		AmmoBoxOffTimer
						bsr		TurnOffAmmoBoxSound				; turn off sound
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check to add AmmoBox 
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAddAmmoBox			lda		AmmoBoxActive					; If active exit
						beq		Counter?
						rts
Counter?				ldx		AmmoBoxOffTimer					; Check timer
						leax	-1,x
						stx		AmmoBoxOffTimer
						beq		AddAmmoBox?
						rts
AddAmmoBox?				inc		AmmoBoxActive					; set active
						ldd		#AmmoBoxOnTimerSet				; set the timer
						std		AmmoBoxOnTimer
						ldx		#AmmoBoxLocation				; get the location list
						bsr		Random							
						anda	#$0E							; get 2 to 14
						leax	a,x								; get the location from table
						clrb									; make lsb 0
						lda		,x								; X position
						std		AmmoBoxXpos
						lda		1,x								; Y position
						std		AmmoBoxYpos
						bsr		TurnOnAmmoBoxSound
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Did man run over ammo box
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManAmmoBoxCollision		lda		AmmoBoxActive						; Check box it active
						bne		CheckXPos?
						rts
CheckXPos?				lda		ManXpos								; check X position
						cmpa	AmmoBoxXpos
						beq		CheckYPos?
						rts
CheckYPos?				lda		ManYpos								; check Y position
						cmpa	AmmoBoxYpos
						beq		AddBullets?
						rts
AddBullets?				bsr		CollectedBullets     
						bsr		DisplayBullets
						bsr		TurnOffAmmoBox
						bsr		TurnOnAmmoSound
						rts
						