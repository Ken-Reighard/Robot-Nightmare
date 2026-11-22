;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Maze Constants
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MazeBlock1				equ		$D5				 
MazeBlock2				equ		$AA
MazeBlockBlank			equ		$80
MazeBlockFlash1			equ		$DF
MazeBlockFlash2			equ		$AF

NowInvisible			rmb		1
ForceInvisible			fcb		0
StartingMaze			fdb		Maze4

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Determine if the location is a wall
; Input: a = x coordinate
;        b = y coordinate
; Returns in d: 1 for true, 0 for false  
; Uses register a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
IsWall					lsra										; Perform hash for x						
						lsrb										; Perform hash for y step 1
						lsrb										; Perform hash for y step 2
						std		TempWord4							; Save the value we are looking for
						clra
						clrb
						std		TempWord2							; Save the current maze index
						ldd		CurrentMazeLastItem					; get the address of the last item
						subd	CurrentMaze							; subtract the address of the first item
						lsra										; two step dvide d by 2
						rorb										; and handle the carry bit from a to b
						std		TempWord3							; save the end index
Next?					ldd		TempWord3							; Get end index
						cmpd	TempWord2							; Is the end indext before 
						blo		NotFound?							; the start
						subd	TempWord2							; subtart the start index
						lsra										; two step dvide d by 2
						rorb										; and handle the carry bit from a to b
						addd	TempWord2							; add the start index
						pshs	d									; save the index
						lslb										; two step multiply d by 2
						rola										; and handle the carry bit from b to a
						ldx		CurrentMaze							; start of maze address
						leax	d,x									; get the address to check
						puls	d									; get index back
						ldy		,x									; Get the value at index
						cmpy	TempWord4							; compare to the target value
						beq		Found?								; If it is, go to found routine
						bhi		InLeftSide?							; If value is greater than target, go to that routine
						addd	#$01								; take the next index
						std		TempWord2							; and make that the start index
						bra		Next?								; search again
InLeftSide?				subd	#$01								; get previous index
						std		TempWord3							; make that the end indec
						bra		Next?								; search again
NotFound?				clra										; not found
						clrb										; return 0 in d
						rts
Found?					ldd		#$01								; found, return 1 in d
						rts												

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the maze on each work screen
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMaze				lda		ForceInvisible
						ora		NowInvisible
						bne		Exit?
						bsr		DrawMazeWork			; this draws maze and updates 
						bsr		DrawMazeWork			; work screen
Exit?					rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the maze walls on work screen, waits for irq
; Uses register a,b,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMazeWork			ldd		#Screen1Loc				; First screen
						tst		WorkNumber				; what screen are we working on?
						beq		SetWorkPage?			; skip if not work page 1
						ldd		#Screen2Loc				; First screen
SetWorkPage?			std		WorkScreen	
						ldy		CurrentMazeSize			; counter for wall blocks
						ldu		CurrentMaze				; pointer set to start of maze table
Load?					ldd		,u++					; get first wall location
						pshs	u,y						; save the values
						ldy		#MazeBotEntranceSize	; check if the wall should be invisible because entrance for bots
						ldu		#MazeBotEntrance		; start of list of entrances
NextClearCheck?			cmpd	,u++					; compare entrance location to wall
						beq		NextMazeSection?		; If is an entrance, skip placing visible wall
						leay	-1,y					; decrement counter
						bne		NextClearCheck?			; if not zero, loop again
						bsr		DrawMazeBlock			; not an entrance, draw wall block
NextMazeSection?		puls	u,y						; restore maze counter and pointer
						leay	-1,y					; decrement counter
						bne		Load?					; if not zero, loop again
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ? 			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ?				; no when loop
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the maze blocks on work screen
; Wall block to draw in register d
; Uses register a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMazeBlock			lsla							; hash to get location
						lslb
						lslb
						ldx		WorkScreen				; pointer to work screen
						bsr		FindAddessOffset		
						leax	d,x						; get address
						lda		#MazeBlock1				; block type 1
						ldb		#MazeBlock2				; block type 2
						sta		,x						; type 1 in row 1
						stb		BytesPerLine,x			; type 2 in row 2
						sta		BytesPerLine*2,x		; type 1 in row 3
						stb		BytesPerLine*3,x		; type 2 in row 4
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the maze on each work screen
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMazeNoEnt			bsr		DrawMazeWorkNoEnt		; this draws maze and updates 
						bsr		DrawMazeWorkNoEnt		; work screen
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the maze walls on work screen, waits for irq
; skips the entrances for bots
; Uses register a,b,y,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawMazeWorkNoEnt		ldd		#Screen1Loc				; First screen
						tst		WorkNumber				; what screen are we working on?
						beq		SetWorkPage?			; skip if not work page 1
						ldd		#Screen2Loc				; First screen
SetWorkPage?			std		WorkScreen	
						ldy		CurrentMazeSize			; counter for wall blocks
						ldu		CurrentMaze				; pointer set to start of maze table
Load?					ldd		,u++					; get first wall location
						bsr		DrawMazeBlock			; not an entrance, draw wall block
						leay	-1,y					; decrement counter
						bne		Load?					; if not zero, loop again
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForIRQ? 			lda     SwitchScreen			; did screen flip
						bne     WaitForIRQ?				; no when loop
Exit?					rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Blinks block when man is starting
; Wall block to draw in register d
; Uses register a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawStartBlockWork		tst		ManStarting				; is man starting
						bne		Next?					; if no
						rts								; exit
Next?					lda		ForceInvisible
						ora		NowInvisible
						beq		Next2?
						rts
Next2?					ldx		WorkScreen				; get work screen
						ldd		MazeManExit				; get the man maze exit
						lsla							; hash for location
						lslb
						lslb
						bsr		FindAddessOffset		
						leax	d,x						; get location 
						lda		BlobFrame				; get the current blob frame
						anda	#$80					; check bit 7
						beq		GetLine?				; if 0, go do the line
GetBlank?				lda		#MazeBlockBlank			; get blank values
						ldb		#MazeBlockBlank
						bra		Write?
GetLine?				lda		#MazeBlock1				; get wall values
						ldb		#MazeBlock2	
Write?					sta		,x						; row 1 space 1 
						sta		1,x						; row 1 space 2
						stb		BytesPerLine,x			; row 2 space 1
						stb		BytesPerLine+1,x		; row 2 space 2
						sta		BytesPerLine*2,x		; row 3 space 1
						sta		BytesPerLine*2+1,x		; row 3 space 2
						stb		BytesPerLine*3,x		; row 4 space 1
						stb		BytesPerLine*3+1,x		; row 4 space 2
						rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Flash the maze
; Wall block to draw in register d
; Uses register a,b,u,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FlashMaze				lda		#$2						; Loop twice to erase objects
						sta		LoopCount				; except the man
FlashLoop1?				ldd		#Screen1Loc				; First screen
						tst		WorkNumber				; what screen are we working on?
						beq		SetWorkPageFlash1?		; skip if not work page 1
						ldd		#Screen2Loc				; First screen
SetWorkPageFlash1?		std		WorkScreen				; and use it for work screen
						bsr		EraseMan
						bsr		EraseBots
						bsr		EraseAmmoBox
						bsr		EraseBullets
						bsr		EraseMonsters
						bsr		EraseTrapDoor
						bsr		DrawMan
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForFlashIRQ1? 		lda     SwitchScreen			; did screen flip
						bne     WaitForFlashIRQ1?		; no when loop
						dec		LoopCount
						bne		FlashLoop1?				; Erase Loop
						lda		#$17					; Flash eight times			
						sta		LoopCount	
FlashLoop2?				ldd		#Screen1Loc				; First screen
						tst		WorkNumber				; what screen are we working on?
						beq		SetWorkPageFlash2?		; skip if not work page 1
						ldd		#Screen2Loc				; First screen
SetWorkPageFlash2?		std		WorkScreen				; and use it for work screen
						bsr		FlashMazeOnce
						bsr		DisplayBonus
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForFlashIRQ2? 		lda     SwitchScreen			; did screen flip
						bne     WaitForFlashIRQ2?		; no when loop
						ldu		#BotDyingSound
						bsr		PlaySound
						dec		LoopCount
						bne		FlashLoop2?				; Flash Loop
						bsr		DropMan
						rts
						
DropMan					ldd		#$1F00
						std		ManXpos
						ldd		#$0700
						std		ManYpos
						bsr		ClearScreensTop			
						lda		#ObjMoveDown
						sta		ManCurrentMoveDirection
FlashLoop3?				ldd		#Screen1Loc				; First screen
						tst		WorkNumber				; what screen are we working on?
						beq		SetWorkPageFlash3?		; skip if not work page 1
						ldd		#Screen2Loc				; First screen
SetWorkPageFlash3?		std		WorkScreen				; and use it for work screen
						dec		LoopCount
						bsr		EraseMan				
						bsr		DrawMan
						bsr		DisplayLevel
						ldd		ManYpos					
						addd	#ManYVelocityDown*2		; Move down at twice velcoity
						std		ManYpos
						lda		WorkNumber				; get the currect work screen (0 or 1)
						inca							; make it 1 or 2 for switch the screen
						sta		SwitchScreen			; and tell int top switch
						deca							; switch screens
						eora	#1		
						sta		WorkNumber
WaitForFlashIRQ3? 		lda     SwitchScreen			; did screen flip
						bne     WaitForFlashIRQ3?		; no when loop
						lda		ManYpos
						cmpa	#$1F					; in final place					
						bne		FlashLoop3?
						bsr		EraseLevel
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Flash the maze
; Wall block to draw in register d
; Uses register a,b,u,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FlashMazeOnce			ldy		CurrentMazeSize				; counter for wall blocks
						ldu		CurrentMaze					; pointer set to start of maze table
Load?					ldd		,u++						; get first wall location
						pshs	u,y							; save the values
						ldy		#MazeBotEntranceSize		; check if the wall should be invisible because entrance for bots
						ldu		#MazeBotEntrance			; start of list of entrances
NextClearCheck?			cmpd	,u++						; compare entrance location to wall
						beq		NextMazeSection?			; If is an entrance, skip placing visible wall
						leay	-1,y						; decrement counter
						bne		NextClearCheck?				; if not zero, loop agaom
						bsr		FlashMazeBlock				; not an entrance, draw wall block
NextMazeSection?		puls	u,y							; restore maze counter and pointer
						leay	-1,y						; decrement counter
						bne		Load?						; if not zero, loop again
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Draws the flash maze blocks
; Wall block to draw in register d
; Uses register a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FlashMazeBlock			ldx		WorkScreen					; Get work screen
						lsla								; hash for location
						lslb
						lslb
						bsr		FindAddessOffset
						leax	d,x							; get address
						lda		LoopCount					; get the loop counter
						bita	#$01						; check bit 0
						beq		GetLine?					; get one block or the other
GetBlank?				lda		#MazeBlockFlash1
						bra		Write?
GetLine?				lda		#MazeBlockFlash2
Write?					sta		,x							; place block in row 1
						sta		BytesPerLine,x				; 2
						sta		BytesPerLine*2,x			; 3
						sta		BytesPerLine*3,x			; 4
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Get the laser gates on the work screen
; Uses register a,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DrawDoors				lda		#$B5
						ldx		WorkScreen
						leax	(BytesPerLine*52)+2,x
						sta		,x
						sta		BytesPerLine*2,x
						sta		BytesPerLine*4,x
						sta		BytesPerLine*6,x
						lda		#$BA
						sta		BytesPerLine+27,x
						sta		(BytesPerLine*2)+BytesPerLine+27,x
						sta		(BytesPerLine*4)+BytesPerLine+27,x
						sta		(BytesPerLine*6)+BytesPerLine+27,x
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set setting for Maze 1
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetMaze1				ldd		#Maze1
						std		CurrentMaze
						ldd		#MazeEnd1
						subd	#$02
						std		CurrentMazeLastItem
						ldd		#MazeSize1
						std		CurrentMazeSize
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set setting for Maze 2
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetMaze2				ldd		#Maze2
						std		CurrentMaze
						ldd		#MazeEnd2
						subd	#$02
						std		CurrentMazeLastItem
						ldd		#MazeSize2
						std		CurrentMazeSize
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set setting for Maze 3
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetMaze3				ldd		#Maze3
						std		CurrentMaze
						ldd		#MazeEnd3
						subd	#$02
						std		CurrentMazeLastItem
						ldd		#MazeSize3
						std		CurrentMazeSize
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set setting for Maze 4
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetMaze4				ldd		#Maze4
						std		CurrentMaze
						ldd		#MazeEnd4
						subd	#$02
						std		CurrentMazeLastItem
						ldd		#MazeSize4
						std		CurrentMazeSize
						rts

GetInitialMaze			
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Get the next maze data
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
GetNextMaze				ldd		CurrentMaze
						cmpd	#Maze1
						bne		Check2?
						bra		SetMaze2
Check2?					cmpd	#Maze2
						bne		Check3?
						bra		SetMaze3
Check3?					cmpd	#Maze3
						bne		Check4?
						bra		SetMaze4
Check4?					cmpd	#Maze4
						bne		Exit?
						bra		SetMaze1
Exit?					rts						

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; First Maze Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Maze1
					fdb		$0100,$0101,$0102,$0103,$0104,$0105,$0106,$0107,$0108,$0109,$010A,$010B,$010C,$010D,$010E,$010F,$0110,$0111,$0112,$0113,$0114,$0115
					fdb		$0200,$0201,$0202,$0203,$0204,$0205,$0206,$0207,$0208,$0209,$020A,$020B,$020C,$020D,$020E,$020F,$0210,$0211,$0212,$0213,$0214,$0215
					fdb		$0300,$030C,$0315
					fdb		$0400,$040C,$0415
					fdb		$0500,$0503,$0504,$0505,$0506,$0507,$0508,$0509,$050C,$050F,$0510,$0511,$0512,$0515
					fdb		$0600,$0606,$060C,$0615
					fdb		$0700,$0706,$070C,$0715
					fdb		$0800,$0801,$0802,$0803,$0806,$0809,$080C,$080F,$0812,$0813,$0814,$0815
					fdb		$0900,$0909,$090F,$0915
					fdb		$0A00,$0A09,$0A0F,$0A15
					fdb		$0B00,$0B03,$0B06,$0B09,$0B0A,$0B0B,$0B0C,$0B0D,$0B0E,$0B0F,$0B12,$0B15
					fdb		$0C00,$0C03,$0C06,$0C12,$0C15
					fdb		$0D00,$0D03,$0D06,$0D12,$0D15
					fdb		$0E00,$0E03,$0E06,$0E07,$0E08,$0E09,$0E0C,$0E0F,$0E10,$0E11,$0E12,$0E15
					fdb		$0F00,$0F03,$0F06,$0F09,$0F0C,$0F15
					fdb		$1000,$1003,$1006,$1009,$100C,$1015
					fdb		$1100,$1103,$1106,$1107,$1108,$1109,$110C,$110F,$1110,$1111,$1112,$1115
					fdb		$1200,$1203,$1206,$1212,$1215
					fdb		$1300,$1303,$1306,$1312,$1315
					fdb		$1400,$1403,$1406,$1409,$140A,$140B,$140C,$140D,$140E,$140F,$1412,$1415
					fdb		$1500,$1509,$150F,$1515
					fdb		$1600,$1609,$160F,$1615
					fdb		$1700,$1701,$1702,$1703,$1706,$1709,$170C,$170F,$1712,$1713,$1714,$1715
					fdb		$1800,$1806,$180C,$1815
					fdb		$1900,$1906,$190C,$1915
					fdb		$1A00,$1A03,$1A04,$1A05,$1A06,$1A07,$1A08,$1A09,$1A0C,$1A0F,$1A10,$1A11,$1A12,$1A15
					fdb		$1B00,$1B0C,$1B15
					fdb		$1C00,$1C0C,$1C15
					fdb		$1D00,$1D01,$1D02,$1D03,$1D04,$1D05,$1D06,$1D07,$1D08,$1D09,$1D0A,$1D0B,$1D0C,$1D0D,$1D0E,$1D0F,$1D10,$1D11,$1D12,$1D13,$1D14,$1D15
					fdb		$1E00,$1E01,$1E02,$1E03,$1E04,$1E05,$1E06,$1E07,$1E08,$1E09,$1E0A,$1E0B,$1E0C,$1E0D,$1E0E,$1E0F,$1E10,$1E11,$1E12,$1E13,$1E14,$1E15
MazeEnd1					
MazeSize1			equ	(MazeEnd1-Maze1)/2	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Second Maze Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Maze2
					fdb		$0100,$0101,$0102,$0103,$0104,$0105,$0106,$0107,$0108,$0109,$010A,$010B,$010C,$010D,$010E,$010F,$0110,$0111,$0112,$0113,$0114,$0115
					fdb		$0200,$0201,$0202,$0203,$0204,$0205,$0206,$0207,$0208,$0209,$020A,$020B,$020C,$020D,$020E,$020F,$0210,$0211,$0212,$0213,$0214,$0215
					fdb		$0300,$0309,$030F,$0315
					fdb		$0400,$0409,$040F,$0415
					fdb		$0500,$0503,$0506,$0509,$050C,$050F,$0512,$0515
					fdb		$0600,$0603,$0606,$060C,$0612,$0615
					fdb		$0700,$0703,$0706,$070C,$0712,$0715
					fdb		$0800,$0803,$0806,$0809,$080A,$080B,$080C,$080D,$080E,$080F,$0812,$0815
					fdb		$0900,$0906,$090F,$0915
					fdb		$0A00,$0A06,$0A0F,$0A15
					fdb		$0B00,$0B03,$0B06,$0B09,$0B0A,$0B0B,$0B0C,$0B0F,$0B12,$0B13,$0B14,$0B15
					fdb		$0C00,$0C03,$0C06,$0C15
					fdb		$0D00,$0D03,$0D06,$0D15
					fdb		$0E00,$0E03,$0E06,$0E07,$0E08,$0E09,$0E0C,$0E0D,$0E0E,$0E0F,$0E10,$0E11,$0E12,$0E15
					fdb		$0F00,$0F06,$0F09,$0F12,$0F15
					fdb		$1000,$1006,$1009,$1012,$1015
					fdb		$1100,$1101,$1102,$1103,$1106,$1107,$1108,$1109,$110C,$110D,$110E,$110F,$1112,$1115
					fdb		$1200,$1209,$120F,$1215
					fdb		$1300,$1309,$130F,$1315
					fdb		$1400,$1403,$1404,$1405,$1406,$1409,$140C,$140F,$1412,$1413,$1414,$1415
					fdb		$1500,$150C,$1515
					fdb		$1600,$160C,$1615
					fdb		$1700,$1703,$1704,$1705,$1706,$1707,$1708,$1709,$170C,$170F,$1710,$1711,$1712,$1715
					fdb		$1800,$1803,$1809,$180C,$1812,$1815
					fdb		$1900,$1903,$1909,$190C,$1912,$1915
					fdb		$1A00,$1A03,$1A06,$1A09,$1A0C,$1A0F,$1A12,$1A15
					fdb		$1B00,$1B06,$1B0F,$1B15
					fdb		$1C00,$1C06,$1C0F,$1C15
					fdb		$1D00,$1D01,$1D02,$1D03,$1D04,$1D05,$1D06,$1D07,$1D08,$1D09,$1D0A,$1D0B,$1D0C,$1D0D,$1D0E,$1D0F,$1D10,$1D11,$1D12,$1D13,$1D14,$1D15
					fdb		$1E00,$1E01,$1E02,$1E03,$1E04,$1E05,$1E06,$1E07,$1E08,$1E09,$1E0A,$1E0B,$1E0C,$1E0D,$1E0E,$1E0F,$1E10,$1E11,$1E12,$1E13,$1E14,$1E15
MazeEnd2					
MazeSize2			equ	(MazeEnd2-Maze2)/2	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Third Maze Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Maze3
					fdb		$0100,$0101,$0102,$0103,$0104,$0105,$0106,$0107,$0108,$0109,$010A,$010B,$010C,$010D,$010E,$010F,$0110,$0111,$0112,$0113,$0114,$0115
					fdb		$0200,$0201,$0202,$0203,$0204,$0205,$0206,$0207,$0208,$0209,$020A,$020B,$020C,$020D,$020E,$020F,$0210,$0211,$0212,$0213,$0214,$0215
					fdb		$0300,$0306,$0315
					fdb		$0400,$0406,$0415
					fdb		$0500,$0503,$0506,$0509,$050A,$050B,$050C,$050F,$0510,$0511,$0512,$0515
					fdb		$0600,$0603,$0609,$0615
					fdb		$0700,$0703,$0709,$0715
					fdb		$0800,$0803,$0804,$0805,$0806,$0809,$080C,$080D,$080E,$080F,$0812,$0813,$0814,$0815
					fdb		$0900,$0906,$090F,$0915
					fdb		$0A00,$0A06,$0A0F,$0A15
					fdb		$0B00,$0B01,$0B02,$0B03,$0B06,$0B09,$0B0A,$0B0B,$0B0C,$0B0F,$0B12,$0B15
					fdb		$0C00,$0C0C,$0C12,$0C15
					fdb		$0D00,$0D0C,$0D12,$0D15
					fdb		$0E00,$0E03,$0E06,$0E07,$0E08,$0E09,$0E0C,$0E0F,$0E10,$0E11,$0E12,$0E15
					fdb		$0F00,$0F03,$0F06,$0F09,$0F15
					fdb		$1000,$1003,$1006,$1009,$1015
					fdb		$1100,$1103,$1106,$1107,$1108,$1109,$110C,$110F,$1110,$1111,$1112,$1115
					fdb		$1200,$120C,$1212,$1215
					fdb		$1300,$130C,$1312,$1315
					fdb		$1400,$1401,$1402,$1403,$1406,$1409,$140A,$140B,$140C,$140F,$1412,$1415
					fdb		$1500,$1506,$150F,$1515
					fdb		$1600,$1606,$160F,$1615
					fdb		$1700,$1703,$1704,$1705,$1706,$1709,$170C,$170D,$170E,$170F,$1712,$1713,$1714,$1715
					fdb		$1800,$1803,$1809,$1815
					fdb		$1900,$1903,$1909,$1915
					fdb		$1A00,$1A03,$1A06,$1A09,$1A0A,$1A0B,$1A0C,$1A0F,$1A10,$1A11,$1A12,$1A15
					fdb		$1B00,$1B06,$1B15
					fdb		$1C00,$1C06,$1C15
					fdb		$1D00,$1D01,$1D02,$1D03,$1D04,$1D05,$1D06,$1D07,$1D08,$1D09,$1D0A,$1D0B,$1D0C,$1D0D,$1D0E,$1D0F,$1D10,$1D11,$1D12,$1D13,$1D14,$1D15
					fdb		$1E00,$1E01,$1E02,$1E03,$1E04,$1E05,$1E06,$1E07,$1E08,$1E09,$1E0A,$1E0B,$1E0C,$1E0D,$1E0E,$1E0F,$1E10,$1E11,$1E12,$1E13,$1E14,$1E15
MazeEnd3					
MazeSize3			equ	(MazeEnd3-Maze3)/2	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Fourth Maze Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Maze4
					fdb		$0100,$0101,$0102,$0103,$0104,$0105,$0106,$0107,$0108,$0109,$010A,$010B,$010C,$010D,$010E,$010F,$0110,$0111,$0112,$0113,$0114,$0115
					fdb		$0200,$0201,$0202,$0203,$0204,$0205,$0206,$0207,$0208,$0209,$020A,$020B,$020C,$020D,$020E,$020F,$0210,$0211,$0212,$0213,$0214,$0215
					fdb		$0300,$030F,$0315
					fdb		$0400,$040F,$0415
					fdb		$0500,$0503,$0504,$0505,$0506,$0507,$0508,$0509,$050A,$050B,$050C,$050F,$0512,$0515
					fdb		$0600,$0612,$0615
					fdb		$0700,$0712,$0715
					fdb		$0800,$0801,$0802,$0803,$0804,$0805,$0806,$0809,$080A,$080B,$080C,$080D,$080E,$080F,$0812,$0815
					fdb		$0900,$090F,$0915
					fdb		$0A00,$0A0F,$0A15
					fdb		$0B00,$0B03,$0B06,$0B07,$0B08,$0B09,$0B0A,$0B0B,$0B0C,$0B0F,$0B12,$0B13,$0B14,$0B15
					fdb		$0C00,$0C03,$0C0F,$0C15
					fdb		$0D00,$0D03,$0D0F,$0D15
					fdb		$0E00,$0E03,$0E06,$0E07,$0E08,$0E09,$0E0C,$0E0F,$0E12,$0E15
					fdb		$0F00,$0F03,$0F06,$0F09,$0F0C,$0F12,$0F15
					fdb		$1000,$1003,$1006,$1009,$100C,$1012,$1015
					fdb		$1100,$1103,$1106,$1107,$1108,$1109,$110C,$110F,$1112,$1115
					fdb		$1200,$120F,$1215
					fdb		$1300,$130F,$1315
					fdb		$1400,$1403,$1404,$1405,$1406,$1409,$140A,$140B,$140C,$140D,$140E,$140F,$1412,$1413,$1414,$1415
					fdb		$1500,$1506,$1509,$1515
					fdb		$1600,$1606,$1609,$1615
					fdb		$1700,$1703,$1706,$1709,$170C,$170D,$170E,$170F,$1712,$1715
					fdb		$1800,$1803,$1809,$1812,$1815
					fdb		$1900,$1903,$1909,$1912,$1915
					fdb		$1A00,$1A03,$1A06,$1A09,$1A0C,$1A0D,$1A0E,$1A0F,$1A10,$1A11,$1A12,$1A15
					fdb		$1B00,$1B06,$1B15
					fdb		$1C00,$1C06,$1C15
					fdb		$1D00,$1D01,$1D02,$1D03,$1D04,$1D05,$1D06,$1D07,$1D08,$1D09,$1D0A,$1D0B,$1D0C,$1D0D,$1D0E,$1D0F,$1D10,$1D11,$1D12,$1D13,$1D14,$1D15
					fdb		$1E00,$1E01,$1E02,$1E03,$1E04,$1E05,$1E06,$1E07,$1E08,$1E09,$1E0A,$1E0B,$1E0C,$1E0D,$1E0E,$1E0F,$1E10,$1E11,$1E12,$1E13,$1E14,$1E15
MazeEnd4					
MazeSize4			equ	(MazeEnd4-Maze4)/2	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Area to not draw to display bot and monster entrences
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MazeBotEntrance			fdb	$010D,$020D,$1D0D,$1E0D,$010E,$020E,$1D0E,$1E0E
MazeBotEntranceEnd
MazeBotEntranceSize		equ	(MazeBotEntranceEnd-MazeBotEntrance)/2


LoopCount				rmb		1						

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Maze data to draw a border
; Only used for title screens
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BorderMaze
					fdb		$0100,$0101,$0102,$0103,$0104,$0105,$0106,$0107,$0108,$0109,$010A,$010B,$010C,$010D,$010E,$010F,$0110,$0111,$0112,$0113,$0114,$0115
					fdb		$0200,$0215
					fdb		$0300,$0315
					fdb		$0400,$0415
					fdb		$0500,$0515
					fdb		$0600,$0615
					fdb		$0700,$0715
					fdb		$0800,$0815
					fdb		$0900,$0915
					fdb		$0A00,$0A15
					fdb		$0B00,$0B15
					fdb		$0C00,$0C15
					fdb		$0D00,$0D15
					fdb		$0E00,$0E15
					fdb		$0F00,$0F15
					fdb		$1000,$1015
					fdb		$1100,$1115
					fdb		$1200,$1215
					fdb		$1300,$1315
					fdb		$1400,$1415
					fdb		$1500,$1515
					fdb		$1600,$1615
					fdb		$1700,$1715
					fdb		$1800,$1815
					fdb		$1900,$1915
					fdb		$1A00,$1A15
					fdb		$1B00,$1B15
					fdb		$1C00,$1C15
					fdb		$1D00,$1D15
					fdb		$1E00,$1E01,$1E02,$1E03,$1E04,$1E05,$1E06,$1E07,$1E08,$1E09,$1E0A,$1E0B,$1E0C,$1E0D,$1E0E,$1E0F,$1E10,$1E11,$1E12,$1E13,$1E14,$1E15

BorderMazeEnd					
BorderMazeSize		equ	(BorderMazeEnd-BorderMaze)/2	


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Maze data to draw title "ROBOT"
; Only used for title screen
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TitleMaze
					fdb		$0502,$0503,$0504,$0505,$0506
					fdb		$0602,$0604
					fdb		$0702,$0704,$0705
					fdb		$0803,$0806
					fdb		$0A03,$0A04,$0A05
					fdb		$0B02,$0B06
					fdb		$0C02,$0C06
					fdb		$0D03,$0D04,$0D05
					fdb		$0F02,$0F03,$0F04,$0F05,$0F06
					fdb		$1002,$1004,$1006
					fdb		$1102,$1104,$1106
					fdb		$1203,$1205
					fdb		$1403,$1404,$1405
					fdb		$1502,$1506
					fdb		$1602,$1606
					fdb		$1703,$1704,$1705
					fdb		$1902
					fdb		$1A02,$1A03,$1A04,$1A05,$1A06
					fdb		$1B02
TitleMazeEnd					
TitleMazeSize		equ	(TitleMazeEnd-TitleMaze)/2	


					