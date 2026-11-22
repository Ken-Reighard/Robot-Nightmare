;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Calculate Distance
; get the distance between a,b and TargetXPos,TargetYPos
; parameters a: x pos, b: y pos 
; returns distance (squared) in d
; Uses: a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CalculateDistance		suba	TargetXPos							; get x distance
						bpl		CheckY?								; get absolute
						nega										; value
CheckY?					subb	TargetYPos							; get y distace
						bpl		StoreB?								; get absolute
						negb										; value
StoreB?					asrb										; divide by 2
						stb		TempByte3							; save b
						tfr		a,b									; copy a to b
						mul											; x squared
						std		TempWord2							; save x squared
						lda		TempByte3							; get y in a 
						ldb		TempByte3							; and b
						mul											; y squared
						addd	TempWord2							; add x
						rts
