TitleText2Location		equ		($1E*BytesPerLine)+$03
TitleText3Location		equ		($40*BytesPerLine)+$0D
TitleText4Location		equ		($46*BytesPerLine)+$0B
TitleText5Location		equ		($4C*BytesPerLine)+$04
RobotTextLocation		equ		($07*BytesPerLine)+$06
XtraTextLocation		equ		($0D*BytesPerLine)+$05
SnakeTextLocation		equ		($17*BytesPerLine)+$06
ParaTextLocation		equ		($1D*BytesPerLine)+$06
BlobTextLocation		equ		($29*BytesPerLine)+$06
StealsTextLocation		equ		($2F*BytesPerLine)+$06
AmmoBoxTextLocation		equ		($3D*BytesPerLine)+$06
TrapDoorTextLocation	equ		($4D*BytesPerLine)+$06
HighScoreNameLocation1	equ		($1E*BytesPerLine)+$08
HighScoreNameLocation2	equ		($35*BytesPerLine)+$08
HighScoreNameLocation3	equ		($4C*BytesPerLine)+$08
TopTextLocation			equ		($07*BytesPerLine)+$0A
TopText2Location		equ		($0D*BytesPerLine)+$07

TitleScoreLine			equ		$07*BytesPerLine
HighScoreLine1			equ		$17*BytesPerLine
HighScoreLine2			equ		$2E*BytesPerLine
HighScoreLine3			equ		$45*BytesPerLine
HighScorePosition		equ		$04

TitleText2				fcn		"NIGHTMARE"
TitleText3				fcn		"BY"
TitleText4				fcn		"KEN"
TitleText5				fcn		"REIGHARD"

RobotText				fcn		"ROBOT"
XtraText				fcn		"AND XTRA"
SnakeText1				fcn		"SNAKE"
ParaText				fcn		"PARALYZE"
BlobText1				fcn		"BLOB"
StealsText				fcn		"STEALS"
AmmoBoxText1			fcn		"AMMO BOX"
TrapDoorText1			fcn		"EXIT LVL"
TopText					fcn		"HIGH"
TopText2				fcn		"SCORES"

IgnoreInputCount		rmb		1
IgnoreInputCountSet		equ		$40

Title2Current			rmb		2
TitleColorCount			rmb		1
TitleTimer				rmb		2
TitleTimerSet			equ		$028F


TitleScreen				lda		#IgnoreInputCountSet
						sta		IgnoreInputCount
						ldd		#TitleTimerSet
						std		TitleTimer	
						bsr		ClearScreens
						ldd		#BorderMaze
						std		CurrentMaze
						ldd		#BorderMazeSize
						std 	CurrentMazeSize
						bsr		DrawMazeNoEnt
						ldd		#TitleMaze
						std		CurrentMaze
						ldd		#TitleMazeSize
						std 	CurrentMazeSize
						bsr		DrawMazeNoEnt
						ldx		#Screen1Loc
						stx		WorkScreen
						lda		#$D0
						sta		LetterColor
						ldu		#TitleText3
						ldd		#TitleText3Location
						bsr		DrawTextWorkScreen
						ldu		#TitleText4
						ldd		#TitleText4Location
						bsr		DrawTextWorkScreen
						ldu		#TitleText5
						ldd		#TitleText5Location
						bsr		DrawTextWorkScreen
						ldx		#Screen2Loc
						stx		WorkScreen
						lda		#$D0
						sta		LetterColor
						ldu		#TitleText3
						ldd		#TitleText3Location
						bsr		DrawTextWorkScreen
						ldu		#TitleText4
						ldd		#TitleText4Location
						bsr		DrawTextWorkScreen
						ldu		#TitleText5
						ldd		#TitleText5Location
						bsr		DrawTextWorkScreen
						ldd		#TitleText2Location
						std		Title2Current
						lda		#$A0
						sta		TitleColorCount
Loop?					ldd		#Screen1Loc				
						tst		WorkNumber				
						beq		SetWorkPage?				
						ldd		#Screen2Loc
SetWorkPage?			std		WorkScreen
						lda		TitleColorCount
						ldx		WorkScreen
						ldd		Title2Current
						leax	d,x
						pshs	x
						leax	-$20,x
						ldb		#$1B
						lda		#$80
C1?						sta		,x
						leax	1,x
						decb
						bne		C1?
						puls	x
						lda		TitleColorCount
SetColor?				sta		LetterColor
						ldu		#TitleText2
						ldd		Title2Current
						ldu		#TitleText2
						bsr		DrawTextWorkScreen
						ldd		Title2Current
						tst		WorkNumber
						beq		NoAdd?
						addd	#BytesPerLine    
NoAdd?					std		Title2Current
						cmpd	#TitleText2Location+(BytesPerLine*$14)
						bne		Work?
						ldd		#TitleText2Location
						std		Title2Current
						lda		TitleColorCount
						eora	#$10
						sta		TitleColorCount
Work?					lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ?  			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ?				; no when loop
						bsr		Random
						ldx		TitleTimer
						leax	-1,x
						stx		TitleTimer
						beq		Title2
						lda		IgnoreInputCount
						beq		GetInput?
						deca	
						sta		IgnoreInputCount
						bra		Loop?
GetInput?				bsr		GetSpaceOrButton
						beq		Loop?
						bra		CheckButtom


Title2					lda		#IgnoreInputCountSet
						sta		IgnoreInputCount
						ldd		#TitleTimerSet
						std		TitleTimer	
						bsr		ClearScreens
						bsr		ClearScreens
						ldd		#BorderMaze
						std		CurrentMaze
						ldd		#BorderMazeSize
						std 	CurrentMazeSize
						bsr		DrawMazeNoEnt
						bsr		InitMan
						bsr		ResetBots
						bsr		ResetMonsters
						bsr		ResetAmmoBox
						clr		ManRequestShoot
						lda		#ObjMoveLeft
						sta		ManCurrentMoveDirection
						clr		ManFacing
						inc		ManFacing
						lda		#$08
						sta		TempByte2
						ldd		#$3900
						std		ManXpos
						ldd		#$0E00
						std		ManYpos
						clr		Bot0.Active
						inc		Bot0.Active
						clr		BotFrame
						ldd		#$0700
						std		Bot0.Xpos
						ldd		#$0A00
						std		Bot0.Ypos
						lda		#$01
						sta		NumBots
						lda		#$01
						sta		MaxBots
						clr		Snake.Active
						inc		Snake.Active
						ldd		#$0700
						std		Snake.Xpos
						ldd		#$1C00
						std		Snake.Ypos
						clr		Blob.Active
						inc		Blob.Active
						ldd		#$0700
						std		Blob.Xpos
						ldd		#$2E00
						std		Blob.Ypos
						clr		AmmoBoxActive
						inc		AmmoBoxActive
						ldd		#$0700
						std		AmmoBoxXpos
						ldd		#$3E00
						std		AmmoBoxYpos
						lda		#$07
						sta		TrapDoorXpos
						lda		#$4E
						sta		TrapDoorYpos
						clr		LevelEnd
						inc		LevelEnd
						lda		#$3F
						sta		TempByte3
						ldx		#Screen1Loc
						stx		WorkScreen
						ldd		#TitleScoreLine
						std		NumberLoc
						lda		#$C0							; color white
						sta		NumberColor						; set color 
						lda		#$C0
						sta		LetterColor
						ldu		#RobotText
						ldd		#RobotTextLocation
						bsr		DrawTextWorkScreen
						ldu		#SnakeText1
						ldd		#SnakeTextLocation
						bsr		DrawTextWorkScreen
						ldu		#ParaText
						ldd		#ParaTextLocation
						bsr		DrawTextWorkScreen
						ldu		#BlobText1
						ldd		#BlobTextLocation
						bsr		DrawTextWorkScreen
						ldu		#StealsText
						ldd		#StealsTextLocation
						bsr		DrawTextWorkScreen
						ldu		#AmmoBoxText1
						ldd		#AmmoBoxTextLocation
						bsr		DrawTextWorkScreen
						ldu		#TrapDoorText1
						ldd		#TrapDoorTextLocation
						bsr		DrawTextWorkScreen
						lda		#$0C
						clrb
						bsr		DrawNumber
						lda		#$0D
						clrb
						bsr		DrawNumber
						ldx		#Screen2Loc
						stx		WorkScreen
						lda		#$C0
						sta		LetterColor
						ldu		#RobotText
						ldd		#RobotTextLocation
						bsr		DrawTextWorkScreen
						ldu		#SnakeText1
						ldd		#SnakeTextLocation
						bsr		DrawTextWorkScreen
						ldu		#ParaText
						ldd		#ParaTextLocation
						bsr		DrawTextWorkScreen
						ldu		#BlobText1
						ldd		#BlobTextLocation
						bsr		DrawTextWorkScreen
						ldu		#StealsText
						ldd		#StealsTextLocation
						bsr		DrawTextWorkScreen
						ldu		#AmmoBoxText1
						ldd		#AmmoBoxTextLocation
						bsr		DrawTextWorkScreen
						ldu		#TrapDoorText1
						ldd		#TrapDoorTextLocation
						bsr		DrawTextWorkScreen
						lda		#$0C
						clrb
						bsr		DrawNumber
						lda		#$0D
						clrb
						bsr		DrawNumber
Loop?					ldd		#Screen1Loc				
						tst		WorkNumber				
						beq		SetWorkPage?				
						ldd		#Screen2Loc				
SetWorkPage?			std		WorkScreen
						lda		TempByte3
						deca
						sta		TempByte3
						bne		BotDraw?
						lda		MaxBots
						anda	#$03
						inca	
						sta		MaxBots
						lda		#$3F
						sta		TempByte3
BotDraw?				lda		MaxBots								; Get Max Bots on screen
						suba	NumBots								; subtract number of bots to get index
						ldu		#BotColor							; Get bot color list
						lda		a,u									; get current bot color
						sta		CurrentDefaultBotColor				; store it for later
						lda		BotFrame							; Get bot frame
						adda	#ObjFrameIncrement					; increment bot frame
						sta		BotFrame							; save bot frame
						ldu		#Bot0
						bsr		DrawBot
						bsr		EraseAndDrawMonsters
						bsr		DrawAmmoBox1
						bsr		DrawTrapDoor
						ldb		#$01
						lda		MaxBots
						suba	NumBots
NextDigit?				beq		Digit?
						lslb 
						deca
						bra		NextDigit?
Digit?					lda		#$0B
						stb		TempByte1
						bsr		DrawNumber
						lda		#$C0
						sta		LetterColor
						ldb		TempByte1
						cmpb	#$08
						bne		Erase?
						clr		ManActive
						inc		ManActive
						ldu		#XtraText
						ldd		#XtraTextLocation
						bsr		DrawTextWorkScreen
						bra 	Title?
Erase?					clr		ManActive
						ldu		#XtraText
						ldd		#XtraTextLocation
						bsr		EraseTextWorkScreen
Title?					bsr		EraseMan
						bsr		DrawMan
Work?					lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ?  			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ?				; no when loop
						bsr		Random
						ldx		TitleTimer
						leax	-1,x
						stx		TitleTimer
						beq		Title3
						lda		IgnoreInputCount
						beq		GetInput?
						deca	
						sta		IgnoreInputCount
						bra		Loop?
GetInput?				bsr		GetSpaceOrButton
						beq		Loop?
						bra		CheckButtom

Title3					lda		#IgnoreInputCountSet
						sta		IgnoreInputCount
						ldd		#TitleTimerSet
						std		TitleTimer	
						bsr		ClearScreens
						ldd		#BorderMaze
						std		CurrentMaze
						ldd		#BorderMazeSize
						std 	CurrentMazeSize
						bsr		DrawMazeNoEnt
Loop?					ldd		#Screen1Loc				
						tst		WorkNumber				
						beq		SetWorkPage?				
						ldd		#Screen2Loc				
SetWorkPage?			std		WorkScreen
						lda		#$C0
						sta		TempByte1
						ldd		#HighScoreLine1
						std		NumberLoc
						ldx		#HighScore1
						lda		#HighScorePosition
						sta		TempByte2
						bsr		DrawHighScore
						ldd		#HighScoreLine2
						std		NumberLoc
						ldx		#HighScore2
						lda		#HighScorePosition
						sta		TempByte2
						bsr		DrawHighScore
						ldd		#HighScoreLine3
						std		NumberLoc
						ldx		#HighScore3
						lda		#HighScorePosition
						sta		TempByte2
						bsr		DrawHighScore
						lda		TitleTimer+1
						anda	#$04
						beq		Red?
						lda		#$B0
						bra		Color?
Red?					lda		#$A0
Color?					sta		LetterColor
						ldu		#TopText
						ldd		#TopTextLocation
						bsr		DrawTextWorkScreen
						ldu		#TopText2
						ldd		#TopText2Location
						bsr		DrawTextWorkScreen
						lda		#$90
						sta		LetterColor
						ldu		#HighScoreName1
						ldd		#HighScoreNameLocation1
						bsr		DrawTextWorkScreen
						lda		#$80
						sta		LetterColor
						ldu		#HighScoreName2
						ldd		#HighScoreNameLocation2
						bsr		DrawTextWorkScreen
						lda		#$D0
						sta		LetterColor
						ldu		#HighScoreName3
						ldd		#HighScoreNameLocation3
						bsr		DrawTextWorkScreen
Work?					lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ?  			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ?				; no when loop
						bsr		Random
						ldx		TitleTimer
						leax	-1,x
						stx		TitleTimer
						beq		TitleScreen
						lda		IgnoreInputCount
						beq		GetInput?
						deca	
						sta		IgnoreInputCount
						bra		Loop?
GetInput?				bsr		GetSpaceOrButton
						beq		Loop?
						bra		CheckButtom



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if keyboard or joystick game is selected 
; and modify code
; Type is passed in a: 1 = keyboard, 2 = joystick, 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckButtom				cmpa	#$01				; keyboard?
						bne		Button?				; no, it was the button
						ldd		#GetKeyPress		; get address of GetKeyPress routine
						std		GetInput+1			; set GetInput jump to GetKeyPress
						rts
Button?					ldd		#GetJoystick		; get address of GetJoystick routine
						std		GetInput+1			; set GetInput jump to GetJoystick
						rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draw a high scores 
; Passes position in TempByte2, address of score in x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawHighScore			lda		,x+
						sta		TempByte3
						pshs	x
						bsr		DisplayTwoDigit
						puls	x
						lda		TempByte2
						inca
						inca
						sta		TempByte2
						lda		,x+
						sta		TempByte3
						pshs	x
						bsr		DisplayTwoDigit
						puls	x
						lda		TempByte2
						inca
						inca
						sta		TempByte2
						lda		,x
						sta		TempByte3
						bsr		DisplayTwoDigit
						lda		TempByte2
						inca
						inca
						sta		TempByte2
						lda		#$00
						sta		TempByte3
						bsr		DisplayTwoDigit
						rts
						