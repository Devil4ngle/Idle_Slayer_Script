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

	WriteInLogs($sLogSoulStoneStart)
	ControlFocus($sGameWindow, "", "")

	; Make sure no keys are left held down from before
	ControlSend($sGameWindow, "", "", "{SPACE up}")
	ControlSend($sGameWindow, "", "", "{Up up}")
	Sleep(50)

	; Timers used to check for the end of the fight
	Local $iPhase = 1
	Local $iTimer = 150
	Local $hTime = TimerInit()
	Local $hTimeEndBoss = TimerInit()

	; State for the Up-arrow spam (non-blocking press/release cycle)
	Local $hKeyTimer = TimerInit()
	Local $bKeyPressed = False

	; === Phase 1: full DPS ===
	ControlSend($sGameWindow, "", "", "{SPACE down}")

	While 1
		; --- Up-arrow spam: hold for 55 ms (jump height), release for 10 ms, repeat ---
		; Space is also released and pressed again on every Up press and release: each fresh Space press fires an
		; extra arrow, so phase 1 ends about 10 seconds sooner than with Space only held down (found by Tsew).
		If Not $bKeyPressed And TimerDiff($hKeyTimer) >= 10 Then
			; Key has been released for 10 ms: press it
			ControlSend($sGameWindow, "", "", "{Up down}")
			$bKeyPressed = True
			$hKeyTimer = TimerInit() ; Start timing the hold
			SoulStoneTapSpace()
		ElseIf $bKeyPressed And TimerDiff($hKeyTimer) >= 55 Then
			; Key has been held for 55 ms: release it
			ControlSend($sGameWindow, "", "", "{Up up}")
			$bKeyPressed = False
			$hKeyTimer = TimerInit() ; Start timing the release
			SoulStoneTapSpace()
		EndIf

		; --- Black banner at the top = phase 2 is starting ---
		If $iPhase == 1 Then
			PixelSearch(500, 48, 1000, 60, 0x151515, 3)
			If Not @error Then
				Do
					ControlSend($sGameWindow, "", "", "{Up}")
					Sleep(50)
					PixelSearch(500, 48, 1000, 60, 0x151515, 3)
				Until @error

				ControlSend($sGameWindow, "", "", "{SPACE up}")
				ControlSend($sGameWindow, "", "", "{Up up}")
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
				WriteInLogs($sLogSoulStoneWon)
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
				WriteInLogs($sLogSoulStoneLostPhase1)
				AutoItSetOption("SendKeyDownDelay", $iOldKeyDownDelay)
				AutoItSetOption("SendKeyDelay", $iOldKeyDelay)
				ExitLoop 1
			EndIf

			; Timed out after 200 s (phase 1)
			If 200000 < TimerDiff($hTimeEndBoss) Then
				SoulStoneReleaseKeys()
				WriteInLogs($sLogSoulStoneTimeoutPhase1)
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
	; Charges 1 and 2: attack for exactly 9 s, then jump over the boss's stone
	SoulStoneAttackBurst(9000)
	SoulStoneDodgeStone()

	; Charge 3: attack for 4.15 s, then dodge (the boss charges from further right this time)
	SoulStoneAttackBurst(4150)
	SoulStoneDodgeAttack(600, 750)

	; Charges 4 to 6: attack for 3.7 s (about 5 jumps), then dodge
	For $iCharge = 4 To 6
		SoulStoneAttackBurst(3700)
		SoulStoneDodgeAttack(450, 590)
	Next

	; ===========================================
	; Final stage: full DPS to finish with an "Excellent" rating
	; ===========================================
	ControlSend($sGameWindow, "", "", "{SPACE down}")

	While 1
		ControlSend($sGameWindow, "", "", "{Up down}")
		Sleep(45)
		ControlSend($sGameWindow, "", "", "{Up up}")

		; --- Check for the end of the fight on every iteration ---
		; Won (phase 2)
		PixelSearch(835, 477, 835, 477, 0xFD3169)
		If Not @error Then
			SoulStoneReleaseKeys()
			Sleep(500)
			MouseClick('left', 615, 563)
			WriteInLogs($sLogSoulStoneWon)
			ExitLoop
		EndIf

		; Lost (phase 2): click the exit button
		PixelSearch(750, 560, 770, 600, 0xAF0000)
		If Not @error Then
			SoulStoneReleaseKeys()
			Sleep(500)
			MouseClick('left', 760, 580)
			WriteInLogs($sLogSoulStoneLostPhase2)
			ExitLoop
		EndIf

		; Timed out after 200 s (phase 2)
		If 200000 < TimerDiff($hTimeEndBoss) Then
			SoulStoneReleaseKeys()
			WriteInLogs($sLogSoulStoneTimeoutPhase2)
			ExitLoop
		EndIf
	WEnd
EndFunc   ;==>SoulStonePhase2

; Release every key held during the fight
Func SoulStoneReleaseKeys()
	ControlSend($sGameWindow, "", "", "{SPACE up}")
	ControlSend($sGameWindow, "", "", "{Up up}")
EndFunc   ;==>SoulStoneReleaseKeys

; Holds Space and spams Up (jump/shoot) for $iDuration ms, then stops attacking for 1 s to bait the next attack
Func SoulStoneAttackBurst($iDuration)
	ControlSend($sGameWindow, "", "", "{SPACE down}")
	Local $hTimer = TimerInit()
	While TimerDiff($hTimer) < $iDuration
		ControlSend($sGameWindow, "", "", "{Up down}")
		Sleep(45)
		ControlSend($sGameWindow, "", "", "{Up up}")
		Sleep(50)
	WEnd
	SoulStoneReleaseKeys()
	Sleep(1000)
EndFunc   ;==>SoulStoneAttackBurst

; Waits for the boss's stone (high or low) and jumps over it
Func SoulStoneDodgeStone()
	While Not SoulStoneStoneVisible()
		Sleep(5)
	WEnd
	SoulStoneJump(45)
EndFunc   ;==>SoulStoneDodgeStone

; Waits for the next attack and dodges it:
;   [Priority 1] frontal attack at mid height                       -> high jump
;   [Priority 2] high or low stone                                   -> normal jump
;   [Priority 3] yellow boss charging between $iBossLeft/$iBossRight -> normal jump
Func SoulStoneDodgeAttack($iBossLeft, $iBossRight)
	While 1
		If SoulStoneFrontalAttack() Then
			SoulStoneJump(180) ; Long hold = high jump
			ExitLoop
		EndIf
		If SoulStoneStoneVisible() Or SoulStoneBossCharging($iBossLeft, $iBossRight) Then
			SoulStoneJump(45)
			ExitLoop
		EndIf
		Sleep(5)
	WEnd
	Sleep(500)
EndFunc   ;==>SoulStoneDodgeAttack

; True if a stone is flying in, high or low
Func SoulStoneStoneVisible()
	PixelSearch(626, 150, 757, 176, 0x585858, 10) ; High stone
	If Not @error Then Return True
	PixelSearch(626, 350, 757, 550, 0x585858, 10) ; Low stone
	Return Not @error
EndFunc   ;==>SoulStoneStoneVisible

; True if the frontal attack (three possible shades) is right in front of Anna at mid height
Func SoulStoneFrontalAttack()
	PixelSearch(774, 250, 790, 350, 0x585858, 10)
	If Not @error Then Return True
	PixelSearch(774, 250, 790, 350, 0x262626, 10)
	If Not @error Then Return True
	PixelSearch(774, 250, 790, 350, 0xB2B2B2, 10)
	Return Not @error
EndFunc   ;==>SoulStoneFrontalAttack

; True if the yellow boss is charging inside the given horizontal range
Func SoulStoneBossCharging($iBossLeft, $iBossRight)
	PixelSearch($iBossLeft, 330, $iBossRight, 430, 0xFFDF73, 10)
	Return Not @error
EndFunc   ;==>SoulStoneBossCharging

; Jumps by holding Up for $iHoldMs (45 ms = normal jump, 180 ms = high jump)
Func SoulStoneJump($iHoldMs)
	ControlSend($sGameWindow, "", "", "{Up down}")
	Sleep($iHoldMs)
	ControlSend($sGameWindow, "", "", "{Up up}")
EndFunc   ;==>SoulStoneJump

; Releases Space and presses it again, which fires an extra arrow (Space stays held down afterwards)
Func SoulStoneTapSpace()
	ControlSend($sGameWindow, "", "", "{SPACE up}")
	ControlSend($sGameWindow, "", "", "{SPACE down}")
EndFunc   ;==>SoulStoneTapSpace
