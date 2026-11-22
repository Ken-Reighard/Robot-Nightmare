;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Score Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ScoreLength				equ		ScoreEnd-Score				
EnterNameLoc			equ		($4C*BytesPerLine)+$07
NameTextLocation1		equ		($0D*BytesPerLine)+$09
NameTextLocation2		equ		($14*BytesPerLine)+$0A
NameTextLocation3		equ		($26*BytesPerLine)+$05
NameTextLocation4		equ		($2C*BytesPerLine)+$08

NameText1				fcn 	"ENTER"
NameText2				fcn 	"NAME"
NameText3				fcn 	"SHOOT TO"
NameText4				fcn 	"SUBMIT"

Marker					fcc		"RN"						; marker for disk read
HighScore1				fcb		$00,$00,$00					; Top score
HighScore2				fcb		$00,$00,$00					; 2nd place
HighScore3				fcb		$00,$00,$00					; 3rd place
HighScoreName1			fcn		"      "					; Top name
HighScoreName2			fcn		"      "					; 2nd name
HighScoreName3			fcn		"      "					; 3rd name
NameEnter				fcn		"A"							; Name entry area
						fcn		"A"
						fcn		"A"
						fcn		"A"
						fcn		"A"
						fcn		"A"
NameEntered				rmb		6							; Name entered moved from above without nulls

CurrentLetterAddress	rmb		2
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display the score
; 
; Uses: a,b,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayScore			ldd		#ScoreLine						; Get score line
						std		NumberLoc						; Set as number location
						lda		#$C0							; color white
						sta		NumberColor						; set color 
StartScoreDraw			lda		#ScoreLength					; get the score length
						sta		TempByte1						; save the counter here
						clra									; a is the digit position
						ldy		#Score							; set address to BCD score
NextByte?				ldb		,y								; get the first 2 BCD digits
						lsrb									; divide by 16
						lsrb									; for the MSD
						lsrb
						lsrb
						pshs	a,b,y							; save a,b,y
						bsr		DrawNumber						; draw that digit
						puls	a,b,y							; restore a,b,y
						inca									; move to next position for digit
						ldb		,y+								; get the 2 digits again, then incremnt the pointer
						andb	#$0F							; get the LSD
						pshs	a,b,y							; save a,b,y
						bsr		DrawNumber						; draw that digit
						puls	a,b,y							; restore a,b,y
						inca									; move to next position for digit
						dec		TempByte1						; decrement the counter
						bne		NextByte?						; if not done loop again
						rts										

DisplayHighScore1		lda		#$80
						sta		NumberColor
						ldd		#ScoreLine						; Get score line
						std		NumberLoc						; Set as number location
						bra		StartScoreDraw
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display the dummy score
; 
; Uses: a,b,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayDummyScore		lda		#$C0							; color white
						sta		NumberColor						; set color 
						lda		#$06
						clrb
						bsr		DrawNumber
						lda		#$07
						clrb
						bsr		DrawNumber
						rts										

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Add to the score for a bot kill
; 
; Uses: a,b,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ScoreKill				lda		#$01							; set score multiplier to one
						ldb		MaxBots							; get max bots on screen
						subb	NumBots							; subtract the number of bots on screen
Next?					beq		CheckMan?						; if zero, b has the score
						lsla									; multiply by 2
						decb									; loop counter
						bra		Next?							; loop again
CheckMan?				cmpa	#$08							; If it was a green bot
						bne		SetScore?
						ldb		Lives							; add a life if not already 
						cmpb	#$09							; 9
						beq		SetScore?
						incb
						stb		Lives
						pshs	a
						bsr		DisplayLives
						puls	a
SetScore?				ldx		#ScoreEnd-1						; get end of score
						adda	,x								; add the score 
						daa										; adjust for BCD
						sta		,x								; store the score
						lda		#$00							; clear the add
						adca	-1,x							; add with carry
						daa										; adjust for BCD
						sta		-1,x							; store the score
						lda		#$00							; clear the add
						adca	-2,x							; add with carry
						daa										; adjust for BCD
						sta		-2,x							; store the score
						bsr		DisplayScore
						rts
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Add to the score for a level exit
; 
; Uses: a,b,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ScoreLevel				lda		Level
						sta		TempWord1
						bra		SetScore?

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Check if the score makes the board
; 
; Uses: a,b,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckHighScores			ldy		#HighScore1						; check score 1
						bsr		CompareScore
						tsta
						beq		Score2?
						ldb		#$02							; update scores
						bsr		MoveDownScores
						bsr		CopyScore
						bsr		GetLetter
						ldy		#HighScoreName1
						bsr		CopyName
						bsr		WriteScores
						rts
Score2?					ldy		#HighScore2						; check score 2
						bsr		CompareScore
						tsta
						beq		Score3?
						ldb		#$01
						bsr		MoveDownScores					; updated scores
						bsr		CopyScore
						bsr		GetLetter
						ldy		#HighScoreName2
						bsr		CopyName
						bsr		WriteScores
						rts
Score3?					ldy		#HighScore3						; check score 3
						bsr		CompareScore
						tsta
						beq		Exit?
						bsr		CopyScore						; update score
						bsr		GetLetter
						ldy		#HighScoreName3
						bsr		CopyName
						bsr		WriteScores
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Compare scores
; y score to compare to
; returns in a: 1 if higher, 0 if not
; Uses: a,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CompareScore			pshs	y								; save y
						ldb		#ScoreLength-1					; counter
						ldx		#Score							; get score
Next?					lda		,x+								; get first byte of score
						cmpa	,y+								; compare to first byte of high score
						blo		Smaller?						; if it's lower, whole score is lower
						bhi		Bigger?
						decb									; dec counter
						bne		Next?							; if not zero, loop again
						lda		,x								; get last high score byte
						cmpa	,y								; get lasy score byte
						bls		Smaller?						; if it's less than or same, score is lower
Bigger?					clra									; set a to one
						inca
						bra		Exit?							; exit
Smaller?				clra									; set a to zero
Exit?					puls	y								; restore y
						rts	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Copy scores
; y contains place to copy score to
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CopyScore				ldb		#ScoreLength					; get counter
						ldx		#Score							; get score address
Copy?					lda		,x+								; get byte of score
						sta		,y+								; write byte of score
						decb									; dec counter
						bne		Copy?							; if not done, loop again
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Copy name
; y contains place to copy name to
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CopyName				ldb		#$06							; get counter
						ldx		#NameEntered					; get name to copy
Copy?					lda		,x+								; copy byte
						sta		,y+								; write byte
						decb									; dec counter
						bne		Copy?							; if not done, loop again
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Move scores and names down the list
; b contains the number to move down
; Uses: a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MoveDownScores			pshs	b								; save b for name portion
						ldx		#HighScore3						; set to last hogh score
Next?					lda		-3,x							; get first byte of previous score
						sta		,x								; write first byte of current score
						lda		-2,x							; get second byte of previous score
						sta		1,x								; write second byte of current score
						lda		-1,x							; get third byte of previous score
						sta		2,x								; write third byte of current score
						decb									; dec counter
						beq		Names?							; if zero, done with scores
						leax	-3,x							; go to previous score
						bra		Next?							; loop again
Names?					puls	b								; restore y for names
						ldx		#HighScoreName3					; set to last name
Next2?					lda		-7,x							; get 1st byte of previous name
						sta		,x								; write 1st byte of current name
						lda		-6,x							; get 2nd byte of previous name
						sta		1,x								; write 2nd byte of current name
						lda		-5,x							; get 3rd byte of previous name
						sta		2,x								; write 3rd byte of current name
						lda		-4,x							; get 4th byte of previous name
						sta		3,x								; write 4th byte of current name
						lda		-3,x							; get 5th byte of previous name
						sta		4,x								; write 5th byte of current name
						lda		-2,x							; get 6th byte of previous name
						sta		5,x								; write 6th byte of current name
						decb									; dec counter
						beq		Exit?							; if zero done
						leax	-7,x							; get previous name
						bra		Next2?							; loop again
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Get the letters for the name
; 
; Uses: a,b,x,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetLetter				bsr		ClearScreens
						clr		ManRequestShoot
						lda		#IgnoreInputCountSet			; time to not allow name to be submitted
						sta		TempByte2					
						ldd		#BorderMaze						
						std		CurrentMaze
						ldd		#BorderMazeSize
						std 	CurrentMazeSize
						bsr		DrawMazeNoEnt
						clr		LastButton						; set last button for input routine
						inc		LastButton			
						ldu		#NameEnter						; set to name enter area
Loop?					stu		CurrentLetterAddress						; save curreny entering letter
						ldd		#Screen1Loc						; get page
						tst		WorkNumber				
						beq		SetWorkPage?				
						ldd		#Screen2Loc				
SetWorkPage?			std		WorkScreen
						pshs	u								; save current letter
						lda		TempByte1						; counter for text color
						inca									; for high scores
						sta		TempByte1
						anda	#$08							
						beq		Red?
						lda		#$A0
						bra		SetColor?
Red?					lda		#$B0
SetColor?				sta		LetterColor
						ldu		#NameText1						; Display text
						ldd		#NameTextLocation1
						bsr		DrawTextWorkScreen
						ldu		#NameText2
						ldd		#NameTextLocation2
						bsr		DrawTextWorkScreen
						lda		#$D0
						sta		LetterColor
						ldu		#NameText3						; Display text
						ldd		#NameTextLocation3
						bsr		DrawTextWorkScreen
						ldu		#NameText4
						ldd		#NameTextLocation4
						bsr		DrawTextWorkScreen
						ldu		#NameEnter
						ldd		#EnterNameLoc
NextLetter?				pshs	a
						cmpu	CurrentLetterAddress						; set color based on editing letter or not
						beq		H1?
						lda		#$D0
						bra		Loc1?
H1?						lda		#$B0
Loc1?					sta		LetterColor
						puls	a
						pshs	a,b,u
						bsr		UnderlineTextWorkScreen
						puls	a,b,u
						pshs	a,b,u
						pshs	a
						lda		,u
						cmpa	#$20							; if space
						bne		Draw?							; no, draw letter
						puls	a
						bsr		EraseTextWorkScreen				; erase 
						bra		AfterDraw?
Draw?					puls	a
						bsr		DrawTextWorkScreen				; draw letter
AfterDraw?				puls	a,b,u
						cmpd	#EnterNameLoc+15				; if all letters drawn, go to entry
						beq		GetLetter?						
						addd	#$03							; move to next letter
						leau	2,u								; go to next entered letter data
						bra		NextLetter?
GetLetter?				puls	u
						pshs	u
						bsr		GetNameKey						; get input
						puls	u
						lda		ManRequestMoveDirection			; get input result as direction
Down?					cmpa	#ObjMoveDown					; if down
						bne		Up?					
						lda		,u								; get current letter
						cmpa	#$20							; is it a space
						bne		CheckDownTop?					; if not, go to next letter
						lda		#$41							; go to "A"
						bra		SetLetter?						; set the letter
CheckDownTop?			inca									; go to next letter
						cmpa	#$5B							; is it past "Z"
						blo		SetLetter?						; no, set the letter
						lda		#$20							; go to space
						bra		SetLetter?						; set the letter
Up?						cmpa	#ObjMoveUp						; if up
						bne		Right?							
						lda		,u								; get letter
						cmpa	#$20							; is it a space
						bne		CheckUpBottom?					; no, go to previous letter
						lda		#$5A							; set to "Z"
						bra		SetLetter?						; set the letter
CheckUpBottom?			deca									; go to previous letter
						cmpa	#$41							; is it "A"
						bhs		SetLetter?						; "A" or after, set letter
						lda		#$20							; set to space
						bra		SetLetter?						; set the letter
Right?					cmpa	#ObjMoveRight					; if right
						bne		Left?						
						cmpu	#NameEnter+10					; if at the end
						beq		Button?							; just check form button/space
						leau	2,u								; go to next letter
						bra		Button?							; check button space
Left?					cmpa	#ObjMoveLeft					; if left
						bne		Button?
						cmpu	#NameEnter						; if at first letter
						beq		Button?							; just check form button/space
						leau	-2,u							; go to previous letter
Button?					lda		TempByte2						; check no button timer
						beq		Shoot?							; if zero, ignore
						deca									; decrement 
						sta		TempByte2						; save
						bra		Work?							; skip button/space processing
Shoot?					tst		ManRequestShoot					; was the button/space pressed
						beq		Work?
						ldx		#NameEnter						; copy ented name to
						ldy		#NameEntered					; one contiguous block 
						ldb		#$06
NextCopyLetter?			lda		,x++
						sta		,y+
						decb
						bne		NextCopyLetter?					
						rts
SetLetter?				sta		,u								; set the new letter
Work?					lda		WorkNumber						; get the currect work screen (0 or 1)
						inca									; make it 1 or 2 for switch the screen
						sta		SwitchScreen					; and tell int top switch
						deca									; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ?  			lda     SwitchScreen					; did screen flip
						bne     WaitForIRQ?						; no when loop
						bsr		Random
						bra		Loop?

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Read scores from disk
;
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ReadScores				ldy		$C006					; get address of table
						lda		#$02
						sta		,y						; read
						clra
						sta		1,y						; drive 0
						lda		#$11				
						sta		2,y						; track 17
						lda		#$12
						sta		3,y						; sector 18
						ldd		#Buffer
						std		4,y						; buffer address
						pshs	a,cc,dp
						clra
						tfr		a,dp
						jsr		[$C004]					; read
						puls	a,cc,dp
						ldd		Buffer
						cmpd	#$524E
						bne 	Exit?
						ldy		#Marker
						ldx		#Buffer
						ldb		#$20
Next?					lda		,x+
						sta		,y+
						decb
						bne		Next?
Exit?					clr		$FF40					; stop motor
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write scores to disk
;
; Uses: a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
WriteScores				ldy		#Buffer
						ldx		#Marker
						ldb		#$20
Next?					lda		,x+
						sta		,y+
						decb
						bne		Next?
						ldy		$C006					; get address of table
						lda		#$03
						sta		,y						; write
						clra
						sta		1,y						; drive 0
						lda		#$11				
						sta		2,y						; track 17
						lda		#$12
						sta		3,y						; sector 18
						ldd		#Buffer
						std		4,y						; buffer address
						pshs	a,cc,dp
						clra
						tfr		a,dp
						jsr		[$C004]					; write
						puls	a,cc,dp
Exit?					clr		$FF40					; turn off motor
						rts
	
Buffer					rmb		256						; disk buffer

