#include-once
#include "Common.au3"

; #FUNCTION# ====================================================================================================================
; Description ...: Grapple Run minigame. Holds Right to run and fires the grappling hook (left mouse button) at
;                  pillars (0x492631) while avoiding the "bad" wall colour (0x7E4A48). Includes several anti-stuck
;                  fallbacks that fire a hook if Anna stops moving for more than 2 seconds.
;                  Gives up after 3 minutes so it can never keep clicking outside the minigame.
; Requirements ..: Anna (default skin). Game settings: Aim Assist ON, Auto-unhook ON, Unhook Mode "Tap or Click".
; Return values .: True if the run was completed, False if it failed.
; ===============================================================================================================================
Func GrappleRun()

	; Wait before firing the first hook
	WriteInLogs($sLogGrappleStart)
	EnsureGameActive()
	Sleep(2500)

	; First hook: held for ~1 s (minimum Y = 35 so we never click the window title bar)
	Local $aFirstHook = PixelSearch(1100, 40, 1250, 90, 0x492631, 8)

	If Not @error Then
		MouseMove($aFirstHook[0], $aFirstHook[1], 0)
		MouseDown("left")
		ControlSend($sGameWindow, "", "", "{Right down}")
		Sleep(950)
		MouseUp("left")
		MouseDown("left")
		Sleep(50)
		MouseUp("left")
		Sleep(100)
	EndIf

	; Simple stuck detection: counts consecutive frames where Anna's X did not change
	Local $iLastPlayerX = 0
	Local $iIdleCount = 0

	; Colours shared by the whole function
	Local $iColorPillar = 0x492631
	Local $iColorBadWall = 0x7E4A48
	Local $iShadeVariation = 6

	; Anti-stuck fallback for phase 2+ (e.g. Anna stuck in the left corner/passage)
	Local $iPassageBaseX = 0
	Local $iPassageBaseY = 0
	Local $hTimerPassageStuck = TimerInit()

	; Anti-stuck fallback for phase 1 (with a larger tolerance)
	Local $iPhase1BaseX = 0
	Local $iPhase1BaseY = 0
	Local $hTimerPhase1Stuck = TimerInit()

	; Run start time, used to determine the current phase:
	;   Phase 1: 0-30 s | Phase 2 (survival): > 30 s | Phase 3 (final abyss): > 100 s
	Local $hTimerRun = TimerInit()

	; Main loop
	While True
		; Safety net: if neither victory nor defeat was detected after 3 minutes, leave the minigame logic.
		; Without this, a missed end screen keeps firing hooks (= left clicks) all over the normal game screen.
		If TimerDiff($hTimerRun) > 180000 Then
			ControlSend($sGameWindow, "", "", "{Right up}")
			MouseUp("left")
			WriteInLogs($sLogGrappleTimeout)
			Return False
		EndIf

		; Mouse and pixel coordinates are relative to the active window: if another window took focus,
		; bring the game back before reading pixels or firing hooks (otherwise clicks land in that window)
		If Not EnsureGameActive() Then
			Sleep(100)
			ContinueLoop
		EndIf

		; Early victory (armory full) - highest priority.
		; When the armory popup dims the screen, click its button before doing anything else
		Local $aArmoryBox = PixelSearch(492, 558, 787, 606, 0xBE1100, 5)
		If Not @error Then
			ControlSend($sGameWindow, "", "", "{Right up}")
			WriteInLogs($sLogGrappleWon)

			; Click the right edge of the button so we don't hit the "CLOSE" text
			MouseMove(765, 580, 0)
			MouseDown("left")
			Sleep(100)
			MouseUp("left")
			Sleep(200)

			Return True ; Return immediately so no stray hook is fired afterwards
		EndIf

		; Keep running
		ControlSend($sGameWindow, "", "", "{Right}")
		Sleep(10)

		; Victory: white pixel at the bottom edge, which only appears when the run is won (found by Tsew).
		; The white text at the top also shows on a lost run, so it counted losses as wins. Checked before the
		; defeat text so a won run is never logged as a loss.
		PixelSearch(1100, 630, 1200, 660, 0xFFFFFF)
		If Not @error Then
			ControlSend($sGameWindow, "", "", "{Right up}")
			WriteInLogs($sLogGrappleWon)
			Return True
		EndIf

		; Defeat: white text at the top of the screen (found by Tsew)
		PixelSearch(730, 73, 737, 88, 0xFFFEFF, 5)
		If Not @error Then
			ControlSend($sGameWindow, "", "", "{Right up}")
			WriteInLogs($sLogGrappleFailed)
			Return False
		EndIf

		; Locate Anna (two shades of her red outfit). Starts at x = 8: x 0-7 is the invisible window border, which shows
		; the window BEHIND the game, so a red pixel there (e.g. an editor's error marker) was mistaken for Anna.
		Local $aPosPlayer = PixelSearch(8, 35, 285, 750, 0xDB212D, 25)
		If @error Then
			$aPosPlayer = PixelSearch(8, 35, 285, 750, 0xFF635A, 25)
		EndIf

		Local $bAnnaVisible = Not @error
		Local $iPlayerX = 0
		Local $iPlayerY = 0
		Local $iElapsed = TimerDiff($hTimerRun)

		; Phase 2+ anti-stuck: same idea as the phase 1 fallback below
		If $bAnnaVisible Then
			$iPlayerX = $aPosPlayer[0]
			$iPlayerY = $aPosPlayer[1]

			; Stuck = has not moved more than 15 px for 2 seconds (phase 2+)
			If $iElapsed > 30000 Then
				If Abs($iPlayerX - $iPassageBaseX) < 15 And Abs($iPlayerY - $iPassageBaseY) < 15 Then
					If TimerDiff($hTimerPassageStuck) > 2000 Then

						; Look for a pillar 45-450 px ahead; otherwise fire a short hook up and forward
						Local $iSearchMinX = $iPlayerX + 45
						Local $iSearchMaxX = $iPlayerX + 450
						If $iSearchMaxX > 1200 Then $iSearchMaxX = 1200

						Local $aRescuePillar = PixelSearch($iSearchMinX, 35, $iSearchMaxX, 550, $iColorPillar, $iShadeVariation)

						If Not @error Then
							GrappleNormalHook($aRescuePillar[0], $aRescuePillar[1])
						Else
							GrappleShortHook($iPlayerX + 150, $iPlayerY - 100)
						EndIf

						$iPassageBaseX = $iPlayerX
						$iPassageBaseY = $iPlayerY
						$hTimerPassageStuck = TimerInit()
						ContinueLoop
					EndIf
				Else
					$iPassageBaseX = $iPlayerX
					$iPassageBaseY = $iPlayerY
					$hTimerPassageStuck = TimerInit()
				EndIf
			EndIf
		Else
			; Anna not found (probably hidden at the screen edge)
			If $iPassageBaseX <> 0 Then
				$iPassageBaseX = 0
				$hTimerPassageStuck = TimerInit()
			Else
				If $iElapsed > 30000 And TimerDiff($hTimerPassageStuck) > 2000 Then
					GrappleShortHook(150, $iPlayerY - 100)
					$hTimerPassageStuck = TimerInit()
				EndIf
			EndIf
			Sleep(20)
			ContinueLoop
		EndIf
		; Phase 1 anti-stuck (0-30 s): tolerates 80 px of jitter, then hooks a pillar behind/above Anna
		If $iElapsed <= 30000 Then
			If Abs($iPlayerX - $iPhase1BaseX) < 80 And Abs($iPlayerY - $iPhase1BaseY) < 80 Then
				If TimerDiff($hTimerPhase1Stuck) > 2000 Then

					Local $iPhase1BackMinX = $iPlayerX - 150
					If $iPhase1BackMinX < 8 Then $iPhase1BackMinX = 8
					Local $iPhase1BackMaxX = $iPlayerX - 20
					If $iPhase1BackMaxX < 8 Then $iPhase1BackMaxX = 8

					Local $iPhase1BackMinY = $iPlayerY - 160
					If $iPhase1BackMinY < 35 Then $iPhase1BackMinY = 35
					Local $iPhase1BackMaxY = $iPlayerY - 30
					If $iPhase1BackMaxY < 35 Then $iPhase1BackMaxY = 35

					Local $aPhase1BackGrip = PixelSearch($iPhase1BackMinX, $iPhase1BackMinY, $iPhase1BackMaxX, $iPhase1BackMaxY, $iColorPillar, $iShadeVariation)

					If Not @error Then
						GrappleShortHook($aPhase1BackGrip[0], $aPhase1BackGrip[1])
					Else
						GrappleShortHook($iPlayerX - 80, $iPlayerY - 120)
					EndIf

					$iPhase1BaseX = $iPlayerX
					$iPhase1BaseY = $iPlayerY
					$hTimerPhase1Stuck = TimerInit()
					ContinueLoop
				EndIf
			Else
				$iPhase1BaseX = $iPlayerX
				$iPhase1BaseY = $iPlayerY
				$hTimerPhase1Stuck = TimerInit()
			EndIf
		EndIf

		; Count frames without horizontal movement (used to shorten the line of sight below)
		If $iPlayerX == $iLastPlayerX Then
			$iIdleCount += 1
		Else
			$iIdleCount = 0
		EndIf
		$iLastPlayerX = $iPlayerX

		; Regular navigation: cast three horizontal "rays" (high/mid/low) ahead of Anna

		Local $bSurvivalPhase = False
		If $iElapsed > 30000 Then $bSurvivalPhase = True

		Local $bAbyssPhase = False
		If $iElapsed > 100000 Then $bAbyssPhase = True

		; --- Abyss rescue (phase 3 only, > 1 min 40 s): Anna is falling, hook anything above ---
		If $bAbyssPhase And $iPlayerY >= 580 Then
			Local $aRescue = PixelSearch(320, 167, 500, 520, $iColorPillar, $iShadeVariation)
			If @error Then
				$aRescue = PixelSearch(320, 167, 500, 520, $iColorBadWall, $iShadeVariation)
			EndIf

			If Not @error Then
				GrappleNormalHook($aRescue[0], $aRescue[1])
				Sleep(50)
				ContinueLoop
			EndIf
		EndIf

		; --- Line of sight: longer after 35 s, shorter when Anna is stuck ---
		Local $iSightDistance = 250
		If $iElapsed > 35000 Then $iSightDistance = 350

		Local $iAheadMargin = 45
		If $iIdleCount > 3 Then
			$iAheadMargin = 20
			$iSightDistance = 150
		EndIf

		Local $iStartX = $iPlayerX + $iAheadMargin
		Local $iEndX = $iStartX + $iSightDistance
		If $iEndX > 1200 Then $iEndX = 1200

		; High ray
		Local $iRayHighMinY = $iPlayerY - 75
		If $iRayHighMinY < 35 Then $iRayHighMinY = 35
		Local $aRayHigh = PixelSearch($iStartX, $iRayHighMinY, $iEndX, $iPlayerY - 45, $iColorPillar, $iShadeVariation)
		Local $bObstacleHigh = False
		If Not @error Then
			If IsPillarSafe($aRayHigh[0], $aRayHigh[1], $iColorBadWall) Then $bObstacleHigh = True
		EndIf

		; Mid ray
		Local $aRayMid = PixelSearch($iStartX, $iPlayerY - 15, $iEndX, $iPlayerY + 25, $iColorPillar, $iShadeVariation)
		Local $bObstacleMid = False
		If Not @error Then
			If IsPillarSafe($aRayMid[0], $aRayMid[1], $iColorBadWall) Then $bObstacleMid = True
		EndIf

		; Phase 2+ only: if the mid ray found no pillar, also treat the bad wall colour as an obstacle
		If $bSurvivalPhase And Not $bObstacleMid Then
			Local $aRayMidBadWall = PixelSearch($iStartX, $iPlayerY - 15, $iEndX, $iPlayerY + 25, $iColorBadWall, $iShadeVariation)
			If Not @error Then $bObstacleMid = True
		EndIf

		; Low ray
		Local $aRayLow = PixelSearch($iStartX, $iPlayerY + 55, $iEndX, $iPlayerY + 85, $iColorPillar, $iShadeVariation)
		Local $bObstacleLow = False
		If Not @error Then
			If IsPillarSafe($aRayLow[0], $aRayLow[1], $iColorBadWall) Then $bObstacleLow = True
		EndIf

		; --- Decision making ---

		; Phase 2+ only: emergency escape to the upper area when Anna is low and blocked ahead
		If $bSurvivalPhase And $iPlayerY >= 440 And $iPlayerY <= 550 And $bObstacleMid Then

			; 1. Find the first pillar pixel in the area (264, 35) - (443, 300)
			Local $aBestOption = PixelSearch(264, 35, 443, 300, $iColorPillar, $iShadeVariation)

			If Not @error Then
				; 2. Is it a long pillar, or a tall wall with only its top edge visible?
				;    Check a short vertical strip 40-80 px below the pixel found
				Local $iCheckMinY = $aBestOption[1] + 40
				Local $iCheckMaxY = $aBestOption[1] + 80
				If $iCheckMaxY > 300 Then $iCheckMaxY = 300

				PixelSearch($aBestOption[0] - 5, $iCheckMinY, $aBestOption[0] + 5, $iCheckMaxY, $iColorPillar, $iShadeVariation)

				If Not @error Then
					; Long pillar: aim lower and more to the centre (e.g. 364, 121)
					Local $iTargetX = $aBestOption[0] + 80
					Local $iTargetY = $aBestOption[1] + 80

					If $iTargetX > 443 Then $iTargetX = 443
					If $iTargetY > 300 Then $iTargetY = 300

					If IsPillarSafe($iTargetX, $iTargetY, $iColorBadWall) Then
						GrappleNormalHook($iTargetX, $iTargetY)
						ContinueLoop
					EndIf
				Else
					; Tall wall: aim exactly at the top pixel (e.g. 277, 50) to grab its edge
					If IsPillarSafe($aBestOption[0], $aBestOption[1], $iColorBadWall) Then
						GrappleNormalHook($aBestOption[0], $aBestOption[1])
						ContinueLoop
					EndIf
				EndIf
			EndIf

			; 3. Fallback: search the smaller original area near the top
			Local $aHighEscape = PixelSearch(230, 33, 380, 80, $iColorPillar, $iShadeVariation)
			If Not @error Then
				GrappleNormalHook($aHighEscape[0], $aHighEscape[1])
				ContinueLoop
			EndIf
		EndIf

		; React to what the rays found
		If $bObstacleMid Then
			; Window (obstacle above and below): aim through the gap
			If $bObstacleHigh And $bObstacleLow Then
				GrappleShortHook($aRayHigh[0], $aRayHigh[1] + 25)
				ContinueLoop
			EndIf

			; Wall rising from the floor: hook a pillar far ahead near the ceiling
			If $bObstacleLow And Not $bObstacleHigh Then
				Local $aFarCeiling = PixelSearch($iStartX + 80, 35, 1200, 160, $iColorPillar, $iShadeVariation)
				If Not @error Then
					If IsPillarSafe($aFarCeiling[0], $aFarCeiling[1], $iColorBadWall) Then
						GrappleNormalHook($aFarCeiling[0], $aFarCeiling[1])
					EndIf
				EndIf
				ContinueLoop
			EndIf

			; Low ceiling: release the hook and drop
			If $bObstacleHigh And Not $bObstacleLow Then
				MouseUp("left")
				Sleep(50)
				ContinueLoop
			EndIf
		Else
			; Nothing at mid height but the floor rises suddenly
			If $bObstacleLow Then
				GrappleShortHook($iStartX + 100, $iPlayerY - 100)
				ContinueLoop
			EndIf
		EndIf

		; Path is clear: look further ahead for the next pillar
		If Not $bObstacleMid And Not $bObstacleHigh And Not $bObstacleLow Then
			Local $aFarPillar = PixelSearch($iEndX, 35, 1200, 500, $iColorPillar, $iShadeVariation)
			If Not @error Then
				If IsPillarSafe($aFarPillar[0], $aFarPillar[1], $iColorBadWall) Then
					GrappleNormalHook($aFarPillar[0], $aFarPillar[1])
					ContinueLoop
				EndIf
			EndIf
		EndIf

		Sleep(20)
	WEnd
	Return False
EndFunc   ;==>GrappleRun

; Returns True if there is no "bad" wall colour within 15 px above/below the point (i.e. it is safe to hook)
Func IsPillarSafe($iX, $iY, $iBadColor)
	PixelSearch($iX - 2, $iY - 15, $iX + 2, $iY + 15, $iBadColor, 10)
	If @error Then
		Return True
	Else
		Return False
	EndIf
EndFunc   ;==>IsPillarSafe

; Keeps a hook target inside the game's playable area. Coordinates are relative to the window's outer edge: the
; game picture spans x 8-1287 and y 31-750. A click outside it lands on the window title bar, the border, or the window
; BEHIND the game, which steals focus from the game (the title bar flickers grey) and the hook is lost.
Func GrappleClampToGame(ByRef $iX, ByRef $iY)
	If $iX < 8 Then $iX = 8
	If $iX > 1287 Then $iX = 1287
	If $iY < 35 Then $iY = 35
	If $iY > 750 Then $iY = 750
EndFunc   ;==>GrappleClampToGame

; Returns True if the point is on the minigame's exit (X) button in the top-left corner (area found by Tsew).
; A hook fired there quits the minigame, which then gets stuck.
Func GrappleIsOnExitButton($iX, $iY)
	Return $iX <= 110 And $iY >= 60 And $iY <= 120
EndFunc   ;==>GrappleIsOnExitButton

; Short hook: quick 70 ms tap. Skipped if it would hit the exit button.
Func GrappleShortHook($iX, $iY)
	GrappleClampToGame($iX, $iY)
	If GrappleIsOnExitButton($iX, $iY) Then Return
	MouseMove($iX, $iY, 0)
	MouseDown("left")
	Sleep(70)
	MouseUp("left")
	Sleep(150)
EndFunc   ;==>GrappleShortHook

; Normal hook: held for 380 ms. Skipped if it would hit the exit button.
Func GrappleNormalHook($iX, $iY)
	GrappleClampToGame($iX, $iY)
	If GrappleIsOnExitButton($iX, $iY) Then Return
	MouseMove($iX, $iY, 0)
	MouseDown("left")
	Sleep(380)
	MouseUp("left")
	Sleep(200)
EndFunc   ;==>GrappleNormalHook
