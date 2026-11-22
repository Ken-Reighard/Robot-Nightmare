;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Setup for a new game
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
NewGame					clr		WorkNumber				; start on page 0
						clra	
						sta		NumBots
						sta		Score
						sta		Score+1
						sta		Score+2
						sta		GameOver
						sta		NowInvisible
						lda		StartingLevel
						sta		Level
						bsr		IncrementLevel
						lda		#StartingLives
						sta		Lives
						lda		#StartingBulletCount
						sta		BulletCount
						ldd		StartingMaze
						std		CurrentMaze
						bsr		ClearScreens			; Clear screen memory
						bsr		InitMan
						bsr		DropMan
						bsr		NewLevel
						bsr		DisplayBullets
						bsr		DisplayScore
						bsr		DisplayDummyScore
						bsr		DisplayLives
						clr		WorkNumber				; start on page 0
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Setup for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
NewLevel				bsr		InitMan
						bsr		ResetBots
						bsr		ResetMonsters
						bsr		ResetBullets
						bsr		ResetAmmoBox
						bsr		ResetTrapDoor
						bsr		GetNextMaze
						bsr		DrawMaze
Clear?					clra	
						sta		SoundControl
						sta		NumBots
						sta		LevelEnd
						ldd		#AmmoBoxOffTimerSet
						std		AmmoBoxOffTimer
						ldu		#Levels
						lda		Level
						cmpa	#$20
						bls		Level?
						lda		#$20
Level?					tfr		a,b
						anda	#$0F
						lsrb
						lsrb
						lsrb
						lsrb
NextBcd?				beq		GetLevel?
						adda	#$0A
						decb
						bra		NextBcd?
GetLevel?				deca
						leau	a,u
						lda		LevelStruct.NumBots,u
						sta		MaxBots
						lda		LevelStruct.BotsToKill,u
						sta		BotsToKill
						bsr		DisplayBotsToKill
						ldx		#Bots
						ldb		MaxBots
Next?					decb
						beq		GetTwoHeaded?
						leax	sizeof{Bot},x
						bra		Next?
GetTwoHeaded?			lda		LevelStruct.Twoheaded,u
						beq		Track?
MakeBotTwoHeaded?		inc		Bot.Twoheaded,x
						deca	
						beq		Track?
						leax	-sizeof{Bot},x
						bra		MakeBotTwoHeaded?
Track?					ldx		#Bots
						lda		LevelStruct.TrackMan,u
						beq		Exit?
NextChase?				inc		Bot.ChaseMode,x
						deca
						beq		Exit?
						leax	sizeof{Bot},x
						bra		NextChase?
Exit?					bsr		StartTwoBots
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset bots for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetBots				clra
						ldu		#Bots
						ldb		#$04
Next?					sta		Bot.Active,u
						sta		Bot.Facing,u
						sta		Bot.Twoheaded,u
						sta		Bot.Direction,u
						sta		Bot.Dying,u
						sta		Bot.DeathCountDown,u
						sta		Bot.Xpos,u
						sta		Bot.Xpos+1,u
						sta		Bot.Ypos,u
						sta		Bot.Ypos+1,u
						sta		Bot.Erase1,u
						sta		Bot.Erase1+1,u
						sta		Bot.Erase2,u
						sta		Bot.Erase2+1,u
						sta		Bot.DecisionCounter,u
						sta		Bot.ChaseMode,u
						sta		Bot.Shooting,u
						decb
						beq		Done?
						leau	sizeof{Bot},u
						bra		Next?
Done?					sta		BotFrame
						sta		Bot0.TargetXOffset
						sta		Bot3.TargetXOffset
						lda		#$-06
						sta		Bot2.TargetXOffset
						lda		#$06
						sta		Bot1.TargetXOffset
						lda		#InitialNewBotTimer
						sta		NewBotTimer
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set top two bots to enter immediately
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
StartTwoBots			lda		#ObjDraw							; Get value for active
						sta		Bot0.Active							; Set bot active
						sta		Bot1.Active							; Set bot active
						ldd		#ObjEntranceY						; Y location of entrances
						std		Bot0.Ypos							; Store in bot
						std		Bot1.Ypos							; Store in bot
						lda		#objFaceRight						; Left entrance, get face right value
						sta		Bot0.Facing							; set face right
						lda		#objFaceLeft						; Left entrance, get face right value
						sta		Bot1.Facing							; set face right
						ldd		#ObjEntranceLeftX					; Get X value
						std		Bot0.Xpos							; Set X value
						ldd		#ObjEntranceRightX					; Get X value
						std		Bot1.Xpos							; Set X value
						lda		#ObjMoveRight						; get moving indicator for right
						sta		Bot0.Direction		
						lda		#ObjMoveLeft						; get moving indicator for right
						sta		Bot1.Direction		
						clra										; clear
						sta		Bot0.DecisionCounter				; clear the decision counter
						sta		Bot1.DecisionCounter				; clear the decision counter
						sta		Bot0.DeathCountDown
						sta		Bot1.DeathCountDown
						inca
						inca
						sta		NumBots								; save the bot counter
						lda		#NormalNewBotTimer					; Get new bot timer
						sta		NewBotTimer							; Set new bot time
						bsr		TurnOnRobotSound					; set play multi bot sound
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset monsters for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetMonsters			clra
						ldu		#Monsters
						ldb		#$02
Next?					sta		Monster.Active,u
						sta		Monster.Direction,u
						sta		Monster.Xpos,u
						sta		Monster.Xpos+1,u
						sta		Monster.Ypos,u
						sta		Monster.Ypos+1,u
						sta		Monster.Erase1,u
						sta		Monster.Erase1+1,u
						sta		Monster.Erase2,u
						sta		Monster.Erase2+1,u
						sta		Monster.DecisionCounter,u
						decb
						beq		Done?
						leau	sizeof{Monster},u
						bra		Next?
Done?					sta		SnakeFrame
						sta		BlobFrame
						sta		SnakeBitCounter
						rts
						

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset bullets for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetBullets			clra
						ldu		#Bullets
						ldb		#$02
Next?					sta		Bullet.Active,u
						sta		Bullet.Xpos,u
						sta		Bullet.Xpos+1,u
						sta		Bullet.Ypos,u
						sta		Bullet.Ypos+1,u
						sta		Bullet.Erase1,u
						sta		Bullet.Erase1+1,u
						sta		Bullet.Erase2,u
						sta		Bullet.Erase2+1,u
						sta		Bullet.CurrentMoveDirection,u
						decb
						beq		Done?
						leau	sizeof{Bullet},u
						bra		Next?
Done?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset ammo box for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetAmmoBox			clra
						sta		AmmoBoxActive
						sta		AmmoBoxErase1
						sta		AmmoBoxErase1+1
						sta		AmmoBoxErase2
						sta		AmmoBoxErase2+1
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset trap door for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetTrapDoor			lda		#TrapDoorXposSet
						sta		TrapDoorXpos
						lda		#TrapDoorYposSet
						sta		TrapDoorYpos
						clra
						sta		TrapDoorErase1
						sta		TrapDoorErase1+1
						sta		TrapDoorErase2
						sta		TrapDoorErase2+1
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Initialize man for a new level
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
InitMan					clra
						clrb
						std		ManErase1
						std		ManErase2
						; fallthrough
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Reset man after a death
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ResetMan				lda		#1
						sta		ManActive   			; show object in use.
						sta		ManStarting   			; show object in use.
						sta		ManFacing
						ldd		#ManXStart				; Initial Position
						std		ManXpos					; Set X		
						ldd		#ManYStart				; Initial Position
						std		ManYpos					; Set Y
						clra
						sta		ManFrame				; Set Frame
						sta		ManCurrentMoveDirection
						sta		ManRequestMoveDirection
						sta		ManDead
						sta		SnakeBitCounter
						sta		CloseManExitFlag
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Handle when a bot is killed
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ProcessKill				tst		LevelEnd				; Is level already over?
						beq		Score?					; if no, handle score
						rts
Score?					bsr		ScoreKill				; Add to score
						lda		BotsToKill				; Get bots to kill for level
						deca							; subtract from bots to kill
						sta		BotsToKill				
						pshs	cc						; save condition code
						bsr		DisplayBotsToKill
						puls	cc						; restore condition code
						bne		Exit?
						inc		LevelEnd				; set end of level
						bsr		TurnOnTrapDoorSound
Exit?					rts	
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Handle when game is over
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ProcessGameOver			tst		GameOver
						bne		Next?
						rts
Next?					lda		BotFrame
						bita	#$80
						beq		Red?
						lda		#$A0
						bra		SetColor?
Red?					lda		#$B0
SetColor?				sta		LetterColor
						ldu		#GameOverText
						ldd		#GameOverLocation
						bsr		DrawTextWorkScreen
						lda		IgnoreInputCount
						beq		GetInput?
						deca	
						sta		IgnoreInputCount
						rts
GetInput?				bsr		GetSpaceOrButton
						bne		Title?
						rts
Title?					bsr		CheckHighScores
						bsr		Title3
						bra		NewGame
