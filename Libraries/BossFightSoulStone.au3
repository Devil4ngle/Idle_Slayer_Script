#include-once
#include "Common.au3"

; #FUNCTION# ====================================================================================================================
; Description ...: Soul Stone Guardian EX boss fight.
;                  Phase 1: hold Space and spam Up (jump/shoot) until the black phase-2 banner appears.
;                  Phase 2: handled by SoulStonePhase2().
; ===============================================================================================================================
Func BossBattleSoulStone()
	; Remove AutoIt's default key delays so inputs are sent as fast as possible
	Local $iOldKeyDownDelay = AutoItSetOption("SendKeyDownDelay", 0)
	Local $iOldKeyDelay = AutoItSetOption("SendKeyDelay", 0)

	WriteInLogs("Start of BossFight SoulStone")
	ControlFocus("Idle Slayer", "", "")

	; Make sure no keys are left held down from before
	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(50)

	; Timers used to check for the end of the fight
	Local $iPhase = 1
	Local $iTimer = 150
	Local $hTime = TimerInit()
	Global $hTimeEndBoss = TimerInit()

	; State for the Up-arrow spam (non-blocking press/release cycle)
	Local $hKeyTimer = TimerInit()
	Local $bKeyPressed = False

	; === Phase 1: full DPS ===
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	While 1
		; --- Up-arrow spam: hold for 55 ms (jump height), release for 10 ms, repeat ---
		If Not $bKeyPressed And TimerDiff($hKeyTimer) >= 10 Then
			; Key has been released for 10 ms: press it
			ControlSend("Idle Slayer", "", "", "{Up down}")
			$bKeyPressed = True
			$hKeyTimer = TimerInit() ; Start timing the hold
		ElseIf $bKeyPressed And TimerDiff($hKeyTimer) >= 55 Then
			; Key has been held for 55 ms: release it
			ControlSend("Idle Slayer", "", "", "{Up up}")
			$bKeyPressed = False
			$hKeyTimer = TimerInit() ; Start timing the release
		EndIf

		; --- Black banner at the top = phase 2 is starting ---
		If $iPhase == 1 Then
			PixelSearch(500, 48, 1000, 60, 0x151515, 3)
			If Not @error Then
				Do
					ControlSend("Idle Slayer", "", "", "{Up}")
					Sleep(50)
					PixelSearch(500, 48, 1000, 60, 0x151515, 3)
				Until @error

				ControlSend("Idle Slayer", "", "", "{SPACE up}")
				ControlSend("Idle Slayer", "", "", "{Up up}")
				Sleep(50)

				SoulStonePhase2($hTimeEndBoss)

				AutoItSetOption("SendKeyDownDelay", $iOldKeyDownDelay)
				AutoItSetOption("SendKeyDelay", $iOldKeyDelay)
				ExitLoop
			EndIf
		EndIf

		; --- Every 150 ms, check whether the fight ended during phase 1 ---
		If $iPhase == 1 And $iTimer < TimerDiff($hTime) Then
			; Won (phase 1)
			PixelSearch(835, 477, 835, 477, 0xFD3169)
			If Not @error Then
				SoulStoneReleaseKeys()
				Sleep(500)
				MouseClick('left', 615, 563)
				WriteInLogs("SoulStone Won")
				AutoItSetOption("SendKeyDownDelay", $iOldKeyDownDelay)
				AutoItSetOption("SendKeyDelay", $iOldKeyDelay)
				ExitLoop 1
			EndIf

			; Lost (phase 1): click the exit button
			PixelSearch(750, 560, 770, 600, 0xAF0000)
			If Not @error Then
				SoulStoneReleaseKeys()
				Sleep(500)
				MouseClick('left', 760, 580)
				WriteInLogs("Soul Stone Lost (Phase 1)")
				AutoItSetOption("SendKeyDownDelay", $iOldKeyDownDelay)
				AutoItSetOption("SendKeyDelay", $iOldKeyDelay)
				ExitLoop 1
			EndIf

			; Timed out after 200 s (phase 1)
			If 200000 < TimerDiff($hTimeEndBoss) Then
				SoulStoneReleaseKeys()
				WriteInLogs("Soul Stone Lost or Timed Out (Phase 1)")
				AutoItSetOption("SendKeyDownDelay", $iOldKeyDownDelay)
				AutoItSetOption("SendKeyDelay", $iOldKeyDelay)
				ExitLoop 1
			EndIf

			$hTime = TimerInit()
		EndIf
	WEnd
EndFunc   ;==>BossBattleSoulStone

; #FUNCTION# ====================================================================================================================
; Description ...: Soul Stone phase 2. The boss alternates between charges and stone attacks:
;                  attack in bursts, pause to bait the next attack, dodge it by jumping when a stone
;                  (or the boss) is detected, then repeat. Ends with full DPS until the fight is over.
; ===============================================================================================================================
Func SoulStonePhase2($hTimeEndBoss)
	Local $hTimerCharge12
	Local $bStoneDetected = False
	Local $bHighJump = False

	; ===========================================
	; Charges 1 and 2: attack for exactly 9 s
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")
	$hTimerCharge12 = TimerInit()
	While TimerDiff($hTimerCharge12) < 9000
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")
		Sleep(50)
	WEnd

	; Stop attacking to bait the next attack
	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(1000)

	; Wait for the boss's stone and jump over it
	While 1
		$bStoneDetected = False

		; High stone
		PixelSearch(626, 150, 757, 176, 0x585858, 10)
		If Not @error Then $bStoneDetected = True

		; Low stone
		If Not $bStoneDetected Then
			PixelSearch(626, 350, 757, 550, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		If $bStoneDetected Then
			ControlSend("Idle Slayer", "", "", "{Up down}")
			Sleep(45)
			ControlSend("Idle Slayer", "", "", "{Up up}")
			ExitLoop
		EndIf
		Sleep(5)
	WEnd

	; ===========================================
	; Charge 3: attack for 4.15 s, then bait for 1 s
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	Local $hTimerCharge3 = TimerInit()
	While TimerDiff($hTimerCharge3) < 4150
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")
		Sleep(50)
	WEnd

	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(1000)

	While 1
		$bStoneDetected = False
		$bHighJump = False

		; [Priority 1] Frontal attack at mid height -> needs a high jump
		PixelSearch(774, 250, 790, 350, 0x585858, 10)
		Local $iErrMid1 = @error
		PixelSearch(774, 250, 790, 350, 0x262626, 10)
		Local $iErrMid2 = @error
		PixelSearch(774, 250, 790, 350, 0xB2B2B2, 10)
		Local $iErrMid3 = @error
		If $iErrMid1 == 0 Or $iErrMid2 == 0 Or $iErrMid3 == 0 Then
			$bStoneDetected = True
			$bHighJump = True
		EndIf

		; [Priority 2] High stone
		If Not $bStoneDetected Then
			PixelSearch(626, 150, 757, 176, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 2] Low stone
		If Not $bStoneDetected Then
			PixelSearch(626, 350, 757, 550, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 3] Yellow boss charging
		If Not $bStoneDetected Then
			PixelSearch(600, 330, 750, 430, 0xFFDF73, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		If $bStoneDetected Then
			ControlSend("Idle Slayer", "", "", "{Up down}")
			If $bHighJump Then
				Sleep(180) ; Long hold = high jump
			Else
				Sleep(45)
			EndIf
			ControlSend("Idle Slayer", "", "", "{Up up}")

			Sleep(500)
			ExitLoop
		EndIf
		Sleep(5)
	WEnd

	; ===========================================
	; Charge 4: attack for 3.7 s (about 5 jumps)
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	Local $hTimerCharge4 = TimerInit()
	While TimerDiff($hTimerCharge4) < 3700
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")
		Sleep(50)
	WEnd

	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(1000)

	While 1
		$bStoneDetected = False
		$bHighJump = False

		; [Priority 1] Frontal attack at mid height -> needs a high jump
		PixelSearch(774, 250, 790, 350, 0x585858, 10)
		Local $iErrMid1C4 = @error
		PixelSearch(774, 250, 790, 350, 0x262626, 10)
		Local $iErrMid2C4 = @error
		PixelSearch(774, 250, 790, 350, 0xB2B2B2, 10)
		Local $iErrMid3C4 = @error
		If $iErrMid1C4 == 0 Or $iErrMid2C4 == 0 Or $iErrMid3C4 == 0 Then
			$bStoneDetected = True
			$bHighJump = True
		EndIf

		; [Priority 2] High stone
		If Not $bStoneDetected Then
			PixelSearch(626, 150, 757, 176, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 2] Low stone
		If Not $bStoneDetected Then
			PixelSearch(626, 350, 757, 550, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 3] Yellow boss charging
		If Not $bStoneDetected Then
			PixelSearch(450, 330, 590, 430, 0xFFDF73, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		If $bStoneDetected Then
			ControlSend("Idle Slayer", "", "", "{Up down}")
			If $bHighJump Then
				Sleep(180) ; Long hold = high jump
			Else
				Sleep(45)
			EndIf
			ControlSend("Idle Slayer", "", "", "{Up up}")
			Sleep(500)
			ExitLoop
		EndIf
		Sleep(5)
	WEnd

	; ===========================================
	; Charge 5: attack for 3.7 s (about 5 jumps)
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	Local $hTimerCharge5 = TimerInit()
	While TimerDiff($hTimerCharge5) < 3700
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")
		Sleep(50)
	WEnd

	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(1000)

	While 1
		$bStoneDetected = False
		$bHighJump = False

		; [Priority 1] Frontal attack at mid height -> needs a high jump
		PixelSearch(774, 250, 790, 350, 0x585858, 10)
		Local $iErrMid1C5 = @error
		PixelSearch(774, 250, 790, 350, 0x262626, 10)
		Local $iErrMid2C5 = @error
		PixelSearch(774, 250, 790, 350, 0xB2B2B2, 10)
		Local $iErrMid3C5 = @error

		If $iErrMid1C5 == 0 Or $iErrMid2C5 == 0 Or $iErrMid3C5 == 0 Then
			$bStoneDetected = True
			$bHighJump = True
		EndIf

		; [Priority 2] High stone
		If Not $bStoneDetected Then
			PixelSearch(626, 150, 757, 176, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 2] Low stone
		If Not $bStoneDetected Then
			PixelSearch(626, 350, 757, 550, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 3] Yellow boss charging
		If Not $bStoneDetected Then
			PixelSearch(450, 330, 590, 430, 0xFFDF73, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		If $bStoneDetected Then
			ControlSend("Idle Slayer", "", "", "{Up down}")
			If $bHighJump Then
				Sleep(180) ; Long hold = high jump
			Else
				Sleep(45)
			EndIf
			ControlSend("Idle Slayer", "", "", "{Up up}")
			Sleep(500)
			ExitLoop
		EndIf
		Sleep(5)
	WEnd

	; ===========================================
	; Charge 6: attack for 3.7 s (about 5 jumps)
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	Local $hTimerCharge6 = TimerInit()
	While TimerDiff($hTimerCharge6) < 3700
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")
		Sleep(50)
	WEnd

	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
	Sleep(1000)

	While 1
		$bStoneDetected = False
		$bHighJump = False

		; [Priority 1] Frontal attack at mid height -> needs a high jump
		PixelSearch(774, 250, 790, 350, 0x585858, 10)
		Local $iErrMid1C6 = @error
		PixelSearch(774, 250, 790, 350, 0x262626, 10)
		Local $iErrMid2C6 = @error
		PixelSearch(774, 250, 790, 350, 0xB2B2B2, 10)
		Local $iErrMid3C6 = @error

		If $iErrMid1C6 == 0 Or $iErrMid2C6 == 0 Or $iErrMid3C6 == 0 Then
			$bStoneDetected = True
			$bHighJump = True
		EndIf

		; [Priority 2] High stone
		If Not $bStoneDetected Then
			PixelSearch(626, 150, 757, 176, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 2] Low stone
		If Not $bStoneDetected Then
			PixelSearch(626, 350, 757, 550, 0x585858, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		; [Priority 3] Yellow boss charging
		If Not $bStoneDetected Then
			PixelSearch(450, 330, 590, 430, 0xFFDF73, 10)
			If Not @error Then $bStoneDetected = True
		EndIf

		If $bStoneDetected Then
			ControlSend("Idle Slayer", "", "", "{Up down}")
			If $bHighJump Then
				Sleep(180) ; Long hold = high jump
			Else
				Sleep(45)
			EndIf
			ControlSend("Idle Slayer", "", "", "{Up up}")
			Sleep(500)
			ExitLoop
		EndIf
		Sleep(5)
	WEnd

	; ===========================================
	; Final stage: full DPS to finish with an "Excellent" rating
	; ===========================================
	ControlSend("Idle Slayer", "", "", "{SPACE down}")

	While 1
		ControlSend("Idle Slayer", "", "", "{Up down}")
		Sleep(45)
		ControlSend("Idle Slayer", "", "", "{Up up}")

		; --- Check for the end of the fight on every iteration ---
		; Won (phase 2)
		PixelSearch(835, 477, 835, 477, 0xFD3169)
		If Not @error Then
			SoulStoneReleaseKeys()
			Sleep(500)
			MouseClick('left', 615, 563)
			WriteInLogs("SoulStone Won")
			ExitLoop
		EndIf

		; Lost (phase 2): click the exit button
		PixelSearch(750, 560, 770, 600, 0xAF0000)
		If Not @error Then
			SoulStoneReleaseKeys()
			Sleep(500)
			MouseClick('left', 760, 580)
			WriteInLogs("Soul Stone Lost (Phase 2)")
			ExitLoop
		EndIf

		; Timed out after 200 s (phase 2)
		If 200000 < TimerDiff($hTimeEndBoss) Then
			SoulStoneReleaseKeys()
			WriteInLogs("Soul Stone Lost or Timed Out (Phase 2)")
			ExitLoop
		EndIf
	WEnd
EndFunc   ;==>SoulStonePhase2

; Release every key held during the fight
Func SoulStoneReleaseKeys()
	ControlSend("Idle Slayer", "", "", "{SPACE up}")
	ControlSend("Idle Slayer", "", "", "{Up up}")
EndFunc   ;==>SoulStoneReleaseKeys
