;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Structure for the monsters
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Monster						STRUCT
Active						rmb		1						; 0 Inactive, 1 Active
Direction					rmb		1						; Moving direction 0: left, 1: right, 2: up, 4: down
Xpos						rmb		2						; MSB is whole and LSB fractional
Ypos						rmb		2						; MSB is whole and LSB fractional
Erase1						rmb		2						; Address to erase for work screen 0
Erase2						rmb		2						; Address to erase for work screen 1
DecisionCounter				rmb		1						; Counter before another direction change can be contemplated
							ENDSTRUCT

Monsters
Snake						Monster
Blob						Monster

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Monster Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MonsterMinDecision				equ		%10000000						; Counter before not can make a turn decision
SnakeFrameIncrement				equ		$10								; Increment of object frame counter
BlobFrameIncrement				equ		$20								; Increment of object frame counter
MonsterXVelocityRight			equ		$2F								; Velocity for left moving					
MonsterXVelocityLeft			equ		-MonsterXVelocityRight			; Velocity for right moving
MonsterYVelocityDown			equ		$3F								; Velocity for up moving
MonsterYVelocityUp				equ		-MonsterYVelocityDown			; Velocity for down moving

SnakeBitCounterSet				equ		$7F					

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Monster Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SnakeData
						fcb		$80,$85,$80,$85,$85,$8F,$85,$8F,$8F,$8A,$8F,$8A,$8A,$80,$8A,$80
						fcb		$85,$8A,$85,$8A,$80,$80,$80,$80,$80,$80,$80,$80,$85,$8A,$85,$8A
						fcb		$85,$8A,$85,$8A,$80,$80,$80,$80,$80,$80,$80,$80,$85,$8A,$85,$8A
						fcb		$80,$85,$85,$8A,$80,$80,$80,$85,$8A,$80,$80,$80,$85,$8A,$8A,$80
						fcb		$80,$80,$80,$85,$80,$85,$85,$8A,$85,$8A,$8A,$80,$8A,$80,$80,$80
						fcb		$80,$80,$80,$80,$85,$8A,$85,$8A,$85,$8A,$85,$8A,$80,$80,$80,$80
						fcb		$80,$80,$80,$80,$85,$8A,$85,$8A,$85,$8A,$85,$8A,$80,$80,$80,$80
						fcb		$85,$8F,$85,$8F,$80,$85,$80,$85,$8A,$80,$8A,$80,$8F,$8A,$8F,$8A

BlobData
						fcb		$A0,$A5,$F5,$FA,$E5,$EA,$90,$95,$AA,$A0,$F5,$FA,$E5,$EA,$9A,$90
						fcb		$F0,$F5,$E5,$EA,$90,$95,$A0,$A5,$FA,$F0,$E5,$EA,$9A,$90,$AA,$A0
						fcb		$E5,$EA,$95,$9A,$A0,$A5,$F5,$FA,$E5,$EA,$95,$9A,$AA,$A0,$F5,$FA
						fcb		$95,$9A,$A0,$A5,$F0,$F5,$E5,$EA,$95,$9A,$AA,$A0,$FA,$F0,$E5,$EA
						fcb		$A5,$AA,$F0,$F5,$E5,$EA,$90,$95,$A5,$AA,$FA,$F0,$E5,$EA,$9A,$90
						fcb		$F0,$F5,$E0,$E5,$95,$9A,$A0,$A5,$FA,$F0,$EA,$E0,$95,$9A,$AA,$A0
						fcb		$E0,$E5,$95,$9A,$E0,$E5,$F5,$FA,$EA,$E0,$95,$9A,$EA,$E0,$F5,$FA
						fcb		$90,$95,$A5,$AA,$90,$95,$E5,$EA,$9A,$90,$A5,$AA,$9A,$90,$E5,$EA

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the monsters on current work screen
; Uses: b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseAndDrawMonsters			ldu		#Snake						; get pointer to snake
								bsr		EraseMonster				; erase snake
								ldx		#SnakeFrame					; get pointer to snake frame
								ldb		#SnakeFrameIncrement		; get snake frame increment value
								ldy		#SnakeData					; pointer to snake draw data
								bsr		DrawMonster					; draw the snake
								ldu		#Blob						; get pointer to blob
								bsr		EraseMonster				; erase blob
								ldx		#BlobFrame					; get pointer to blob frame
								ldb		#BlobFrameIncrement			; get bob frame increment value
								ldy		#BlobData					; get pointer to blob draw data
								bsr		DrawMonster					; draw blob
								rts
									
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the monsters on current work screen
; Uses: b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseMonsters					ldu		#Snake						; get pointer to snake
								bsr		EraseMonster				; erase snake
								ldu		#Blob						; get pointer to blob
								bsr		EraseMonster				; erase blob
								rts
									

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase a monster on current work screen
; Pass monster in u
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseMonster			lda     Monster.Active,u				; active indicator
						bne		CheckWorkScreen?				; if it is active, go check work screen value
						rts										; otherwise exit
CheckWorkScreen?		tst		WorkNumber						; find current work screen
						beq		Erase1?							; Is screen 1
Erase2?					ldx		Monster.Erase2,u				; set screen 2
						bne		ClearErase2?					; if address is 0 nothing to erase
						rts	
ClearErase2?			clra									; clear
						clrb									; erase
						std		Monster.Erase2,u				; buffer
						bra		StartErase?						; go start erasing
Erase1?					ldx		Monster.Erase1,u				; set screen 1
						bne		ClearErase1?					; if address is 0 nothing to erase
						rts
ClearErase1?			clra									; clear
						clrb									; erase
						std		Monster.Erase1,u				; buffer
StartErase?				ldb		#ObjLines						; load number of lines as a counter
						lda		#BlackBlock						; load black block for erasing
Next1?					sta		,x								; store first byte of line
						sta		1,x								; store second byte of line
						decb									; decrement counter
						bne		GoToNext?						; if not done, go to next line
						rts
GoToNext?				leax	BytesPerLine,x					; go to next line
						bra 	Next1?							; process next line


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw a monster on current work screen
; Pass monster in u
; Pass frame in x (destroyed)
; Pass Frame Increment in b (destroyed)
; Pass pointer to Graphic data in y
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMonster				stb		TempByte1
						lda		,x									; Get monster frame
						adda	TempByte1							; increment monster frame
						sta		,x									; save monster frame
						sta		TempByte1							; save monster frame
NextSnBlb?				lda     Monster.Active,u    				; get control byte
						bne		ProcessMonster?						; if so, exit
						rts
ProcessMonster?			ldx		WorkScreen							; get work screen
						lda		Monster.Xpos,u						; Get x position
						adda	#ObjXOffset							; add x offset
						ldb		Monster.Ypos,u						; Get y position
						addb	#ObjYOffset							; add y offset
						bsr		FindAddessOffset					; get address offset
						leax	d,x									; get address to place monster
						tst		WorkNumber							; get work screen
						beq		Work0?								; if screen 1	
						stx		Monster.Erase2,u					; store erase for screen 2
						bra		CheckFrame?							; find frame
Work0?					stx		Monster.Erase1,u					; store erase for screen 1
CheckFrame?				lda		TempByte1							; get the monster frame
GetFrame?				lsra										;
						lsra										; divide
						lsra										;
						lsra										; by
						lsra										; 
						lsra										; 64
						lsla										; multiply
						leay	a,y									; set part one of snake/blob frame address
						lda		Monster.Xpos,u						; Get X position
						anda	#1									; Check for odd
						leay	a,y									; add 1 if odd
						ldb		#ObjLines							; get number of lines as counter
Next1?					lda		,y									; get first byte of snake/blob
						sta		,x									; store first byte of snake/blob
						lda		8,y									; get second byte of snake/blob
						sta		1,x									; store second byte of snake/blob
						decb										; decrement counter
						beq		DoneSnBlb?							; if done, go to next snake/blob
						leax	BytesPerLine,x						; go to next screen line
						leay	16,y								; go to next snake/blob line
						bra 	Next1?								; go to next line
DoneSnBlb?				rts



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the monsters
; 
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveMonsters			ldu		#Snake								; get pointer to snake
						bsr		MoveMonster							; move snake
						ldu		#Blob								; get pointer to blob
						bsr		MoveMonster							; move blob
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the snake blob positions
; Pass monster in u
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveMonster				lda     Monster.Active,u    				; get the snake/blob control byte
						bne		ProcessMonster?						; process the snake/blob
						rts											; otherwise exit
ProcessMonster?			lsr		Monster.DecisionCounter,u			; reduce counter to make sure we don't make multiple decisions at same intersection
						lbne	DoMove?								; If not zero, continue current direction
CheckIntersection?		lda		Monster.Xpos,u						; Get X position
						ldb		Monster.Ypos,u						; Get Y position
						bsr		IsIntersection						; Check if at an intersection
						lbeq	DoMove?								; If not an intersection, continue current direction
						bsr		Random								; Get a random byte
						anda	#%01111110							; between 2 and 62
						lsla										; double
						ldx		#Intersections						; get intersection list
						leax	a,x									; index from random
						ldd		,x									; get intersection
						sta		TargetXPos							; make that target X position
						stb		TargetYPos							; make that target Y position
StartDistranceCalc?		ldd		#$FFFF								; Max unsigned 16 bit	
						std		TempWord1							; Set the starter distance0
						lda		#MovementTableNumRecs				; Set number a records in table
						sta		MovementTableIndex					; counter
						ldx		#MovementTable						; Set to start of movement table
CheckTurn?				lda     Monster.Direction,u    				; Check we can turn, get current travel direction
						cmpa	Move.ReverseDirection,x				; are we moving opposite direction?
						beq		NextTurn?							; No 180 degree turns, check next direction
						lda		Monster.Xpos,u						; Get X position 
						ldb		Monster.Ypos,u						; Get Y position 
						adda	Move.WallXOffset,x					; Position to look for wall
						addb	Move.WallYOffset,x					; Position to look for wall
						pshs	x,y									; save x register
						bsr		IsWall								; check if there is a wall
						puls	x,y									; restore x register
						bne		NextTurn?							; if there is a wall, check next dir
						lda		Monster.Xpos,u						; Get bot X position
						ldb		Monster.Ypos,u						; Get bot Y position
						adda	Move.DistanceXOffset,x				; move one intersection x
						addb	Move.DistanceYOffset,x				; move one intersection y
						bsr		CalculateDistance					; Get the distace
						cmpd	TempWord1							; compare with current shortest distance
						bhi		NextTurn?							; If it is longer, skip to checking right
						std		TempWord1							; Store new shortest distance
						tfr		x,y									; set y to the address of the movement table with the current short distance
NextTurn?				leax	1,x									; go to next movement table record
						dec		MovementTableIndex					; decrement index				
						bne		CheckTurn?							; If not though the table, test next direction
DecisionMade?			lda		#MonsterMinDecision					; Set the minimum	
						sta		Monster.DecisionCounter,u			; decision counter to avoid multiple turns at an intersection
						lda		Move.Direction,y					; Set the current 
						sta		Monster.Direction,u					; move direction		
DoMove?					ldx		#MovementTable						; get movement table
						lda		Monster.Direction,u					; get move direction	
						deca										; subtract for index
						leax	a,x									; get proper position in movement table
						lda		Move.MonsterSetXDeltaMsb,x			; get x increment
						ldb		Move.MonsterSetXDeltaLsb,x
						addd	Monster.Xpos,u						; add X delta
						std		Monster.Xpos,u						; Set current X position
						lda		Move.MonsterSetYDeltaMsb,x			; get y increment
						ldb		Move.MonsterSetYDeltaLsb,x
						addd	Monster.Ypos,u						; add y delta
						std		Monster.Ypos,u						; Set current y position
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a monster needs added
; 
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAddMonsters		ldu		#Snake								; get pointer to snake								
						bsr		CheckAddMonster						; check if snake needs added
						ldu		#Blob								; get pointer to blob
						bsr		CheckAddMonster						; check if blob needs added
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAddMonster			lda     Monster.Active,u    				; get active value
						beq		AddMonster?							; if it is not active, add monster
						rts											; otherwise exit
AddMonster?				lda		#ObjDraw							; Get value for active
						sta		Monster.Active,u					; Set monster active
						ldd		#ObjEntranceY						; get y value of entrances
						std		Monster.Ypos,u						; set y value of entrances
						bsr		Random
						lsra										; Move bit 0 to carry condition
						bcc		RightEntrance?						; If set, use Right entrance
LeftEntrance?			ldd		#ObjEntranceLeftX					; Get X value
						std		Monster.Xpos,u						; Set X value
						lda		#ObjMoveRight						; get moving indicator for right
						sta		Monster.Direction,u					; set moving indicator
						bra		AllEntrance?						; go to common code for entrances
RightEntrance?			ldd		#ObjEntranceRightX					; Get X value
						std		Monster.Xpos,u						; Set X value
						lda		#ObjMoveLeft						; get moving indicator for left
						sta		Monster.Direction,u					; set moving indicator
AllEntrance?			clr		Monster.DecisionCounter,u			; clear the decision counter
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a monster has been shot`
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MonstersBulletCollision		ldu		#Snake
							bsr		MonsterManBulletCollision
							bsr		MonsterBotBulletCollision
							ldu		#Blob
							bsr		MonsterManBulletCollision
							bsr		MonsterBotBulletCollision
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a monster has been shot
; Monster record in u
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MonsterManBulletCollision	lda     BulletMan.Active				; get active status
							bne		MonsterActive?					; if not active, exit
							rts
MonsterActive?				lda		Monster.Active,u				; is monster active
							bne		CheckXPos?						; if yes check position
							rts
CheckXPos?					lda		Monster.Xpos,u					; get x pos of bot
							suba	BulletMan.Xpos					; subtract x pos of bullet
							bsr		AbsoluteValue					
							cmpa	#ObjXCollision					; compare to collision size
							bls		CheckYPos?						; if less than, check y
							rts										; otherwise exit
CheckYPos?					lda		Monster.Ypos,u					; get y pos of bot
							suba	BulletMan.Ypos					; subtract y pos of bullet
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; compare to collision size
							bls		Hit?							; if less, score a hit
							rts										; if no, exit
Hit?						clr		Monster.Active,u
							rts
														
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a monster has been shot
; Monster record in u
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MonsterBotBulletCollision	lda     BulletBot.Active				; get active status
							bne		MonsterActive?					; if not active, exit
							rts
MonsterActive?				lda		Monster.Active,u				; is monster active
							bne		CheckXPos?						; if yes check position
							rts
CheckXPos?					lda		Monster.Xpos,u					; get x pos of bot
							suba	BulletBot.Xpos					; subtract x pos of bullet
							bsr		AbsoluteValue					
							cmpa	#ObjXCollision					; compare to collision size
							bls		CheckYPos?						; if less than, check y
							rts										; otherwise exit
CheckYPos?					lda		Monster.Ypos,u					; get y pos of bot
							suba	BulletBot.Ypos					; subtract y pos of bullet
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; compare to collision size
							bls		Hit?							; if less, score a hit
							rts										; if no, exit
Hit?						clr		Monster.Active,u
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a blob touches man
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BlobCollision				lda		ManActive						; is the man active
							bne		Bullets?						; if yes, check bullet
							rts
Bullets?					tst		BulletCount						; does the man have bullets
							bne		Active?							; if yes check bob active
							rts
Active?						lda     Blob.Active						; get active status
							bne		CheckXPos?						; bot is active check x
							rts
CheckXPos?					lda		Blob.Xpos						; get blob x pos						
							suba	ManXpos							; subtract man x pos
							bsr		AbsoluteValue
							cmpa	#ObjXCollision					; in collision limit
							bls		CheckYPos?						; yes, check Y pos
							rts										; no, exit
CheckYPos?					lda		Blob.Ypos						; get blob y pos
							suba	ManYpos							; subtract man y pos
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; in collision limit
							bls		Hit?							; yes, process hit
							rts										; no, exit
Hit?						lda		BlobFrame						; get blob frame
							lsra									;
							lsra									; divide
							lsra									;
							lsra									; by
							lsra									; 
							lsra									; 64
							beq		Hit2?							; is zero, steal bullet
							rts										; otherwise exit
Hit2?						bsr		UsedBullet						; steal bullet
							bsr		DisplayBullets					; update bullet display
							bsr		TurnOnBlobSound					; turn on blob steal sound
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a snake touches man
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SnakeCollision				lda		ManActive						; Is man active
							bne		Bit?
							rts
Bit?						lda		SnakeBitCounter					; Already bit?
							beq		Active?							; no, check snake active
							deca									; decrease snake bit counter
							sta		SnakeBitCounter					; store snake bit counter
							rts
Active?						lda     Snake.Active					; get active status
							bne		CheckXPos?						; bot is active
							rts
CheckXPos?					lda		Snake.Xpos						; get snake x pos
							suba	ManXpos							; subtract man x pos
							bsr		AbsoluteValue
							cmpa	#ObjXCollision					; in collsion limit
							bls		CheckYPos?						; yes, checl y pos
							rts										; no, exit
CheckYPos?					lda		Snake.Ypos						; get snake y pos
							suba	ManYpos							; substract man y pos
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; in collision limit
							bls		Hit?							; yes, process hit
							rts										; no, exit
Hit?						lda		#SnakeBitCounterSet				; load snake bit counter value
							sta		SnakeBitCounter					; set snake bit counter
							rts
