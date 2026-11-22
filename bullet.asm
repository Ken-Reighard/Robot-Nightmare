;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Structure for the bullets
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Bullet						STRUCT
Active						rmb		1					; Active status of object
Xpos						rmb		2					; MSB is whole and LSB fractional
Ypos						rmb		2					; MSB is whole and LSB fractional
Erase1						rmb		2					; Address to erase for work screen 0
Erase2						rmb		2					; Address to erase for work screen 1
CurrentMoveDirection		rmb		1					; Moving direction 0: none, 1: left, 2: right, 4: up, 8: down
							ENDSTRUCT

Bullets
BulletMan					Bullet
BulletBot					Bullet


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bullet Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BulletLines					equ		1
BulletXVelocityRight		equ		$7F							; Velocity for left moving					
BulletXVelocityLeft			equ		-BulletXVelocityRight		; Velocity for right moving
BulletYVelocityDown			equ		$9F							; Velocity for up moving
BulletYVelocityUp			equ		-BulletYVelocityDown		; Velocity for down moving
BulletMoveLeftXOffset		equ		-1							; X offset to check left moves
BulletMoveRightXOffset		equ		1							; X offset to check right moves
BulletMoveUpYOffset			equ		-1							; Y offset to check up moves
BulletMoveDownYOffset		equ		1							; Y offset to check down moves
StartingBulletCount			equ		$20

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bullet Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BulletData					fcb		$CA,$C5

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Bullet Graphic on current work screen
; Uses: a,b,x,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseAndDrawBullets			ldu		#BulletMan					; pointer to man bullet
							bsr		EraseBullet					; erase
							bsr		DrawBullet					; draw
							ldu		#BulletBot					; pointer to bullet bot
							bsr		EraseBullet					; erase
							bsr		DrawBullet					; draw
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Bullet Graphic on current work screen
; Uses: a,b,x,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseBullets				ldu		#BulletMan					; pointer to man bullet
							bsr		EraseBullet					; erase
							ldu		#BulletBot					; pointer to bullet bot
							bsr		EraseBullet					; erase
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Bullet Graphic on current work screen
; Bullet record in u
; Uses: a,b,x,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseBullet					tst		WorkNumber						; Check work screen
							beq		Work0?							; Is it screen 1
							ldx		Bullet.Erase2,u					; Set screen 2
							beq		EndBullet?						; if address is 0 nothing to erase
							clra									; clear
							clrb									; erase
							std		Bullet.Erase2,u					; buffer
							bra		StartErase?						; Goto erase
Work0?						ldx		Bullet.Erase1,u					; Set screen 1
							beq		EndBullet?						; if address is 0 nothing to erase
							clra									; clear
							clrb									; erase
							std		Bullet.Erase1,u					; buffer
StartErase?					lda		#BlackBlock						; Set black box for erase
							sta		,x								; store first byte on line						
EndBullet?					rts	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the Bullet Graphics on current work screen
; Bullet record in u
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawBullet				lda     Bullet.Active,u						; get active status
						bne		ProcessBullet?						; if not active, exit
						rts
ProcessBullet?			ldy		#BulletData							; get start of bullet table
						ldx		WorkScreen							; get work screen
						lda		Bullet.Xpos,u						; Get x position
						ldb		Bullet.Ypos,u						; Get y position
						bsr		FindAddessOffset					; get address offset
						leax	d,x									; get address to place bot
						tst		WorkNumber							; get work screen
						beq		Work0?								; if screen 1	
						stx		Bullet.Erase2,u						; store erase for screen 2
						bra		CheckOdd?							; find frame
Work0?					stx		Bullet.Erase1,u						; store erase for screen 1
CheckOdd?				lda		Bullet.Xpos,u						; Get X position
						anda	#1									; Check for odd
						leay	a,y									; add 1 if odd
						lda		,y									; get first byte of bullet
						sta		,x									; store first byte of bullet
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the bullets positions
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveBullets				bsr		ManMoveBullet
						bsr		BotMoveBullet
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the man bullet position
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManMoveBullet			lda     BulletMan.Active   					; get the bullet active status
						bne		ProcessBullet?						; process the bullet
						rts											; otherwise exit
ProcessBullet?			ldx		#MovementTable						; get movement table
						lda		BulletMan.CurrentMoveDirection		; get move direction	
						deca										; subtract for index
						leax	a,x									; get proper position in movement table
						lda		BulletMan.Xpos						; get x pos
						ldb		BulletMan.Ypos						; get y pos
						adda	Move.BulletWallXOffset,x			; Position to look for wall
						addb	Move.BulletWallYOffset,x			; Position to look for wall
						pshs	x									; save x register
CheckWall?				bsr		IsWall								; check if there is a wall
						puls	x									; restore x register
						beq		DoMove?								; no wall, move bullet
						clr		BulletMan.Active					; set inactive
						rts
DoMove?					lda		Move.BulletSetXDeltaMsb,x
						ldb		Move.BulletSetXDeltaLsb,x
						addd	BulletMan.Xpos						; add X delta
						std		BulletMan.Xpos						; Set current X position
						lda		Move.BulletSetYDeltaMsb,x
						ldb		Move.BulletSetYDeltaLsb,x
						addd	BulletMan.Ypos						; add Y delta
						std		BulletMan.Ypos						; Get current Y position
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the bot bullet position
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotMoveBullet			lda     BulletBot.Active   					; get the bullet active status
						bne		ProcessBullet?						; process the bullet
						rts											; otherwise exit
ProcessBullet?			ldx		#MovementTable						; get movement table
						lda		BulletBot.CurrentMoveDirection		; get move direction	
						deca										; subtract for index
						leax	a,x									; get proper position in movement table
						lda		BulletBot.Xpos						; get x pos
						ldb		BulletBot.Ypos						; get y pos
						adda	Move.BulletWallXOffset,x			; Position to look for wall
						addb	Move.BulletWallYOffset,x			; Position to look for wall
						pshs	x									; save x register
CheckWall?				bsr		IsWall								; check if there is a wall
						puls	x									; restore x register
						beq		DoMove?								; no wall, move bullet
						clra
						sta		BulletBot.Active					; set inactive
						sta		Bot0.Shooting						; clear shooting kludge
						sta		Bot1.Shooting
						sta		Bot2.Shooting
						sta		Bot3.Shooting
						rts
DoMove?					lda		Move.BulletSetXDeltaMsb,x			
						ldb		Move.BulletSetXDeltaLsb,x
						addd	BulletBot.Xpos						; add X delta
						std		BulletBot.Xpos						; Set current X position
						lda		Move.BulletSetYDeltaMsb,x
						ldb		Move.BulletSetYDeltaLsb,x
						addd	BulletBot.Ypos						; add Y delta
						std		BulletBot.Ypos						; Get current Y position
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Add a bullet from the man
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManRequestBullet		tst		ManRequestShoot						; is shoot being requested
						bne		IsDead?								; yes, check if man is dead
						rts
IsDead?					clr		ManRequestShoot						; clear shot request
						tst		ManDead								; is the man dead
						beq		IsBullets?							; if not, check if there are bullets
						clr		ManRequestShoot						; clear shot request
						rts
IsBullets?				tst		BulletCount							; is there bullets
						bne		IsUsing?							; if yes, already shooting
						rts
IsUsing?				lda		BulletMan.Active					; Is the bullet used
						beq		ManMoving?							; if no, check that moving
						rts
ManMoving?				lda		ManRequestMoveDirection				; get request direction
						bne		Snake?								; if moving check snake state
Current?				lda		ManCurrentMoveDirection				; get request direction
						bne		Snake?								; if moving check snake state
						rts
Snake?					tst		SnakeBitCounter						; Is paralized by snake
						beq		Wall?								; check shooting into a wall
						rts
Wall?					sta		BulletMan.CurrentMoveDirection		; store direction for bullet
						ldx		#MovementTable						; load the movement table
						deca										; decrement for index
						leax	a,x									; move to spot for direction
						lda		ManXpos								; Get the x position of the man
						adda	Move.WallXOffset,x					; adjust for wall location
						ldb		ManYpos								; get man y position
						addb	Move.WallYOffset,x					; adjust for wall location
						pshs	a,b,x								; save registers
						bsr		IsWall								; check if it is a wall
						tstb										; check return
						puls	a,b,x								; restore register
						beq		CreateBullet?						; if not a wall, create the bullet
						rts
CreateBullet?			pshs	a									; save a (x pos)
						tfr		b,a									; move b to a (y pos)
						clrb										; clear b
						std		BulletMan.Ypos						; store the y position for the bullet
						puls	a									; restore a (x pos)
						std		BulletMan.Xpos						; store x position for the bullet
						lda		#ObjDraw							; get the draw value
						sta		BulletMan.Active					; set bullet to active
						lda		SoundControl						; get sound control
						bsr		TurnOnShootSound
						bsr		UsedBullet							; subtract from bullet count
						bsr		DisplayBullets						; display bullet count
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Add a bullet from the bot
; Bot in u
; Direction in b
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotRequestBullet		stb		BulletBot.CurrentMoveDirection
						ldx		#MovementTable
						decb
						leax	b,x
						lda		Bot.Xpos,u
						adda	Move.WallXOffset,x
						ldb		Bot.Ypos,u
						addb	Move.WallYOffset,x
						pshs	a,b,x
						bsr		IsWall
						puls	a,b,x
						beq		CreateBullet?
						rts
CreateBullet?			pshs	a
						tfr		b,a
						clrb	
						std		BulletBot.Ypos
						puls	a
						std		BulletBot.Xpos
						lda		#ObjDraw						
						sta		BulletBot.Active
						bsr		TurnOnShootSound
						inc		Bot.Shooting,u
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subtract a bullet
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
UsedBullet				lda		BulletCount							; if bullets > 0 
						bne		Subtract?
						rts
Subtract?				adda	#$99								; add to subtract for bcd
						daa										
						sta		BulletCount
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Add 10 bullets
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CollectedBullets		lda		BulletCount					
						cmpa	#$89							; bigger than this. max 99
						bls		Add?
						lda		#$99
						bra		Store?
Add?					adda	#$0A	
						daa
Store?					sta		BulletCount
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display bullets
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayBullets			ldd		#ScoreLine					; set line location
						std		NumberLoc
						lda		#$A0						; set color	
						sta		NumberColor			
						lda		#$0E						; set location
						ldb		BulletCount					; first digit
						lsrb		
						lsrb
						lsrb
						lsrb								
						bsr		DrawNumber
						lda		#$0F						; set location
						ldb		BulletCount					; second digit
						andb	#$0F
						bsr		DrawNumber
						rts
