;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Controls what sound is played 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;SoundControl			rmb		1		moved to direct page

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the bot sound 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotSoundCounter			fcb		BotSoundCounterSet
BotSoundCounterSet		equ		$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the shooting sound and number to repeat before ending
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ShootSoundCounter		rmb		1
ShootSoundRepeat		rmb		1
ShootSoundCountSet		equ		$02
ShootSoundRepeatSet		equ		$02

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the ammo box sound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AmmoBoxSoundCounter		fcb		AmmoBoxSoundCounterSet
AmmoBoxSoundCounterSet	equ		$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the dying bot sound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
DyingBotSoundCounter	fcb		DyingBotSoundCounterSet
DyingBotSoundCounterSet	equ		$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the trap door sound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TrapDoorSoundCounter	fcb		TrapDoorSoundCounterSet
TrapDoorSoundCounterSet	equ		$04
TrapDoorSoundRepeat		fcb		TrapDoorSoundRepeatSet
TrapDoorSoundRepeatSet	equ		$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Sets interval to play the dying man sound
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManDeathSoundCounter	fcb		ManDeathSoundCounterSet
ManDeathSoundCounterSet	equ		$04

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bit fields to tun sound on and off
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetRobotSound			equ		%10000000
SetAmmoBoxSound			equ		%01000000
SetDyingBotSound		equ		%00100000
SetShootSound			equ		%00010000
SetAmmoSound			equ		%00001000
SetBlobSound			equ		%00000100
SetTrapDoorSound		equ		%00000010
SetManDeathSound		equ		%00000001

ResetRobotSound			equ		%01111111
ResetAmmoBoxSound		equ		%10111111
ResetDyingBotSound		equ		%11011111
ResetShootSound			equ		%11101111
ResetAmmoSound			equ		%11110111
ResetBlobSound			equ		%11111011
ResetTrapDoorSound		equ		%11111101
ResetManDeathSound		equ		%11111110

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the robot sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnRobotSound		lda		SoundControl
						ora		#SetRobotSound
						sta		SoundControl
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the robot sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffRobotSound		lda		SoundControl
						anda	#ResetRobotSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the ammo box sound and set counter
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnAmmoBoxSound		lda		SoundControl
						ora		#SetAmmoBoxSound
						sta		SoundControl
						lda		#AmmoBoxSoundCounterSet
						sta		AmmoBoxSoundCounter
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the ammo box sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffAmmoBoxSound		lda		SoundControl
						anda	#ResetAmmoBoxSound
						sta		SoundControl
						rts
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the dying bot sound and set counter
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnDyingBotSound		lda		SoundControl
						ora		#SetDyingBotSound
						sta		SoundControl
						lda		#DyingBotSoundCounterSet
						sta		DyingBotSoundCounter
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the dying bot sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffDyingBotSound	lda		SoundControl
						anda	#ResetDyingBotSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the shoot sound and set counter and repeat timers
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnShootSound		lda		SoundControl
						ora		#SetShootSound
						sta		SoundControl
						lda		#ShootSoundRepeatSet				; set repeat
						sta		ShootSoundRepeat
						lda		#ShootSoundCountSet					; set counter
						sta		ShootSoundCounter												
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the shoot sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffShootSound		lda		SoundControl
						anda	#ResetShootSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the ammo sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnAmmoSound			lda		SoundControl
						ora		#SetAmmoSound
						sta		SoundControl
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the ammo sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffAmmoSound		lda		SoundControl
						anda	#ResetAmmoSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the blob sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnBlobSound			lda		SoundControl
						ora		#SetBlobSound
						sta		SoundControl
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the blob sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffBlobSound		lda		SoundControl
						anda	#ResetBlobSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the man death sound and set counter
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnManDeathSound		lda		SoundControl
						ora		#SetManDeathSound
						sta		SoundControl
						lda		#ManDeathSoundCounterSet
						sta		ManDeathSoundCounter
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the man death sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffManDeathSound	lda		SoundControl
						anda	#ResetManDeathSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn on the trap door sound and set counter and repeat timers
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOnTrapDoorSound		lda		SoundControl
						ora		#SetTrapDoorSound
						sta		SoundControl
						lda		#TrapDoorSoundCounterSet
						sta		TrapDoorSoundCounter
						lda		#TrapDoorSoundRepeatSet
						sta		TrapDoorSoundRepeat
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Turn off the trap door sound 
; Uses a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TurnOffTrapDoorSound	lda		SoundControl
						anda	#ResetTrapDoorSound
						sta		SoundControl
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Play a sound if needed 
; uses: a, u
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
HandleSound				tst		GameOver					; If game over flag
						beq		YesSound?					; is set, no sound
						rts
YesSound?				lda		SoundControl				; get control byte
						lsra
						bcs		DeadManSound?				; check each bit
						lsra								; first one set will be sound 
						bcs		TrapDoorSound?				; to play
						lsra
						bcs		BlobSound?
						lsra
						bcs		AmmoPickupSound?
						lsra
						bcs		ShootSound?
						lsra	
						bcs		DyingBotSound?
						lsra	
						bcs		AmmoAvlSound?
						lsra	
						bcs		BotSound?
						rts						
DeadManSound?			dec		ManDeathSoundCounter		; counter between sounds
						beq		PlayDyingManSound?          ; if 0, go play sound			
						rts
PlayDyingManSound?		ldu		#ManDyingSound				; get sound data
						bsr		PlaySound						
						lda		#ManDeathSoundCounterSet	; Set counter again
						sta		ManDeathSoundCounter
						rts
TrapDoorSound?			dec		TrapDoorSoundCounter		; counter between sounds
						beq		PlayTrapDoorSound?			; if 0, go play sound
						rts
PlayTrapDoorSound?		ldu		#TrapDoorSound				; get sound data
						bsr		PlaySound
						dec		TrapDoorSoundRepeat			; times to repeat sound
						bne		RepeatTrapDoorSound?		; if not 0, go reset counter 
						bsr		TurnOffTrapDoorSound		
						rts
RepeatTrapDoorSound?	lda		#TrapDoorSoundCounterSet	; reset counter
						sta		TrapDoorSoundCounter
						rts
BlobSound?				ldu		#BlobSound					; get sound data
						bsr		PlaySound					
						bsr		TurnOffBlobSound			; just play once
						rts
AmmoPickupSound?		ldu		#AmmoPickupSound			; get sound data
						bsr		PlaySound
						bsr		TurnOffAmmoSound			; just play once
						rts
ShootSound?				dec		ShootSoundCounter			; counter between sounds
						beq		PlayShootSound?				; if 0, go play sound
						rts
PlayShootSound?			ldu		#ShootSound					; get sound data
						bsr		PlaySound
						dec		ShootSoundRepeat			; times to repeat sound
						bne		RepeatShootSound?			; if not 0, go reset counter 
						bsr		TurnOffShootSound
						rts
RepeatShootSound?		lda		#ShootSoundCountSet			; reset counter
						sta		ShootSoundCounter
						rts
DyingBotSound?			dec		DyingBotSoundCounter		; counter between sounds
						beq		PlayDyingBotSound?			; if 0, go play sound
						rts
PlayDyingBotSound?		ldu		#BotDyingSound				; get sound data
						bsr		PlaySound
						lda		#DyingBotSoundCounterSet	; reset counter
						sta		DyingBotSoundCounter
						rts
AmmoAvlSound?			dec		AmmoBoxSoundCounter			; counter between sounds
						beq		PlayAmmoAvlSound?			; if 0, go play sound
						rts
PlayAmmoAvlSound?		ldu		#AmmoAvailableSound			; get sound data
						bsr		PlaySound
						lda		#AmmoBoxSoundCounterSet		; reset counter
						sta		AmmoBoxSoundCounter
						rts
BotSound?				dec		BotSoundCounter				; counter between sounds
						beq		PlayBotSound?				; if 0, go play sound
						rts
PlayBotSound?			ldu		#BotSound					; get sound data
						bsr		PlaySound
						lda		#BotSoundCounterSet			; reset counter
						sta		BotSoundCounter
						rts
						
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Play sound 
; Sound information taken from a block of memory 
; start of which is passed in the u register
; Code taken largely from William Barden's book
; uses registers a,x,y
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
PlaySound				bsr		SetupSound
						ldy		SoundRepeatOffset?,u		; get sound repeat counter
Loop1?					ldx		SoundStartAddressOffset?,u	; get start address of sound data
Loop2?					lda		,x+							; get sound data
						anda	#$FC						; cleat bits 1 and 0
						sta		$FF20						; send sound data to DAC
						bsr		SoundDelay?					; wait
						cmpx	SoundEndAddressOffset?,u	; have we reached the end of sound data?
						bne		Loop2?						; if not, loop again
						leay	-1,y						; subtract one from the repeat current
						bne		Loop1?						; if still repeats left, loop again
						rts									
SoundDelay?				lda		SoundDelayCountOffset?,u	; load delay count
Loop3?					deca
						bne		Loop3?
						rts
; Constants
SoundRepeatOffset?			equ		$00
SoundDelayCountOffset?		equ		$02
SoundStartAddressOffset?	equ		$03				
SoundEndAddressOffset?		equ		$05				



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Set up sound 
; Code taken largely from William Barden's book
; Uses register a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SetupSound				lda		$FF01	; select sound out
						anda	#$F7	; reset mux bit
						sta		$FF01	; store
						lda		$FF03	; select sound out
						anda	#$F7	; reset mux bit
						sta		$FF03	; store
						lda		$FF23	; Get PIA
						ora		#$08	; Get 6 bit sound enable
						sta		$FF23	; Store	
						rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of bots
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotSound				fdb		$0001	; Repeat
						fcb		$01		; Delay
						fdb		$A85C	; Start Address			
						fdb		$A880	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of shooting
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ShootSound				fdb		$0002	; Repeat
						fcb		$01		; Delay
						fdb		$A85C	; Start Address
						fdb		$A89C	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of a bot dying
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
BotDyingSound			fdb		$0002	; Repeat
						fcb		$01		; Delay
						fdb		$B85C	; Start Address
						fdb		$B89C	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of an ammo box on screen
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AmmoAvailableSound		fdb		$0002	; Repeat
						fcb		$01		; Delay
						fdb		$A88C	; Start Address
						fdb		$A89C	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of the blob stealing or an ammo box picked up
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
AmmoPickupSound
BlobSound				fdb		$0005	; Repeat
						fcb		$01		; Delay
						fdb		$A85C	; Start Address
						fdb		$A89C	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of the man dying
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
ManDyingSound			fdb		$0005	; Repeat
						fcb		$01		; Delay
						fdb		$B85C	; Start Address
						fdb		$B89C	; End Address

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Table for the sound of the trap door appearing
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TrapDoorSound			fdb		$0004	; Repeat
						fcb		$01		; Delay
						fdb		$A85C	; Start Address
						fdb		$A87C	; End Address
