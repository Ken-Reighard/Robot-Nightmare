						setdp	$26
						org		$2700 
Start					;jsr		$E5FA					; Palette RGB for dev only
						lda		#$26
						tfr		a,dp
						lds     #StackTop	
						bsr		ClearScreens
						bsr		IrqSetup				
						bsr		SetUpGraphicMode		
						bsr		SetupSound
						bsr		ReadScores						
						clr		WorkNumber				; start on page 0						
						bsr		TitleScreen
						bsr		NewGame
MainLoop				ldd		#Screen1Loc				
						tst		WorkNumber				
						beq		SetWorkPage				
						ldd		#Screen2Loc				
SetWorkPage				std		WorkScreen	
						bsr		DrawDoors
						bsr		EraseAmmoBox
						bsr		DrawAmmoBox
						bsr		EraseAndDrawBots		
						bsr		EraseAndDrawBullets
						bsr		EraseMan
						bsr		DrawStartBlockWork
						bsr		DrawTrapDoor
						bsr		DrawMan
						bsr		EraseAndDrawMonsters
						bsr		ProcessGameOver
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
						bsr		GetInput				
						bsr		ManRequestBullet
						bsr		BotsShoot
						bsr		MoveMan
						bsr		MoveBots
						bsr		MoveMonsters
						bsr		MoveBullets
						bsr		ManBulletCollision
						bsr		BotsBulletCollision
						bsr		MonstersBulletCollision
						bsr		ManAmmoBoxCollision
						bsr		BlobCollision
						bsr		SnakeCollision
						bsr		ManTrapDoorCollision
						bsr		ManBotsCollision
						bsr		CheckAddMonsters
						bsr		CheckAddBot
						bsr		CheckAddAmmoBox
WaitForIRQ  			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ				; no when loop
						bsr		HandleSound
						bra		MainLoop				; Main Loop
