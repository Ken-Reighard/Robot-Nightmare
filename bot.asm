;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Structure for the evil robots
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Bot							STRUCT
Active						rmb		1						; 0 Inactive, 1 Active
Facing						rmb		1						; 0 Left, 1 Right
Twoheaded					rmb		1						; 0 One, 1 Two
Direction					rmb		1						; Moving direction 0: left, 1: right, 2: up, 4: down
Dying						rmb		1						; 0 Alive, 1 Dying
DeathCountDown				rmb		1						; Timer for death sequence
Xpos						rmb		2						; MSB is whole and LSB fractional
Ypos						rmb		2						; MSB is whole and LSB fractional
Erase1						rmb		2						; Address to erase for work screen 0
Erase2						rmb		2						; Address to erase for work screen 1
DecisionCounter				rmb		1						; Counter before another direction change can be contemplated
ChaseMode					rmb		1						; 0 Random, 1 Chase
TargetXOffset				rmb		1						; Offset for chasing man in chase mode
Shooting					rmb		1						; Is this the bot sghooting
							ENDSTRUCT

Bots
Bot0						Bot								; First Robot
Bot1						Bot								; Second Robot
Bot2						Bot								; Third Robot
Bot3						Bot								; Forth Robot

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bot Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MaxMaxBots					equ		$04						; Absolute maximum of robots
DyingBotColor1				equ		$C0						; Dying bot color for even frames
DyingBotColor2				equ		$B0						; Dying bot color for odd frames
SetDyingBotCounter			equ		$20
InitialNewBotTimer			equ		$40						; Initial value for first bot to enter screen
NormalNewBotTimer			equ		$FF						; Initial vaue for bots to enter screen
Bot0VelocityRight			equ		$3F						; Velocity for left moving					
Bot0VelocityLeft			equ		-Bot0VelocityRight		; Velocity for right moving
BotYVelocityDown			equ		$4F						; Velocity for up moving
BotYVelocityUp				equ		-BotYVelocityDown		; Velocity for down moving
BotMinDecision				equ		%10000000				; Counter before not can make a turn decision
BotDistLeftXOffset			equ		-6						; X offset to check left moves
BotDistRightXOffset			equ		7						; X offset to check right moves
BotDistUpYOffset			equ		-12						; Y offset to check up moves
BotDistDownYOffset			equ		12						; Y offset to check down moves
BotOneHeaded				equ		0						; One headed bot
BotTwoHeaded				equ		1						; Two headed bot

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bot Drawing Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotData	
							fcb		$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A
							fcb		$00,$00,$00,$00,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$00,$00,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$00,$00,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A
							fcb		$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A
							fcb		$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00
							fcb		$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$00,$05,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00,$0A,$00
							fcb		$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A
							fcb		$00,$00,$00,$00,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$00,$00,$00,$00,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A
							fcb		$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$05,$0F,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$05,$0A,$05,$0A,$05,$0A,$05,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A,$0F,$0A
BotTargetTable
							fdb		$0707,$072B,$074F,$1F07,$1F4F,$3707,$3728,$374F

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase and move all bots on current work screen
; 
; Uses: a,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseAndDrawBots			lda		MaxBots								; Get Max Bots on screen
							suba	NumBots								; subtract number of bots to get index
							ldu		#BotColor							; Get bot color list
							lda		a,u									; get current bot color
							sta		CurrentDefaultBotColor				; store it for later
							lda		BotFrame							; Get bot frame
							adda	#ObjFrameIncrement					; increment bot frame
							sta		BotFrame							; save bot frame
							ldu		#Bot0								; Get first bot
							bsr		EraseBot							; Erase it
							bsr		DrawBot								; Draw it
							ldu		#Bot1								; Get second bot
							bsr		EraseBot							; Erase it
							bsr		DrawBot								; Draw it
							ldu		#Bot2								; get third bot
							bsr		EraseBot							; Erase it
							bsr		DrawBot								; Draw it
							ldu		#Bot3								; get forth bot
							bsr		EraseBot							; Erase it
							bsr		DrawBot								; Draw it
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase all bots on current work screen
; 
; Uses: a,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseBots					lda		MaxBots								; Get Max Bots on screen
							suba	NumBots								; subtract number of bots to get index
							ldu		#Bot0								; Get first bot
							bsr		EraseBot							; Erase it
							ldu		#Bot1								; Get second bot
							bsr		EraseBot							; Erase it
							ldu		#Bot2								; get third bot
							bsr		EraseBot							; Erase it
							ldu		#Bot3								; get forth bot
							bsr		EraseBot							; Erase it
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the Bot Graphics on current work screen
; Bot record in u
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseBot					tst		WorkNumber						; find current work screen
							beq		Work0?							; Is screen 1
							ldx		Bot.Erase2,u					; set screen 2
							beq		EndBot?							; if address is 0 nothing to erase
							clra									; clear
							clrb									; erase
							std		Bot.Erase2,u					; buffer
							bra		StartErase?						; go start erasing
Work0?						ldx		Bot.Erase1,u					; set screen 1
							beq		EndBot?							; if address is 0 nothing to erase
							clra									; clear
							clrb									; erase
							std		Bot.Erase1,u					; buffer
StartErase?					ldb		#ObjLines						; load number of lines as a counter
							lda		#BlackBlock						; load black block for erasing
Next1?						sta		,x								; store first byte of line
							sta		1,x								; store second byte of line
							decb									; decrement counter
							beq		EndBot?							; if done, go to next bot
							leax	BytesPerLine,x					; go to next line
							bra 	Next1?							; process next line
EndBot?						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw the Bot Graphics on current work screen
; Bot record in u
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawBot						lda     Bot.Active,u	   					; get control byte
							beq		DoneBot?							; if no, go to next bot
							ldy		#BotData							; Get bot image table
							ldx		WorkScreen							; get work screen
							lda		Bot.Xpos,u							; Get x position
							adda	#ObjXOffset							; add x offset
							ldb		Bot.Ypos,u							; Get y position
							addb	#ObjYOffset							; add y offset
							bsr		FindAddessOffset					; get address offset
							leax	d,x									; get address to place bot
							tst		WorkNumber							; get work screen
							beq		Work0?								; if screen 1	
							stx		Bot.Erase2,u						; store erase for screen 2
							bra		CheckFrame?							; find frame
Work0?						stx		Bot.Erase1,u						; store erase for screen 1
CheckFrame?					lda		BotFrame	
GetFrame?					lsra										;
							lsra										; divide
							lsra										;
							lsra										; by
							lsra										; 
							lsra										; 64
							lsla										; multiply
							lsla										; by 
							lsla										; 8
							leay	a,y									; set part one of bot frame address
							lda     Bot.Facing,u    					; get control byte
							lsla										; multiply by 
							lsla										; 4 
							leay	a,y									; get second part of address
							lda     Bot.Twoheaded,u    					; get control byte
							lsla										; multiply by 2
							leay	a,y									; get third part of address
							lda		Bot.Xpos,u							; Get X position
							anda	#1									; Check for odd
							leay	a,y									; add 1 if odd
							tst		Bot.Dying,u							; has bot been shot
							beq		Default?							; Bot is not dying, go check color
							dec		Bot.DeathCountDown,u				; decrement countdown
							bne		DyFrame?							; Still dying, get the frame for death image
							clr		Bot.Active,u						; Done dying, clear active flag
							clr		Bot.Dying,u							; and sying flag
							lda		Bot0.Dying							; see if any bots still dying
							ora		Bot1.Dying							;
							ora		Bot2.Dying							;
							ora		Bot3.Dying							;
							bne		SubtractBots?						; If others are, skip setting sound
							bsr		TurnOffDyingBotSound
SubtractBots?				lda		NumBots								; Get the number of bots 
							deca										; subtract one
							sta		NumBots								; Save the number of bots
							beq		NoBots?								; More than one, skip sound change
							bra		DyFrame?							; Go get the dying frame
NoBots?						bsr		TurnOffRobotSound					; Get sound control byte
DyFrame?					lda		BotFrame							; Get the bot frame
							bita	#$40								; check bit 7
							bne		DyBot1?								; Go get color 2
DyBot0?						lda		#DyingBotColor1						; get color 1
							bra		SetColor?							; go set the color
DyBot1?						lda		#DyingBotColor2						; get color 2
							bra		SetColor?							; go set the color
Default?					lda		CurrentDefaultBotColor				; get the normal color
SetColor?					sta		CurrentBotColor						; set the color for the bot
							ldb		#ObjLines							; get number of lines as counter
Next1?						lda		,y									; get first byte of bot
							ora		CurrentBotColor						; set color
							sta		,x									; store first byte of bot
							lda		32,y								; get second byte of bot
							ora		CurrentBotColor						; set color
							sta		1,x									; store second byte of bot
							decb										; decrement counter
							beq		DoneBot?							; if done, go to next bot
							leax	BytesPerLine,x						; go to next screen line
							leay	64,y								; go to next bot line
							bra 	Next1?								; go to next line
DoneBot?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the bot positions
; 
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveBots
							ldu		#Bot0								; Get first Bot
							bsr		MoveBot								; move bot
							ldu		#Bot1								; Get second Bot
							bsr		MoveBot								; move bot
							ldu		#Bot2								; Get third Bot
							bsr		MoveBot								; move bot
							ldu		#Bot3								; Get forth Bot
							bsr		MoveBot								; move bot
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move the bot positions
; Bot record in u
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveBot						lda     Bot.Active,u	   					; get control byte
							beq		DoneBot?							; if no, go to next bot
							lsr		Bot.DecisionCounter,u				; reduce counter to make sure we don't make multiple decisions at same intersection
							lbne	DoMove?								; If not zero, continue current direction
CheckIntersection?			lda		Bot.Xpos,u							; Get X position
							ldb		Bot.Ypos,u							; Get Y position
							bsr		IsIntersection						; Check if at an intersection
							lbeq	DoMove?								; If not an intersection, continue current direction
DetermineMode?				lda		Bot.ChaseMode,u						; Get the pursuit mode
							beq		IsRandomMode?						; we are in random mode
IsTrackMode?				lda		ManXpos								; Get X position of man
							ldb		ManYpos								; Get Y position of man
							adda	Bot.TargetXOffset,u					; Offset for tracking
							sta		TargetXPos							; Make taget man position
							stb		TargetYPos							; Make taget man position
							bra		StartDistranceCalc?					; Start calculating distance to target
IsRandomMode?				bsr		Random								; Get a random byte
							anda	#%00000111							; between 2 and 62
							ldx		#BotTargetTable						; get intersection list
							leax	a,x									; index from random
							ldd		,x
							sta		TargetXPos							; make that target X position
							stb		TargetYPos							; make that target Y position
StartDistranceCalc?			ldd		#$FFFF								; Max unsigned 16 bit	
							std		TempWord1							; Set the starter distance0
							lda		#MovementTableNumRecs				; Set number a records in table
							sta		MovementTableIndex					; counter
							ldx		#MovementTable						; Set to start of movement table
CheckTurn?					lda     Bot.Direction,u 			   		; Check we can turn, get current travel direction
							cmpa	Move.ReverseDirection,x				; are we moving opposite direction?
							beq		NextTurn?							; No 180 degree turns, check next direction
							lda		Bot.Xpos,u							; Get X position 
							ldb		Bot.Ypos,u							; Get Y position 
							adda	Move.WallXOffset,x					; Position to look for wall
							addb	Move.WallYOffset,x					; Position to look for wall
							pshs	x,y									; save x register
							bsr		IsWall								; check if there is a wall
							puls	x,y									; restore x register
							bne		NextTurn?							; if there is a wall, check next dir
							lda		Bot.Xpos,u							; Get bot X position
							ldb		Bot.Ypos,u							; Get bot Y position
							adda	Move.DistanceXOffset,x				; move one intersection x
							addb	Move.DistanceYOffset,x				; move one intersection y
							bsr		CalculateDistance					; Get the distace
							cmpd	TempWord1							; compare with current shortest distance
							bhi		NextTurn?							; If it is longer, skip to checking right
							std		TempWord1							; Store new shortest distance
							tfr		x,y									; set y to the address of the movement table with the current short distance
NextTurn?					leax	1,x									; go to next movement table record
							dec		MovementTableIndex					; decrement index				
							bne		CheckTurn?							; If not though the table, test next direction
DecisionMade?				lda		#BotMinDecision						; Set the minimum	
							sta		Bot.DecisionCounter,u				; decision counter to avoid multiple turns at an intersection
							lda		Move.Direction,y					; Set the current 
							sta		Bot.Direction,u						; move direction		
							lda		Move.Face,y							; get the face to turn to
							bita	#ObjFaceLeave						; Should the facing change?
							bne		DoMove?								; If no, proceed to move
							sta		Bot.Facing,u						; Set facing
DoMove?						ldx		#MovementTable						; get movement table
							lda		Bot.Direction,u						; get move direction	
							deca										; subtract for index
							leax	a,x									; get proper position in movement table
							lda		Move.BotSetXDeltaMsb,x				; Get X increment
							ldb		Move.BotSetXDeltaLsb,x
							addd	Bot.Xpos,u							; add X delta
							std		Bot.Xpos,u							; Set current X position
							lda		Move.BotSetYDeltaMsb,x				; Get Y increment
							ldb		Move.BotSetYDeltaLsb,x
							addd	Bot.Ypos,u							; add Y delta
							std		Bot.Ypos,u							; Set current Y position
DoneBot?					rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot needs to be added
; 
; Uses: a,b,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAddBot					lda		NumBots								; Get the number of bots on screen
							cmpa	MaxBots								; Get the max number of bots that can be currently on screen
							bne		CheckTimer?							; If not the same, check the timer
							rts
CheckTimer?					dec		NewBotTimer							; Decrement the counter
							beq		FindBotToAdd?						; If it is zero, go find a space to add a bot
							rts
FindBotToAdd?				ldu		#Bot0								; u is pointer to first bot
							lda     Bot.Active,u	   					; get active status
							beq		AddBot?								; If not active, add the bot here
							ldu		#Bot1								; u is pointer to second bot
							lda     Bot.Active,u	   					; get active status
							beq		AddBot?								; If not active, add the bot here
							ldu		#Bot2								; u is pointer to third bot
							lda     Bot.Active,u	   					; get active status
							beq		AddBot?								; If not active, add the bot here
							ldu		#Bot3								; u is pointer to forth bot
							lda     Bot.Active,u	   					; get active status
							beq		AddBot?								; If not active, add the bot here
							bra 	Exit?								; No space found, go to exit (should not happen)
AddBot?						lda		#ObjDraw							; Get value for active
							sta		Bot.Active,u						; Set bot active
							ldd		#ObjEntranceY						; Y location of entrances
							std		Bot.Ypos,u							; Store in bot
							bsr		Random
							lsla										; Check bit
							bcc		RightEntrance?						; If set, use Right entrance
LeftEntrance?				lda		#objFaceRight						; Left entrance, get face right value
							sta		Bot.Facing,u						; set face right
							ldd		#ObjEntranceLeftX					; Get X value
							std		Bot.Xpos,u							; Set X value
							lda		#ObjMoveRight						; get moving indicator for right
							sta		Bot.Direction,u						; set moving indicator
							bra		AllEntrance?						; go to common code for entrances
RightEntrance?				lda		#objFaceLeft						; Right entrance, get face left value
							sta		Bot.Facing,u						; set face left
							ldd		#ObjEntranceRightX					; Get X value
							std		Bot.Xpos,u							; Set X value
							lda		#ObjMoveLeft						; get moving indicator for left
							sta		Bot.Direction,u						; set moving indicator
AllEntrance?				clra										; clear
							sta		Bot.DecisionCounter,u				; clear the decision counter
							sta		Bot.DeathCountDown,u
							lda		#NormalNewBotTimer					; Get new bot timer
							sta		NewBotTimer							; Set new bot time
							lda		NumBots								; Add to bot count
							inca
							sta		NumBots								; save the bot counter
							bsr		TurnOnRobotSound					; set play multi bot sound
Exit?						rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot has been shot`
; Uses: u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotsBulletCollision			ldu		#Bot0
							bsr		BotManBulletCollision
							bsr		BotBotBulletCollision
							ldu		#Bot1
							bsr		BotManBulletCollision
							bsr		BotBotBulletCollision
							ldu		#Bot2
							bsr		BotManBulletCollision
							bsr		BotBotBulletCollision
							ldu		#Bot3
							bsr		BotManBulletCollision
							bsr		BotBotBulletCollision
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot has been shot
; Bot record in u
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotManBulletCollision		lda     BulletMan.Active				; get bullet active
							bne		BotDying?						; if not active, exit
							rts
BotDying?					lda		Bot.Dying,u						; is bot dying
							beq		BotActive?						; if yes, exit 
							rts
BotActive?					lda		Bot.Active,u					; is bot active
							bne		CheckXPos?						; if no, exit
							rts
CheckXPos?					lda		Bot.Xpos,u						; get x pos of bot
							suba	BulletMan.Xpos					; subtract x pos of bullet
							bsr		AbsoluteValue					
							cmpa	#ObjXCollision					; compare to collision size
							bls		CheckYPos?						; if less than, check y
							rts										; otherwise exit
CheckYPos?					lda		Bot.Ypos,u						; get y pos of bot
							suba	BulletMan.Ypos					; get y pos of bullet
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; compare to collision size
							bls		Hit?							; if less, score a hit
							rts										; if no, exit
Hit?						inc		Bot.Dying,u						; set dying indicator
							lda		#SetDyingBotCounter				; load and set
							sta		Bot.DeathCountDown,u			; dying counter
							bsr		TurnOnDyingBotSound
							bsr		ProcessKill						; add to score
							rts
							
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot has been shot
; Bot record in u
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotBotBulletCollision		lda     BulletBot.Active				; get bullet active
							bne		CheckShooting?					; if not active, exit
							rts
CheckShooting?				lda		Bot.Shooting,u					; check if curreny bot is shooting
							beq		BotDying?						; if shooting, exit
							rts
BotDying?					lda		Bot.Dying,u						; is bot dying
							beq		BotActive?						; if yes, exit 
							rts
BotActive?					lda		Bot.Active,u					; is bot active
							bne		CheckXPos?						; if no, exit
							rts
CheckXPos?					lda		Bot.Xpos,u						; get x pos of bot
							suba	BulletBot.Xpos					; subtract x pos of bullet
							bsr		AbsoluteValue					
							cmpa	#ObjXCollision					; compare to collision size
							bls		CheckYPos?						; if less than, check y
							rts										; otherwise exit
CheckYPos?					lda		Bot.Ypos,u						; get y pos of bot
							suba	BulletBot.Ypos					; get y pos of bullet
							bsr		AbsoluteValue
							cmpa	#ObjYCollision					; compare to collision size
							bls		Hit?							; if less, score a hit
							rts										; if no, exit
Hit?						inc		Bot.Dying,u						; set dying indicator
							lda		#SetDyingBotCounter				; load and set
							sta		Bot.DeathCountDown,u			; dying counter
							bsr		TurnOnDyingBotSound
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if the bots will shoot
; 
; Uses: a, u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotsShoot					lda		BulletBot.Active				; Is bullet already
							beq		CheckBot?						; used
							rts
CheckBot?					ldu		#Bot0							; check each bot
							bsr		BotShoot
							ldu		#Bot1
							bsr		BotShoot
							ldu		#Bot2
							bsr		BotShoot
							ldu		#Bot3
							bsr		BotShoot
							rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if a bot will shoot
; Bot record in u
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotShoot					lda		Bot.Active,u					; Is the bot active
							bne		CheckLeft?
							rts
CheckLeft?					ldb		Bot.Direction,u					; Get direction of travel
							cmpb	#ObjMoveLeft					; Is it moving left
							bne		CheckRight?						; If not got check right
							lda		ManYpos							; get y position of man
							suba	Bot.Ypos,u
							bsr		AbsoluteValue					
							cmpa	#ObjYShoot							; compare to collision size
							bls		CheckLeftDirection?				; yes, check x direction
							rts
CheckLeftDirection?			lda		ManXpos							; get x position of man
							cmpa	Bot.Xpos,u						; compare with the bot position
							blo		BotRequestBullet				; if man to the left, shoot
							lda		Bot.Twoheaded,u					; man to the right, is the bot two faced?
							beq		CheckRight?						; no, go check right
							ldb		#ObjMoveRight					; set request bullet move to the right
							bra		BotRequestBullet				; shoot
CheckRight?					cmpb	#ObjMoveRight					; is bot moving right
							bne		CheckUp?						; no, check up
							lda		ManYpos							; get y position of man
							suba	Bot.Ypos,u
							bsr		AbsoluteValue					
							cmpa	#ObjYShoot							; compare to collision size
							bls		CheckRightDirection?			; yes, check x direction
							rts
CheckRightDirection?		lda		ManXpos							; get x position of man
							cmpa	Bot.Xpos,u						; compare with the bot position
							bhi		BotRequestBullet				; if man to the right shoot			
							lda		Bot.Twoheaded,u					; Is bot two faced?
							beq		CheckUp?						; No, check up
							ldb		#ObjMoveLeft					; set bullet to move left
							bra		BotRequestBullet				; shoot
CheckUp?					cmpb	#ObjMoveUp						; Is bot moving up
							bne		CheckDown?						; No, check down
							lda		ManXpos							; Get x position of man
							suba	Bot.Xpos,u
							bsr		AbsoluteValue					
							cmpa	#ObjXShoot							; compare to collision size
							bls		CheckUpDirection?				; no, check up
							rts
CheckUpDirection?			lda		ManYpos							; get y position of man 
							cmpa	Bot.Ypos,u						; is it the same as the bot
							blo		BotRequestBullet				; If up from bot, shoot
							lda		Bot.Twoheaded,u					; Is bot two faced
							beq		CheckDown?						; No, check down
							ldb		#ObjMoveDown					; Set bullet to movce down
							bra		BotRequestBullet				; shoot
							rts
CheckDown?					cmpb	#ObjMoveDown					; Is bot moving down
							bne		Exit?							; no, exit sub
							lda		ManXpos							; get man x position
							suba	Bot.Xpos,u
							bsr		AbsoluteValue					
							cmpa	#ObjXShoot						; compare to collision size
							bls		CheckDownDirection?				; If yes, check y direction
							rts										; Exit
CheckDownDirection?			lda		ManYpos							; get man y position
							cmpa	Bot.Ypos,u						; compare with bot
							bhi		BotRequestBullet				; If it is down from bot, shoot
							lda		Bot.Twoheaded,u					; Is two faced?
							beq		Exit?							; No, exit
							ldb		#ObjMoveUp						; Set bullet to move up
							bra		BotRequestBullet				; shoot
Exit?						rts							

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display bots left to kill
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayBotsToKill		ldd		#ScoreLine							; set line location
						std		NumberLoc
						lda		#$F0								; set color
						sta		NumberColor
						lda		#$0C								; set location
						ldb		BotsToKill
						andb	#$0F								; set to one nibble
						bsr		DrawNumber
						rts
