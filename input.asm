;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Input Data
; 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
KeyDelay				rmb		1
LastKey					rmb		1
LastButton				rmb		1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Get Input
; 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetInput				jmp		GetKeyPress

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Detects a monitored key press
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetKeyPress				lda 	#$BF								; Set up to look for 
						sta 	$FF02								; right arrow
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						bne		left?								; not right arrow, check for left arrow
						lda		#ObjMoveRight
						sta		ManRequestMoveDirection
						bra		Space?
left?					lda 	#$DF								; Set up to look for left arrow
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						bne		up?									; no left arrow look for up
						lda		#ObjMoveLeft
						sta		ManRequestMoveDirection
						bra		Space?
up?						lda 	#$F7								; Set up to look for up arrow
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						beq		doup?								; no up arrow look for alt
						cmpa	#$3F
						bne		down?								; no up arrow look for down
doup?					lda		#ObjMoveUp
						sta		ManRequestMoveDirection
						bra		Space?
down?					lda 	#$EF								; Set up to look for down arrow
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						beq		dodown?								; no down arrow look for a
						cmpa	#$3F
						bne		NoPress?
dodown?					lda		#ObjMoveDown
						sta		ManRequestMoveDirection
						bra		Space?
NoPress?				clr		ManRequestMoveDirection
Space?					lda 	#$7F								; Set up to look for space
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						bne		Exit?
						lda		#$01
						sta		ManRequestShoot
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reads the joystick
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetJoystick				jsr		[$A00A]						; Call ROM routine (I suck)
IsLeft?					lda		$015C						; check for left?
						cmpa	#$0A
						bhi		IsRight?
						lda		#ObjMoveLeft
						sta		ManRequestMoveDirection
						bra		CheckButton?
IsRight?				lda		$015C						; check for right
						cmpa	#$35
						blo		IsUp?
						lda		#ObjMoveRight
						sta		ManRequestMoveDirection
						bra		CheckButton?
IsUp?					lda		$015D						; check for up
						cmpa	#$0A		
						bhi		IsDown?
						lda		#ObjMoveUp
						sta		ManRequestMoveDirection
						bra		CheckButton?
IsDown?					lda		$015D						; check for down
						cmpa	#$35
						blo		IsNone?
						lda		#ObjMoveDown
						sta		ManRequestMoveDirection
						bra		CheckButton?
IsNone?					clr		ManRequestMoveDirection
CheckButton?			lda		$FF00						; check for button
						anda 	#$03						; keep joystick buttons
						eora	#$03	
						beq		Exit?
						lda		#$01
						sta		ManRequestShoot
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reads the space or the button
; Uses: a
; returns in a: 0 nothing, 1 space, 2 button
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetSpaceOrButton		lda 	#$FC						; Set up to look for 1
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Two?
						clra
						sta		StartingLevel				; set start level 1
						ldd		#Maze4
						std		StartingMaze
						ldu		#AmmoPickupSound			; get sound data
						bsr		PlaySound
						bra		Exit?
Two?					lda 	#$FB						; Set up to look for 2
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Three?
						lda		#$05						; set start level 6
						sta		StartingLevel
						ldd		#Maze1
						std		StartingMaze
						ldu		#BotDyingSound				; get sound data
						bsr		PlaySound
						bra		Exit?
Three?					lda 	#$F7						; Set up to look for 3
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Four?
						lda		#$10						; set start level 11
						sta		StartingLevel
						ldd		#Maze2
						std		StartingMaze
						ldu		#ManDyingSound				; get sound data
						bsr		PlaySound
						bra		Exit?
Four?					lda 	#$EF						; Set up to look for 4
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Five?
						lda		#$15						; set start level 16
						sta		StartingLevel
						ldd		#Maze3
						std		StartingMaze
						ldu		#BotSound					; get sound data
						bsr		PlaySound
						bra		Exit?
Five?					lda 	#$DF						; Set up to look for 5
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Six?
						clra
						inca	
						sta		ForceInvisible
						ldu		#TrapDoorSound				; get sound data
						bsr		PlaySound
						bra		Exit?
Six?					lda 	#$BF						; Set up to look for 6
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Seven?
						clra
						sta		ForceInvisible
						ldu		#ShootSound					; get sound data
						bsr		PlaySound
						bra		Exit?
Seven?					lda 	#$7F						; Set up to look for 7
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$6F
						bne		Space?
						clra
						sta		ForceInvisible
						ldu		#ShootSound					; get sound data
						bsr		PlaySound
						bra		Exit?
Space?					lda 	#$7F						; Set up to look for space
						sta 	$FF02
						lda 	$FF00
						anda	#$7F
						cmpa	#$77
						bne		CheckButton?
						lda		#$01
						rts
CheckButton?			lda		$FF00								; check for button
						anda 	#$03								; keep joystick buttons
						eora	#$03	
						beq		Exit?
						lda		#$02
						rts
Exit?					clra
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Gets a key for high score entry
; Uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetNameKey				tst		KeyDelay
						beq		Right?
						dec		KeyDelay
Right?					bsr		GetInput
						lda		ManRequestMoveDirection
						cmpa	#ObjMoveRight
						bne		left?								; not right arrow, check for left arrow
						cmpa	LastKey
						bne		SetRight?
						tst		KeyDelay
						beq		SetRight?
						clr		ManRequestMoveDirection
						rts
SetRight?				sta		LastKey
						lda		#$14
						sta		KeyDelay
						rts
left?					cmpa	#ObjMoveLeft
						bne		up?									; no left arrow look for up
						cmpa	LastKey
						bne		SetLeft?
						tst		KeyDelay
						beq		SetLeft?
						clr		ManRequestMoveDirection
						rts
SetLeft?				sta		LastKey
						lda		#$14
						sta		KeyDelay
						rts
up?						cmpa	#ObjMoveUp
						bne		down?									; no left arrow look for up
						cmpa	LastKey
						bne		SetUp?
						tst		KeyDelay
						beq		SetLeft?
						clr		ManRequestMoveDirection
						rts
SetUp?					sta		LastKey
						lda		#$14
						sta		KeyDelay
						rts
down?					cmpa	#ObjMoveDown
						bne		None?									; no left arrow look for up
						cmpa	LastKey
						bne		SetDown?
						tst		KeyDelay
						beq		SetUp?
						clr		ManRequestMoveDirection
						rts
SetDown?				sta		LastKey
						lda		#$14
						sta		KeyDelay
						rts
None?					clra	
						sta		ManRequestMoveDirection
						sta		LastKey
Button?					lda		ManRequestShoot
						cmpa	LastButton
						beq		Exit?
						sta		LastButton
						rts
Exit?					clr		ManRequestShoot
						rts
