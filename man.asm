;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Man Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManXStart				equ		$1F00
ManYStart				equ		$1F00
ManXVelocityRight		equ		$4F						; Velocity for left moving					
ManXVelocityLeft		equ		-ManXVelocityRight		; Velocity for right moving
ManYVelocityDown		equ		$5F						; Velocity for up moving
ManYVelocityUp			equ		-ManYVelocityDown		; Velocity for down moving

SetDeadManCounter		equ		$60
StartingLives			equ		$05
ManExitY				equ		$13

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; man Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManData
						fcb		$C5,$CA,$C0,$C0,$C5,$CA,$C0,$C0,$C5,$CA,$C0,$C0,$C5,$CA,$C0,$C0,$C0,$C0,$C5,$CA,$C0,$C0,$C5,$CA,$C0,$C0,$C5,$CA,$C0,$C0,$C5,$CA
						fcb		$D0,$D5,$D5,$DF,$D0,$D5,$D0,$D5,$D5,$DF,$D0,$D5,$D0,$D5,$D0,$D5,$DF,$DA,$DA,$D0,$DA,$D0,$DA,$D0,$DA,$D0,$DF,$DA,$DA,$D0,$DA,$D0
						fcb		$D0,$D5,$D0,$D5,$D5,$DF,$D5,$DF,$D0,$D5,$D0,$D5,$D5,$DF,$D5,$DF,$DA,$D0,$DA,$D0,$DF,$DA,$DF,$DA,$DA,$D0,$DA,$D0,$DF,$DA,$DF,$DA
						fcb		$D5,$DF,$D0,$D5,$D0,$D5,$D0,$D5,$D0,$D5,$D5,$DF,$D0,$D5,$D0,$D5,$DA,$D0,$DF,$DA,$DA,$D0,$DA,$D0,$DF,$DA,$DA,$D0,$DA,$D0,$DA,$D0
						fcb		$A0,$A5,$A0,$A5,$A5,$AF,$A0,$A5,$A5,$AF,$A0,$A5,$A5,$AF,$A0,$A5,$AA,$A0,$AA,$A0,$AA,$A0,$AF,$AA,$AA,$A0,$AF,$AA,$AA,$A0,$AF,$AA
						fcb		$A0,$A5,$A0,$A5,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA,$AA,$A0,$AA,$A0,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA,$A5,$AA
						fcb		$A0,$A5,$A0,$A5,$A5,$AA,$A5,$AA,$A0,$A0,$A5,$AA,$A5,$AA,$A5,$AA,$AA,$A0,$AA,$A0,$A5,$AA,$A5,$AA,$A5,$AA,$A0,$A0,$A5,$AA,$A5,$AA
						fcb		$A0,$A5,$A0,$A5,$A5,$AA,$A5,$AA,$A0,$A0,$A0,$A0,$A5,$AA,$A5,$AA,$AA,$A0,$AA,$A0,$A5,$AA,$A5,$AA,$A0,$A0,$A0,$A0,$A5,$AA,$A5,$AA

ManDeadData
						fcb		$90,$90,$B5,$BF,$B0,$B0,$F5,$FF,$90,$90,$BF,$BA,$B0,$B0,$FF,$FA
						fcb		$90,$95,$B5,$BA,$B0,$B5,$F5,$FA,$9A,$90,$B5,$BA,$BA,$B0,$F5,$FA
						fcb		$90,$95,$B5,$BA,$B0,$B5,$F5,$FA,$9A,$90,$B5,$BA,$BA,$B0,$F5,$FA
						fcb		$95,$9F,$B0,$B0,$B5,$BF,$F0,$F0,$9F,$9A,$B0,$B0,$BF,$BA,$F0,$F0
						fcb		$90,$95,$B5,$BA,$B0,$B5,$F5,$FA,$9A,$90,$B5,$BA,$BA,$B0,$F5,$FA
						fcb		$90,$95,$B5,$BA,$B0,$B5,$F5,$FA,$9A,$90,$B5,$BA,$BA,$B0,$F5,$FA
						fcb		$95,$9A,$B0,$B5,$B5,$BA,$F0,$F5,$95,$9A,$BA,$B0,$B5,$BA,$FA,$F0
						fcb		$95,$9A,$B0,$B5,$B5,$BA,$F0,$F5,$95,$9A,$BA,$B0,$B5,$BA,$FA,$F0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Man Graphic on current work screen
; Also will draw the top of the entrance area when the man leaves it
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseMan				tst		WorkNumber						; Check work screen
						beq		Work0?							; Is it screen 1
						ldx		ManErase2						; Set screen 2
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		ManErase2						; buffer
						bra		StartErase?						; Goto erase
Work0?					ldx		ManErase1						; Set screen 1
						beq		Exit?							; if address is 0 nothing to erase
						clra									; clear
						clrb									; erase
						std		ManErase1						; buffer
StartErase?				ldb		#ObjLines						; Set number of lines for object as counter
						lda		#BlackBlock						; Set black box for erase
Next1?					sta		,x								; store first byte on line
						sta		1,x								; store second byte on line
						decb									; decrement counter
						beq		CheckWall?						; if done, exit
						leax	BytesPerLine,x					; go to next line
						bra 	Next1?							; process next line
CheckWall?				lda		CloseManExitFlag				; Get flag to draw close the man entrance 
						beq		Exit?							; If zero, don't need to
						lda		ForceInvisible
						ora		NowInvisible
						bne		Exit?
						ldd		MazeManExit						; get first section of wall
						bsr		DrawMazeBlock					; draw it (on both screens)
						ldd		MazeManExit+2					; get second section
						bsr		DrawMazeBlock					; draw it (on both screens)
						dec		CloseManExitFlag				; clear flag
Exit?					rts	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the Man Graphic on current work screen
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMan					lda     ManActive    					; Get control byte
						bne		IsDead?							; If not, exit
						rts
IsDead?					lda		ManDead
						bne		DeadMan?
DrawMan1?				ldy		#ManData						; load man table address
						ldx		WorkScreen						; load current work screen address
						lda		ManXpos							; load x position
						adda	#ObjXOffset						; add x offset
						ldb		ManYpos							; load y position
						addb	#ObjYOffset						; add y offset
						bsr		FindAddessOffset				; get the address offset based on x,y
						leax	d,x								; add offset to screen
						tst		WorkNumber						; determine the work screen
						beq		Work0?							; to set the proper erase location 
						stx		ManErase2						; screen 2
						bra		CheckFrame?						; go get frame
Work0?					stx		ManErase1						; screen 1
CheckFrame?				lda		ManFrame						; get frame
						ldb     ManCurrentMoveDirection    		; check moving
						beq		GetFrame?						; no, just get current frame
						ldb		SnakeBitCounter
						bne		GetFrame?
						adda	#ObjFrameIncrement				; increment frame counter
						sta		ManFrame						; save frame counter
GetFrame?				lsra									; divide
						lsra									;
						lsra									; by
						lsra									;
						lsra									; 64
						lsra									;
						lsla									; Multiple by 4
						lsla									; make a mult of 4
						leay	a,y								; get first part of address
						lda     ManFacing    					; get control byte
						lsla									; multiply by 2
						leay	a,y								; get second part of address
						lda		ManXpos							; get the x position
						anda	#1								; check if odd or even
						leay	a,y								; get last part of address
						ldb		#ObjLines						; set number of lines as counter
Next1?					lda		,y								; get the first byte to send
						sta		,x								; set the first byte
						lda		16,y							; get the second byte (16 over in table)
						sta		1,x								; set the second byte
						decb									; decrement counter
						beq		Exit?							; if done, exit
						leax	BytesPerLine,x					; Go to next screen line
						leay	32,y							; go to next group in man table
						bra 	Next1?							; process next line
Exit?					rts	
DeadMan?				ldy		#ManDeadData					; load man table address
						ldx		WorkScreen						; load current work screen address
						lda		ManXpos							; load x position
						adda	#ObjXOffset						; add x offset
						ldb		ManYpos							; load y position
						addb	#ObjYOffset						; add y offset
						bsr		FindAddessOffset				; get the address offset based on x,y
						leax	d,x								; add offset to screen
						tst		WorkNumber						; determine the work screen
						beq		WorkD0?							; to set the proper erase location 
						stx		ManErase2						; screen 2
						bra		CheckDFrame?					; go get frame
WorkD0?					stx		ManErase1						; screen 1
CheckDFrame?			lda		ManFrame						; get frame
						adda	#ObjFrameIncrement				; increment frame counter
						sta		ManFrame						; save frame counter
GetDFrame?				lsra									; divide
						lsra									;
						lsra									; by
						lsra									;
						lsra									; 64
						lsra									;
						lsla									; Multiple by 2
						leay	a,y								; get first part of address
						lda		ManXpos							; get the x position
						anda	#1								; check if odd or even
						leay	a,y								; get last part of address
						ldb		#ObjLines						; set number of lines as counter
NextD1?					lda		,y								; get the first byte to send
						sta		,x								; set the first byte
						lda		8,y								; get the second byte (8 over in table)
						sta		1,x								; set the second byte
						decb									; decrement counter
						beq		Exit?							; if done, exit
						leax	BytesPerLine,x					; Go to next screen line
						leay	16,y							; go to next group in man table
						bra 	NextD1?							; process next line
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the man position
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveMan					lda		ManStarting							; get control byte
						beq		Reg?								; if not go to regular move
						lda		ManCurrentMoveDirection				; get current move direction
						cmpa	#ObjMoveUp							; is it up?
						beq		CheckNewY?							; if yes, check the y position
						lda		ManRequestMoveDirection				; check requested move direction
						cmpa	#ObjMoveUp							; is it up?
						bne		Exit?								; if no, exit (no other directions accepted)
CheckNewY?				lda		ManYpos								; Get current Y position
						cmpa	#ManExitY							; is it the position for ending exit
						bne		NewUp?								; if not, process up
						clr		ManStarting							; clear starting flag
						lda		#$02								; load a one
						sta		CloseManExitFlag					; store that to flag to draw the top of the start box
						rts											; exit
NewUp?					clr		ManRequestMoveDirection				; clear out the requested direction
						ldx		#MovementTable						; get movement table
						leax	ObjMoveUp-1,x						; get index for up movement
						lda		Move.Direction,x					; Set the current 
						sta		ManCurrentMoveDirection				; move direction		
						lbra	DoMove?								; perform the move
Reg?					tst		SnakeBitCounter
						beq		IsDead?
						rts
IsDead?					tst		ManDead
						beq		RegMove?
						rts
RegMove?				lda		ManXpos								; get x pos
						ldb		ManYpos								; get y pos
						bsr		IsIntersection						; check if at an intersection
						bne		DetermineRequest?					; If yes, process choice
						ldx		#MovementTable						; get movement table
						lda		ManCurrentMoveDirection				; get current move direction
						lbeq	DoMove?								; if 0 (not moving) skip to process move
						deca										; get movement table index
						leax	a,x									; find proper start of movement table
						lda		ManRequestMoveDirection				; get requested move direction
						cmpa	Move.ReverseDirection,x				; is it the opposite direction to current
						bne		DoMove?								; if not, skip to process move
DetermineRequest?		ldx		#MovementTable						; get movement table
						lda		ManRequestMoveDirection				; get requested direction
						beq		CheckMove?							; if no request, check the current move
						deca										; get index for table
						leax	a,x									; get start for requested move direction
CheckTurn?				lda		ManXpos								; get x pos
						ldb		ManYpos								; get y pos
						adda	Move.WallXOffset,x					; Position to look for wall
						addb	Move.WallYOffset,x					; Position to look for wall
						pshs	x									; save x register
						bsr		IsWall								; check if there is a wall
						puls	x									; restore x register
						lbne	CheckMove?							; if requested turns into a wall, check current move
						lda		Move.Direction,x					; Set the current 
						sta		ManCurrentMoveDirection				; move direction		
						lda		Move.Face,x							; get the face to turn to
						bita	#ObjFaceLeave						; Should the facing change?
						bne		CheckMove?							; If no, proceed to move
						sta		ManFacing							; Set facing
CheckMove?				ldx		#MovementTable						; get movement table
						lda		ManCurrentMoveDirection				; get current move direction
						beq		Exit?								; if not movin, exit
						deca										; get index for movement table
						leax	a,x									; get proper part in movement table
CheckCurrentDirection?	lda		ManXpos								; get x pos
						ldb		ManYpos								; get y pos
						adda	Move.WallXOffset,x					; Position to look for wall
						addb	Move.WallYOffset,x					; Position to look for wall
						pshs	x									; save x register
						bsr		IsWall								; check if there is a wall
						puls	x									; restore x register
						lbne	Exit?								; if into wall, exit
DoMove?					lda		Move.ManSetXDeltaMsb,x
						ldb		Move.ManSetXDeltaLsb,x
						addd	ManXpos								; add X delta
						std		ManXpos								; Set current X position
						lda		Move.ManSetYDeltaMsb,x
						ldb		Move.ManSetYDeltaLsb,x
						addd	ManYpos								; add X delta
						std		ManYpos								; Set current X position
						rts
Exit?					clr		ManCurrentMoveDirection				; make current direction no movement
						rts
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot has been shot
; Bot record in u
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManBulletCollision			lda		ManActive
							bne		ManDead?
							rts
ManDead?					lda		ManDead							; is man dying
							beq		BulletActive?					; if yes, exit
							dec		ManDeadTimer
							beq		ClearDead?
							rts
ClearDead?					clr		ManDead
							bsr		ProcessDeath
							rts
BulletActive?				lda     BulletBot.Active				; get bullet active
							bne		CheckXPos?						; if not active, exit
							rts
CheckXPos?					lda		ManXpos							; get the man x pos
							suba	BulletBot.Xpos					; subtrack bullet x pos
							bsr		AbsoluteValue
							cmpa	#ObjXCollision					; in collision limit
							bls		CheckYPos?						; yes, check y pos
							rts										; no, exit
CheckYPos?					lda		ManYpos							; get man y pos
							suba	BulletBot.Ypos					; subtract bullet y pos
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; in collision limit
							bls		Hit?							; yes, process hit
							rts										; no, exit
Hit?						inc		ManDead							; set dying indicator
							lda		#SetDeadManCounter				; load and set
							sta		ManDeadTimer					; dying counter
							bsr		TurnOnManDeathSound				; set dying man sound
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display the lives remaining
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayLives			ldd		#ScoreLine					; set location to score line 
						std		NumberLoc					
						lda		#$D0						; set color
						sta		NumberColor
						lda		#$0A						; location
						ldb		Lives
						andb	#$0F						; only look at one nibble
						bsr		DrawNumber
						rts

				
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Handle the man's death
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ProcessDeath			dec		Lives						; substract a life
						bsr		DisplayLives				
						lda		Lives						; out of lives?						
						bne		Next?
						inc		GameOver					; set game over
						lda		#IgnoreInputCountSet
						sta		IgnoreInputCount		
						clr		ManActive					
						rts
Next?					bsr		ResetMan					; reset man
						bsr		TurnOffManDeathSound		
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if the man hit a bot
; Uses: a,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManBotsCollision		lda		ManDead						; already dead?
						beq		Check?
						rts
Check?					ldu		#Bot0
						bsr		ManBotCollision
						ldu		#Bot1
						bsr		ManBotCollision
						ldu		#Bot2
						bsr		ManBotCollision
						ldu		#Bot3
						bsr		ManBotCollision
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if the man hit a particular bot
; Bot in u
; Uses: a,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManBotCollision			lda		Bot.Active,u					; only check if
						bne		CheckXPos?						; bot is active
						rts
CheckXPos?				lda		ManXpos							; get the man x pos
						suba	Bot.Xpos,u						; substract the bot x pos
						bsr		AbsoluteValue
						cmpa	#ObjXCollision					; in collision limit
						bls		CheckYPos?						; yes, check y pos
						rts										; no, exit
CheckYPos?				lda		ManYpos							; get the man y pos
						suba	Bot.Ypos,u						; suntract the bot y pos
						bsr		AbsoluteValue
						cmpa	#ObjYCollision					; in collision limit
						bls		DeadMan?						; yes, man is dead
						rts										; no, exit
DeadMan?				inc		ManDead							; set dying indicator
						lda		#SetDeadManCounter				; load and set
						sta		ManDeadTimer					; dying counter
						bsr		TurnOnManDeathSound				; set dying man sound
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Absolute Value
; value in a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AbsoluteValue			tsta
						bpl		Exit?
						nega
Exit?					rts
