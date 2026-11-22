;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Find the address offset for screen
; Input: a = x coordinate
;        b = y coordinate
; Returns address offset in d 
; Uses register a,b
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FindAddessOffset		clr 	AddessOffsetSaveData				; clear msb of save
						lsra
						sta		AddessOffsetSaveData+1				; Save x coord from a reg	
						lda		#BytesPerLine						; get the bytes per line on the screen
						mul											; find the line one the screen
						addd	AddessOffsetSaveData				; add the x coord 
Exit?					rts  
