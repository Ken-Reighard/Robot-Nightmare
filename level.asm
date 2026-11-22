;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Level Structure
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
LevelStruct					STRUCT
NumBots						rmb		20						; Max Number of Bots 
BotsToKill					rmb		20						; Bots to kill to get to next level
Twoheaded					rmb		20						; Number of two headed bots
TrackMan					rmb		20						; Number of Bots in track man mode
							ENDSTRUCT

StartingLevel				fcb		0						; level to start game at
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Levels Data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Levels			;	  1   2   3   4   5   6   7   8   9  10  11  12  13  14  15  16  17  18  19  20	
			fcb		$02,$03,$03,$03,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04,$04
			fcb		$05,$05,$05,$05,$05,$05,$05,$05,$06,$07,$07,$08,$08,$09,$09,$09,$09,$09,$09,$09
			fcb		$00,$00,$00,$01,$00,$00,$01,$01,$02,$02,$02,$03,$03,$03,$03,$04,$04,$04,$04,$04
			fcb		$00,$00,$01,$00,$00,$01,$01,$02,$00,$01,$02,$00,$01,$02,$03,$00,$01,$02,$03,$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Increment level
; uses: a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
IncrementLevel			lda		Level
						adda	#$01
						daa
						sta		Level
						cmpa	#$21						; make maze invisible at level 21
						bne		Exit?
						inc 	NowInvisible
Exit?					rts
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display the level on transition screen
; Uses a,b,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayLevel			
						lda		LoopCount					; get the loop counter
						bita	#$08						; check bit 3
						beq		Red?
						lda		#$A0
						bra		Store?
Red?					lda		#$B0
Store?					sta		LetterColor
						sta		TempByte1
						ldu		#LevelText
						ldd		#LevelTextLocation
						bsr		DrawTextWorkScreen
						ldd		#LevelLine
						std		NumberLoc
						lda		#$07						; Location
						sta		TempByte2
						lda		Level
						sta		TempByte3
						bra		DisplayTwoDigit

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Erase the level after transition screen
; Uses a,b,x
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
EraseLevel				ldx		#Screen1Loc
						leax	LevelTextLocation,x
						lda		#$80
						ldb		#$0B
Loop?					sta		,x
						sta		1,x
						sta		2,x
						sta		3,x
						sta		4,x
						sta		5,x
						sta		6,x
						sta		7,x
						sta		8,x
						sta		9,x
						sta		10,x
						sta		11,x
						sta		12,x
						sta		13,x
						sta		14,x
						sta		ScreenSize,x
						sta		ScreenSize+1,x
						sta		ScreenSize+2,x
						sta		ScreenSize+3,x
						sta		ScreenSize+4,x
						sta		ScreenSize+5,x
						sta		ScreenSize+6,x
						sta		ScreenSize+7,x
						sta		ScreenSize+8,x
						sta		ScreenSize+9,x
						sta		ScreenSize+10,x
						sta		ScreenSize+11,x
						sta		ScreenSize+12,x
						sta		ScreenSize+13,x
						sta		ScreenSize+14,x
						decb
						beq		Exit?
						leax	BytesPerLine,x
						bra		Loop?
Exit?					rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Display the bonus on transition screen
; Uses a,b,u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DisplayBonus			
						lda		LoopCount					; get the loop counter
						bita	#$01						; check bit 0
						beq		Red?
						lda		#$A0
						bra		Store?
Red?					lda		#$B0
Store?					sta		LetterColor
						sta		TempByte1
						ldu		#BonusText
						ldd		#BonusTextLocation
						bsr		DrawTextWorkScreen
						ldd		#BonusLine
						std		NumberLoc
						lda		#$0A				; Location
						sta		TempByte2
						lda		TempWord1
						sta		TempByte3
						bsr		DisplayTwoDigit
						lda		#$0C				; Location
						sta		TempByte2
						clr		TempByte3
						bra		DisplayTwoDigit
						
						

