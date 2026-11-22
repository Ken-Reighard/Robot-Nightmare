;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Movement Struct
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
Move						STRUCT
Direction				rmb		4
ReverseDirection		rmb		4
WallXOffset				rmb		4
WallYOffset				rmb		4
BulletWallXOffset		rmb		4
BulletWallYOffset		rmb		4
DistanceXOffset			rmb		4
DistanceYOffset			rmb		4
Face					rmb		4
ManSetXDeltaMsb			rmb		4
ManSetXDeltaLsb			rmb		4
ManSetYDeltaMsb			rmb		4
ManSetYDeltaLsb			rmb		4
BotSetXDeltaMsb			rmb		4
BotSetXDeltaLsb			rmb		4
BotSetYDeltaMsb			rmb		4
BotSetYDeltaLsb			rmb		4
MonsterSetXDeltaMsb		rmb		4
MonsterSetXDeltaLsb		rmb		4
MonsterSetYDeltaMsb		rmb		4
MonsterSetYDeltaLsb		rmb		4
BulletSetXDeltaMsb		rmb		4
BulletSetXDeltaLsb		rmb		4
BulletSetYDeltaMsb		rmb		4
BulletSetYDeltaLsb		rmb		4
							ENDSTRUCT
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Movement Table
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
MovementTable
						fcb		ObjMoveLeft,ObjMoveRight,ObjMoveUp,ObjMoveDown
						fcb		ObjMoveRight,ObjMoveLeft,ObjMoveDown,ObjMoveUp
						fcb		ObjMoveLeftXOffset,ObjMoveRightXOffset,$00,$00
						fcb		$00,$00,ObjMoveUpYOffset,ObjMoveDownYOffset
						fcb		BulletMoveLeftXOffset,BulletMoveRightXOffset,$00,$00
						fcb		$00,$00,BulletMoveUpYOffset,BulletMoveDownYOffset
						fcb		BotDistLeftXOffset,BotDistRightXOffset,$00,$00
						fcb		$00,$00,BotDistUpYOffset,BotDistDownYOffset
						fcb		ObjFaceLeft,ObjFaceRight,ObjFaceLeave,ObjFaceLeave
						fcb		$FF,$00,$00,$00
						fcb		ManXVelocityLeft,ManXVelocityRight,$00,$00
						fcb		$00,$00,$FF,$00
						fcb		$00,$00,ManYVelocityUp,ManYVelocityDown
						fcb		$FF,$00,$00,$00
						fcb		Bot0VelocityLeft,Bot0VelocityRight,$00,$00
						fcb		$00,$00,$FF,$00
						fcb		$00,$00,BotYVelocityUp,BotYVelocityDown
						fcb		$FF,$00,$00,$00
						fcb		MonsterXVelocityLeft,MonsterXVelocityRight,$00,$00
						fcb		$00,$00,$FF,$00
						fcb		$00,$00,MonsterYVelocityUp,MonsterYVelocityDown
						fcb		$FF,$00,$00,$00
						fcb		BulletXVelocityLeft,BulletXVelocityRight,$00,$00
						fcb		$00,$00,$FF,$00
						fcb		$00,$00,BulletYVelocityUp,BulletYVelocityDown
MovementTableNumRecs	equ		4
