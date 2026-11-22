;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Object Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ObjMoveLeft					equ		1						; Move Left
ObjMoveRight				equ		2						; Move Right
ObjMoveUp					equ		3						; Move Up
ObjMoveDown					equ		4						; Move Down

ObjXOffset					equ		-1						; X offset to top left of sprite
ObjYOffset					equ		-3						; Y offset to top left of sprite

ObjMoveLeftXOffset			equ		-2						; X offset to check left moves
ObjMoveRightXOffset			equ		3						; X offset to check right moves
ObjMoveUpYOffset			equ		-4						; Y offset to check up moves
ObjMoveDownYOffset			equ		5						; Y offset to check down moves

ObjXCollision				equ		1						; X collision
ObjYCollision				equ		4						; Y collision

ObjXShoot					equ		1						; X diff for bot to shoot
ObjYShoot					equ		2						; Y diff for bot to shoot

ObjLines					equ		$08						; Lines for object sprite
ObjFrameIncrement			equ		$10						; Increment of object frame counter
ObjFaceLeft					equ		0						; Set face left indicator for movement table
ObjFaceRight				equ		1						; Set face right indicator for movement table
ObjFaceLeave				equ		2						; Set face unchanged indicator for movement table

ObjDraw						equ		1
objFaceLeft					equ		0
objFaceRight				equ		1

ObjEntranceY				equ		$3700					; Y location of entrance
ObjEntranceLeftX			equ		$0300					; X location of Left Entrance
ObjEntranceRightX			equ		$3C00					; X location of Right Entrance

StackTop    				equ     $400					; Top end of stack space, grows down
