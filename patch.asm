; Build params: ------------------------------------------------------------------------------

CHEATS				set 0
CDDA_AUDIO			set 1
CDDA_EXTENDED_PCE	set 0
CDDA_EXTENDED_PS1	set 0
FIX_INTRO			set 1

	if CDDA_EXTENDED_PCE&CDDA_AUDIO
CDDA_TRACKS set 13
	else if CDDA_EXTENDED_PS1&CDDA_AUDIO
CDDA_TRACKS set 17
	endif

; Constants: ---------------------------------------------------------------------------------
	MD_PLUS_OVERLAY_PORT:			equ $0003F7FA
	MD_PLUS_CMD_PORT:				equ $0003F7FE
	MD_PLUS_RESPONSE_PORT:			equ $0003F7FC

	RESET_VECTOR_ORIGINAL:			equ $000D5D80

	OFFSET_RESET_VECTOR:					equ $00000004
	OFFSET_CREDITS_RESET:					equ $000D61DA
	OFFSET_DAMAGE_CALC_FUNCTION:			equ $000D7172
	OFFSET_INTRO_SCENE_SWAP_FUNCTION:		equ $000F8362
	OFFSET_PLAY_FUNCTION:					equ $00100A44
	OFFSET_FADEOUT_FUNCTION:				equ $00100B62
	OFFSET_PAUSE_FUNCTION:					equ $001011F8
	OFFSET_UNPAUSE_FUNCTION:				equ $0010129A
	OFFSET_SPAWN_ENEMY_FUNCTION:			equ $001251B8
	OFFSET_GENERATOR_EXPLOSION_HANDLER:		equ $00125770
	OFFSET_SOUND_TEST_INCREASE_TRACK:		equ $00126466
	OFFSET_SOUND_TEST_DECREASE_TRACK:		equ $0012644E
	OFFSET_MAX_TRACK_CHECK_SOUND_TEST:		equ $0012645C
	OFFSET_MIN_TRACK_CHECK_SOUND_TEST:  	equ $00126454
	OFFSET_SOUND_TEST_TEXT_SWITCHER:		equ $00126768

	RAM_CURRENT_LEVEL:				equ $B817
	RAM_ENEMY_ONE:					equ $C9A0
	RAM_GENERATOR_EXPLOSION_TIMER:	equ $C9B4
	RAM_ENEMY_ONE_HP:				equ $D0FC
	RAM_MUSIC_TRACK:				equ $F5C4

	TRACK_01:						equ $00  ; 01 - Mad Dog 			(Stage 1)
	TRACK_02:						equ $01  ; 02 - sKILL				(Stage 4)
	TRACK_03:						equ $02  ; 03 - Encounter			(Stage 3)
	TRACK_04:						equ $03  ; 04 - Mad Stalker			(Stage 2)
	TRACK_05:						equ $04  ; 05 - On Tactics 	 		(Stage 5)
	TRACK_06:						equ $05  ; 06 - Boiling Point 		(Stage 6 / Boss [1 for PS1, all for PCE])
	TRACK_07:						equ $06  ; 07 - Crash Beat			(Last Boss)
	TRACK_08:						equ $07  ; 08 - Artemis City 2142 	(Opening 1) 
	TRACK_09:						equ $08  ; 09 - Aftermath			(Stage 3 end cutscene - Missing in PCE sountrack?)
	TRACK_10:						equ $09  ; 10 - A Solution			(Ending) 
	TRACK_11:						equ $0A  ; 11 - Omega Drivin'		(Player Select)
	TRACK_STOP:						equ $0B
	; Extended version tracks:
	TRACK_12:						equ $0C  ; 12 - Climax				[Stage 6-1]
	TRACK_13:						equ $0D  ; 13 - Core/Escape 		[Boss 6 for PS1, Stage 6-2 for PCE]
	TRACK_14:						equ $0E	 ; 14 - Rising Dog			[Boss 2][PS1 only]
	TRACK_15:						equ $0F	 ; 15 - Silpheed			[Boss 3][PS1 only]
	TRACK_16:						equ $10	 ; 16 - Prisoner Beta		[Boss 4][PS1 only]
	TRACK_17:						equ $11	 ; 17 - Kamui				[Boss 5][PS1 only]

; Overrides: ---------------------------------------------------------------------------------

	if CDDA_AUDIO
		org OFFSET_RESET_VECTOR
		dc.l DETOUR_RESET_VECTOR
	endif

	if CDDA_AUDIO
		org OFFSET_CREDITS_RESET
		jmp DETOUR_RESET_VECTOR

		org OFFSET_PLAY_FUNCTION
		jsr DETOUR_PLAY_TRACK_FUNCTION

		org OFFSET_FADEOUT_FUNCTION
		jmp DETOUR_FADEOUT_FUNCTION

		org OFFSET_PAUSE_FUNCTION
		jmp DETOUR_PAUSE_TRACK_FUNCTION

		org OFFSET_UNPAUSE_FUNCTION
		jmp DETOUR_UNPAUSE_TRACK_FUNCTION
	endif

	if CDDA_EXTENDED_PCE&CDDA_AUDIO
		org OFFSET_GENERATOR_EXPLOSION_HANDLER
		jsr DETOUR_GENERATOR_EXPLOSION_HANDLER
	endif

	if CDDA_EXTENDED_PS1&CDDA_AUDIO
		org OFFSET_SPAWN_ENEMY_FUNCTION
		jsr DETOUR_SPAWN_ENEMY_FUNCTION
	endif

	if CHEATS
		org OFFSET_DAMAGE_CALC_FUNCTION
		jsr DETOUR_DAMAGE_CALC_FUNCTION
	endif

	if FIX_INTRO
		org OFFSET_INTRO_SCENE_SWAP_FUNCTION
		jsr DETOUR_CLEAR_SPRITES
	endif

	if((CDDA_EXTENDED_PS1|CDDA_EXTENDED_PCE)&CDDA_AUDIO)
		org OFFSET_SOUND_TEST_INCREASE_TRACK
		jmp DETOUR_SOUND_TEST_INCREASE_TRACK 

		org OFFSET_SOUND_TEST_DECREASE_TRACK
		jmp DETOUR_SOUND_TEST_DECREASE_TRACK

		org OFFSET_MAX_TRACK_CHECK_SOUND_TEST
		jsr DETOUR_MAX_TRACK_CHECK_SOUND_TEST

		org OFFSET_MIN_TRACK_CHECK_SOUND_TEST
		move.w #TRACK_STOP,RAM_MUSIC_TRACK.w

		org OFFSET_SOUND_TEST_TEXT_SWITCHER
		jsr DETOUR_SOUND_TEST_TEXT_SWITCHER
	endif

; Detours: -----------------------------------------------------------------------------------

	org $001FBD90

	if FIX_INTRO
DETOUR_CLEAR_SPRITES									; Clear buggy sprites during last intro scene
		move.w #$8F08,$C00004
		move.l #$50000000,$C00004
		move.w #$0,$C00000
		move.w #$0,$C00000
		move.w #$8F02,$C00004
		lea $ff0000.l,A1
		rts
	endif

	if CDDA_AUDIO
DETOUR_RESET_VECTOR
		move.w	#$1300,D0								; Move MD+ stop command into d1
		jsr		WRITE_MD_PLUS_FUNCTION
		incbin	"intro.bin"								; Show MD+ intro screen
		jmp		RESET_VECTOR_ORIGINAL					; Return to game's original entry point
	endif

	if((CDDA_EXTENDED_PS1|CDDA_EXTENDED_PCE)&CDDA_AUDIO)

DETOUR_MAX_TRACK_CHECK_SOUND_TEST
		cmpi.w #CDDA_TRACKS,RAM_MUSIC_TRACK.w		; If the player increments on the max track, go to 
		bne .notMaxTrack							; TRACK_STOP ($0B) instead of back to the start of the track.
		move.w #TRACK_STOP,RAM_MUSIC_TRACK.w
		ADDQ.L #4,SP     							; Skip to parent parent function call
		rts
.notMaxTrack
		cmpi.w #TRACK_STOP,RAM_MUSIC_TRACK.w		; If the player increments on TRACK_STOP ($0B), go back to the start.
		rts

DETOUR_SOUND_TEST_DECREASE_TRACK
		cmpi.w #TRACK_STOP,RAM_MUSIC_TRACK.w
		bne .notStopTrack1
		move.w #CDDA_TRACKS,RAM_MUSIC_TRACK.w		; If the player decrements on TRACK_STOP ($0B), go back to the max track.
		rts
.notStopTrack1
		subq.w #$1,RAM_MUSIC_TRACK.w
		cmpi.w #TRACK_STOP,RAM_MUSIC_TRACK.w
		bne .notStopTrack2							; If the player decrements and would afterwards land on TRACK_STOP ($0B),
		subi.w #$1,RAM_MUSIC_TRACK.w				; skip over it and go to TRACK_11 ($A) instead.
.notStopTrack2
		rts

DETOUR_SOUND_TEST_INCREASE_TRACK
		addq.w #$1,RAM_MUSIC_TRACK.w
		cmpi.w #TRACK_STOP,RAM_MUSIC_TRACK.w
		bne .notStopTrack							; If the player increments and would afterwards land on TRACK_STOP ($0B),
		addi.w #$1,RAM_MUSIC_TRACK.w				; skip over it and go to TRACK_12 ($C) instead.
.notStopTrack
		rts

DETOUR_SOUND_TEST_TEXT_SWITCHER
		lea TRACKS,A0
		asl #3,D2
		add.l D2,A0
		rts
	endif

	if CDDA_EXTENDED_PS1&CDDA_AUDIO
DETOUR_SPAWN_ENEMY_FUNCTION
		move.l $B870.w,RAM_ENEMY_ONE.w
		cmpi.l #$1928,RAM_ENEMY_ONE.w
		bne .notGenerator
		move.w #TRACK_13,RAM_MUSIC_TRACK.w
		move.w D0,-(A7)
		jsr DETOUR_PLAY_TRACK_FUNCTION
		move.w (A7)+,D0
.notGenerator
		rts
	endif

	if CDDA_EXTENDED_PCE&CDDA_AUDIO
DETOUR_GENERATOR_EXPLOSION_HANDLER:
		moveq #$01,D4
		cmp.l RAM_GENERATOR_EXPLOSION_TIMER.w,D4
		bne .notExplosionStart
		jsr DETOUR_FADEOUT_FUNCTION
.notExplosionStart
		moveq #$7A,D4
		cmp.l RAM_GENERATOR_EXPLOSION_TIMER.w,D4
		bne .notExplosionEnd
		move.w #TRACK_13,RAM_MUSIC_TRACK.w
		move.w D0,-(A7)
		jsr DETOUR_PLAY_TRACK_FUNCTION
		move.w (A7)+,D0
		cmp.l RAM_GENERATOR_EXPLOSION_TIMER.w,D4
.notExplosionEnd
		rts
	endif

	if CDDA_AUDIO

DETOUR_FADEOUT_FUNCTION:
		move.w D0,-(A7)
		move.w	#$134B,D0
		jsr WRITE_MD_PLUS_FUNCTION
		move.w (A7)+,D0
		rts

DETOUR_PAUSE_TRACK_FUNCTION:
		move.w D0,-(A7)
		move.w	#$1300,D0
		jsr WRITE_MD_PLUS_FUNCTION
		move.w (A7)+,D0
		rts

DETOUR_UNPAUSE_TRACK_FUNCTION:
		move.w D0,-(A7)
		move.w	#$1400,D0
		jsr WRITE_MD_PLUS_FUNCTION
		move.w (A7)+,D0
		rts
	endif

	if CHEATS
DETOUR_DAMAGE_CALC_FUNCTION:
		cmpi.l #$0,D0
		bne .is_enemy
		rts
.is_enemy
		moveq #$FFFFFFFF,D1
		move.l D1,(A0,D0.l)
		rts
	endif

	if CDDA_AUDIO
DETOUR_PLAY_TRACK_FUNCTION:
		move.w RAM_MUSIC_TRACK.w,D1
		cmpi.b #TRACK_STOP,D1
		bne .is_playable_track
		jsr DETOUR_PAUSE_TRACK_FUNCTION
		bra .play_function_end
.is_playable_track
		if CDDA_EXTENDED_PS1|CDDA_EXTENDED_PCE
			cmpi.b #TRACK_06,D1
			bne .notTrackSix
		if CDDA_EXTENDED_PCE
			cmpi.b #$6,RAM_CURRENT_LEVEL.w
			bne .notLevelSix
			move.b #TRACK_12,D1
		else if CDDA_EXTENDED_PS1
			move.b RAM_CURRENT_LEVEL.w,D1
			subi.b #$1,D1
.here
			move.b (BOSS_TRACK_LIST-.here-$2,PC,D1),D1
		endif
.notLevelSix
.notTrackSix
		endif
		cmpi.b #TRACK_12,D1								; Since internally STOP is track 12 and within the CUE the extended
		bge .doNotIncrement								; tracks start at 12, do not increment for them.
		addi.b #$1,D1									; Track indexing needs to start at 1 for MD+
.doNotIncrement
		move.w #$1200,D0
		or.w D1,D0
		jsr WRITE_MD_PLUS_FUNCTION
.play_function_end
		move.w #(TRACK_STOP<<2),D0
		rts

	endif

; Data: --------------------------------------------------------------------------------------

	if CDDA_EXTENDED_PS1
BOSS_TRACK_LIST
		dc.b TRACK_06, TRACK_14, TRACK_15, TRACK_16, TRACK_17, TRACK_12
	endif

TRACKS
	if((CDDA_EXTENDED_PS1|CDDA_EXTENDED_PCE)&CDDA_AUDIO)
		dc.b '000001', $20, $00
		dc.b '000002', $20, $00
		dc.b '000003', $20, $00
		dc.b '000004', $20, $00
		dc.b '000005', $20, $00
		dc.b '000006', $20, $00
		dc.b '000007', $20, $00
		dc.b '000008', $20, $00
		dc.b '000009', $20, $00
		dc.b '000010', $20, $00
		dc.b '000011', $20, $00
		dc.b 'STOP  ', $20, $00
		dc.b '000012', $20, $00
		dc.b '000013', $20, $00
	endif
	if(CDDA_EXTENDED_PS1&CDDA_AUDIO)
		dc.b '000014', $20, $00
		dc.b '000015', $20, $00
		dc.b '000016', $20, $00
		dc.b '000017', $20, $00
	endif

; Helper Functions: --------------------------------------------------------------------------

	if CDDA_AUDIO
WRITE_MD_PLUS_FUNCTION:
		move.w  #$CD54,(MD_PLUS_OVERLAY_PORT)			; Open interface
		move.w  D0,(MD_PLUS_CMD_PORT)					; Send command to interface
		move.w  #$0000,(MD_PLUS_OVERLAY_PORT)			; Close interface
		rts
	endif