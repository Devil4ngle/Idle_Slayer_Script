#include-once
#include <File.au3>
#include <WinAPISys.au3>

; Exact title of the game window. A plain "Idle Slayer" would also match any window whose title merely STARTS with it
; (e.g. a browser tab "Idle Slayer Wiki - Google Chrome"), so key presses and clicks could go to the wrong window.
Global Const $sGameWindow = "[REGEXPTITLE:^Idle Slayer$]"

; Log lines that the Log tab counts (LoadLog in Log.au3). Writers and LoadLog both use these constants, so a text
; can't be changed in one place and silently stop being counted. Changing a text makes older log lines stop counting,
; so keep the old text as an extra Case in LoadLog if you rename one.
Global Const $sLogSilverBox = "Silver Box Collected"
Global Const $sLogMinions = "Minions Collect"
Global Const $sLogMinionsDailyBonus = "Minions Collect with Daily Bonus"
Global Const $sLogQuest = "Claiming quest"
Global Const $sLogRage = "MegaHorde Rage"
Global Const $sLogRageSoulBonus = "MegaHorde Rage with SoulBonus"
Global Const $sLogChestHuntStart = "Chesthunt Started"
Global Const $sLogChestHuntPerfect = "Perfect ChestHunt Completed"
Global Const $sLogAscendingStart = "Start of Ascending Heights"
Global Const $sLogAscendingWon = "Ascending Height Won"
Global Const $sLogAscendingFailed = "Ascending Height Failed"
Global Const $sLogAscendingTimeout = "Ascending Heights timed out after 4 minutes"
Global Const $sLogVictorStart = "Start of BossFight Victor"
Global Const $sLogVictorWon = "Victor Won"
Global Const $sLogVictorLost = "Victor Lost"
Global Const $sLogKnightStart = "Start of BossFight Knight"
Global Const $sLogKnightSkipped = "Knight fight skipped (disabled)"
Global Const $sLogKnightWon = "Knight Won"
Global Const $sLogKnightLost = "Knight Lost"
Global Const $sLogSoulStoneStart = "Start of BossFight SoulStone"
Global Const $sLogSoulStoneWon = "SoulStone Won"
Global Const $sLogSoulStoneLostPhase1 = "Soul Stone Lost (Phase 1)"
Global Const $sLogSoulStoneLostPhase2 = "Soul Stone Lost (Phase 2)"
Global Const $sLogSoulStoneTimeoutPhase1 = "Soul Stone Lost or Timed Out (Phase 1)"
Global Const $sLogSoulStoneTimeoutPhase2 = "Soul Stone Lost or Timed Out (Phase 2)"
Global Const $sLogGrappleStart = "Start of GrappleRun"
Global Const $sLogGrappleWon = "GrappleRun Won"
Global Const $sLogGrappleFailed = "GrappleRun Failed"
Global Const $sLogGrappleTimeout = "GrappleRun timed out after 3 minutes"

Func setSetting()
	; Enables GUI events
	Opt("GUIOnEventMode", 1)
	; Disable Caps for better background
	Opt("SendCapslockMode", 0)
	; Set window Mode for PixelSearch
	Opt("PixelCoordMode", 0)
	; Set window Mode for MouseClick
	Opt("MouseCoordMode", 0)
	_WinAPI_SetKeyboardLayout(WinGetHandle($sGameWindow), 0x0409)
EndFunc   ;==>setSetting

; Brings the game to the front if another window is active.
; All PixelSearch / MouseClick / MouseMove coordinates are relative to the ACTIVE window (PixelCoordMode and
; MouseCoordMode 0), so they only hit the game while the game is the active window.
; Returns True if the game is the active window.
Func EnsureGameActive()
	If WinActive($sGameWindow) Then Return True
	WinActivate($sGameWindow)
	Return WinWaitActive($sGameWindow, "", 2) <> 0
EndFunc   ;==>EnsureGameActive

Func WriteInLogs($sMessage)
	_FileWriteLog("IdleRunnerLogs\Logs.txt", $sMessage)
EndFunc   ;==>WriteInLogs

; Presses a key for $iPressDelay ms, then waits $iPostPressDelay ms. Used for the timed Bonus Stage jumps.
; Uses Send (not ControlSend) on purpose: it is faster and more precise, which the Bonus Stage timings rely on.
; Send types into the ACTIVE window, so the game must stay in front while a Bonus Stage runs.
Func cSend($iPressDelay, $iPostPressDelay = 0, $sKey = "Up")
	Send("{" & $sKey & " Down}")
	Sleep($iPressDelay)
	Send("{" & $sKey & " Up}")
	Sleep($iPostPressDelay)
	Return
EndFunc   ;==>cSend

Func FindPixelUntilFound($iX1, $iY1, $iX2, $iY2, $sHex, $iTimer = 14000)
	Local $hTimer = TimerInit()
	Local $aPos
	Do
		$aPos = PixelSearch($iX1, $iY1, $iX2, $iY2, $sHex)
	Until Not @error Or $iTimer < TimerDiff($hTimer)
	If $iTimer < TimerDiff($hTimer) Then
		Return False
	Else
		Return $aPos
	EndIf
EndFunc   ;==>FindPixelUntilFound


Func Slider()
	;Top left
	PixelSearch(441, 560, 443, 560, 0x007E00)
	If Not @error Then
		MouseMove(840, 560, 0)
		MouseClickDrag("left", 840, 560, 450, 560)
		Return
	EndIf

	;Bottom left
	PixelSearch(441, 620, 443, 620, 0x007E00)
	If Not @error Then
		MouseMove(840, 620, 0)
		MouseClickDrag("left", 840, 620, 450, 620)
		Return
	EndIf

	;Top right
	PixelSearch(847, 560, 850, 560, 0x007E00)
	If Not @error Then
		MouseMove(450, 560, 0)
		MouseClickDrag("left", 450, 560, 840, 560)
		Return
	EndIf

	;Bottom right
	PixelSearch(847, 620, 850, 620, 0x007E00)
	If Not @error Then
		MouseMove(450, 620, 0)
		MouseClickDrag("left", 450, 620, 840, 620)
		Return
	EndIf
EndFunc   ;==>Slider
