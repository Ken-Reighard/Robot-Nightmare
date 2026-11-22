;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Direct Page
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
						org		$2600
SwitchScreen			rmb		1						; Flag to screen switch, 0=none, 1=First, 2=Second
WorkNumber				rmb		1						; Work screen number 0=first, 1=second
WorkScreen				rmb		2						; Pointer to Work screen memory address
Randomx					fcb		$11
Randoma					fcb		$F0
Randomb					fcb		$2D
Randomc					fcb		$A7
TargetXPos				rmb		1
TargetYPos				rmb		1
TempByte1				rmb		1						; One byte temp counter
TempByte2				rmb		1						; One byte temp counter
TempByte3				rmb		1						; One byte temp counter
TempWord1				rmb		2
TempWord2				rmb		2
TempWord3				rmb		2
TempWord4				rmb		2
CloseManExitFlag		rmb		1
Score					rmb		3
ScoreEnd
Lives					rmb		1
BulletCount				rmb		1
BotsToKill				rmb		1
CurrentMaze				rmb		2
CurrentMazeLastItem		rmb		2
CurrentMazeSize			rmb		2
Level					rmb		1
LevelEnd				rmb		1
GameOver				rmb		1   
SoundControl			rmb		1	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Data for the man
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManActive				rmb		1					; Control/status byte of object
ManStarting				rmb		1					; Control/status byte of object
ManFacing				rmb		1
ManXpos					rmb		2					; MSB is whole and LSB fractional
ManYpos					rmb		2					; MSB is whole and LSB fractional
ManFrame				rmb		1					; Holds current frames
ManErase1				rmb		2					; Address to erase for work screen 0
ManErase2				rmb		2					; Address to erase for work screen 1
ManCurrentMoveDirection	rmb		1					; Moving direction 0: none, 1: left, 2: right, 4: up, 8: down
ManRequestMoveDirection	rmb		1					; Requested change in direction 0: none, 1: left, 2: right, 4: up, 8: down
ManRequestShoot			rmb		1
ManDead					rmb		1
ManDeadTimer			rmb		1

MazeManExit				fdb		$0F06,$1006
MazeManExitEnd
MazeManExitSize			equ (MazeManExitEnd-MazeManExit)/2

NumBots					rmb		1						; Number of bots on the screen
MaxBots					rmb		1						; Maximum bots that can be currently on the screen
NewBotTimer				fcb		InitialNewBotTimer		; Timer to add a new bot when we are short of the maximum
BotColor				fcb		$E0,$F0,$90,$80			; Colors for robots
CurrentDefaultBotColor	rmb		1						; Color for bots if they are not dying
CurrentBotColor			rmb		1						; Current bot color
BotFrame				rmb		1						; Holds current frames

SnakeFrame				rmb		1								; Holds current frame
BlobFrame				rmb		1								; Holds current frame
SnakeBitCounter			fcb		$00	

TrapDoorXpos			rmb		1
TrapDoorYpos			rmb		1

TrapDoorErase1			rmb		2
TrapDoorErase2			rmb		2

AmmoBoxActive			rmb		1					; Control/status byte of object
AmmoBoxXpos				rmb		2					; MSB is whole and LSB fractional
AmmoBoxYpos				rmb		2					; MSB is whole and LSB fractional
AmmoBoxFrame			rmb		1					; Holds current frames
AmmoBoxErase1			rmb		2					; Address to erase for work screen 0
AmmoBoxErase2			rmb		2					; Address to erase for work screen 1
AmmoBoxOnTimer			fdb		AmmoBoxOnTimerSet
AmmoBoxOffTimer			fdb		AmmoBoxOffTimerSet

NumberColor				fcb		$80
NumberLoc				fdb		ScoreLine

LetterColor				fcb		$80
LetterLoc				rmb		2

MovementTableIndex		rmb		1

AddessOffsetSaveData	rmb		2
