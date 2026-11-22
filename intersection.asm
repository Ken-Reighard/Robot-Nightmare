;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Intersection Settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Intersections			
						fdb	$0707,$0713,$071F,$072B,$0737,$0743,$074F
						fdb	$0D07,$0D13,$0D1F,$0D2B,$0D37,$0D43,$0D4F
						fdb	$1307,$1313,$131F,$132B,$1337,$1343,$134F
						fdb	$1907,$1913,$191F,$192B,$1937,$1943,$194F
						fdb	$1F07,$1F13,$1F1F,$1F2B,$1F37,$1F43,$1F4F
						fdb	$2507,$2513,$251F,$252B,$2537,$2543,$254F
						fdb	$2B07,$2B13,$2B1F,$2B2B,$2B37,$2B43,$2B4F
						fdb	$3107,$3113,$311F,$312B,$3137,$3143,$314F
						fdb	$3707,$3713,$371F,$372B,$3737,$3743,$374F
IntersectionsEnd
IntersectionsSize		equ		(IntersectionsEnd-Intersections)/2	

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Determine if the location is an intersection
; Input: a = x coordinate
;        b = y coordinate
; Returns in d: 1 for true, 0 for false  
; Uses register a,b,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
IsIntersection			std		TempWord4							; Save the value we are looking for
						clra
						clrb
						std		TempWord2							; Save the current maze index
						ldd		#IntersectionsEnd-2					; get the address of the last item
						subd	#Intersections						; subtract the address of the first item
						lsra										; two step dvide d by 2
						rorb										; and handle the carry bit from a to b
						std		TempWord3							; save the end index
Next?					ldd		TempWord3							; Get end index
						cmpd	TempWord2							; Is the end indext before 
						blt		NotFound?							; the start
						subd	TempWord2							; subtart the start index
						lsra										; two step dvide d by 2
						rorb										; and handle the carry bit from a to b
						addd	TempWord2							; add the start index
						pshs	d									; save the index
						lslb										; two step multiply d by 2
						rola										; and handle the carry bit from b to a
						ldx		#Intersections						; start of maze address
						leax	d,x									; get the address to check
						puls	d									; get index back
						ldy		,x									; Get the value at index
						cmpy	TempWord4								; compare to the target value
						beq		Found?								; If it is, go to found routine
						bgt		InLeftSide?							; If value is greater than target, go to that routine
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
