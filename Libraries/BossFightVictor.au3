#include-once
#include "Common.au3"

Func BossFightVictor()
	; The start slider is now dragged in Main() before the boss is identified
	WriteInLogs($sLogVictorStart)
	BossBattleVictor()
EndFunc   ;==>BossFightVictor

Func BossBattleVictor()
	ControlFocus($sGameWindow, "", "")
	AdlibRegister("Shoot", 50)
	Sleep(5000)
	Local $bFirstStage = True
	Local $aPos, $iTimer = 2000, $hTime = TimerInit(), $hTimeEndBoss = TimerInit()
	While 1
		If $bFirstStage == False Then
			PixelSearch(1072, 150, 1072, 488, 0xFFFFFF)
			If Not @error Then
				;Send("!{PRINTSCREEN}")
				FlameAttackVictor()
			EndIf
		EndIf
		$aPos = PixelSearch(919, 292, 919, 452, 0xFFFFFF)
		If Not @error Then
			AdlibUnRegister("Shoot")
			NormalAttackVictor($aPos, $bFirstStage)
		EndIf

		If $iTimer < TimerDiff($hTime) Then
			;Close Boss Fight
			PixelSearch(835, 477, 835, 477, 0xFD3169)
			If Not @error Then
				AdlibUnRegister("Shoot")
				Sleep(500)
				MouseClick('left', 615, 563)
				WriteInLogs($sLogVictorWon)
				ExitLoop 1
			EndIf
			If $bFirstStage == True Then
				PixelSearch(272, 130, 272, 130, 0xAE6C37)
				If Not @error Then
					;ConsoleWrite(' Dialog ')
					$bFirstStage = False
					$iTimer = 10000
					WriteInLogs("Victor Stage 2")
					AdlibRegister("Shoot", 50)
					Do
						Sleep(50)
						PixelSearch(272, 130, 272, 130, 0xAE6C37)
					Until @error
					Sleep(4000)
					AdlibUnRegister("Shoot")
					ControlFocus($sGameWindow, "", "")
				EndIf
			EndIf
			If 200000 < TimerDiff($hTimeEndBoss) Then
				AdlibUnRegister("Shoot")
				WriteInLogs($sLogVictorLost)
				ExitLoop 1
			EndIf

			$hTime = TimerInit()
		EndIf
	WEnd
EndFunc   ;==>BossBattleVictor

Func NormalAttackVictor($aPos, $bFirstStage)
	Local $bUpper = True
	If $aPos[1] > 370 Then
		$bUpper = False
	EndIf
	If $bUpper Then
		UpperAttackVictor($bFirstStage)
	Else
		DownAttackVictor($bFirstStage)
	EndIf
EndFunc   ;==>NormalAttackVictor

Func FlameAttackVictor()
	Sleep(350)
	;ConsoleWrite(' Flame ')
	ControlSend($sGameWindow, "", "", "{Up down}")
	Sleep(100)
	ControlSend($sGameWindow, "", "", "{Up up}")
	For $i = 0 To 17 Step +1
		Sleep(10)
		Send("{Up}")
	Next
EndFunc   ;==>FlameAttackVictor

Func DownAttackVictor($bFirstStage)
	;ConsoleWrite(' DownAttack ')
	Sleep(200)
	If $bFirstStage Then
		AdlibRegister("Shoot", 50)
	Else
		ControlSend($sGameWindow, "", "", "{Up down}")
		Sleep(100)
		ControlSend($sGameWindow, "", "", "{Up up}")
		For $i = 0 To 17 Step +1
			Sleep(10)
			Send("{Up}")
		Next
	EndIf
EndFunc   ;==>DownAttackVictor

Func UpperAttackVictor($bFirstStage)
	;ConsoleWrite(' UpperAttack ')
	Sleep(730)
	If $bFirstStage Then
		AdlibRegister("Shoot", 50)
	Else
		For $i = 0 To 14 Step +1
			Sleep(10)
			Send("{Up}")
		Next
	EndIf
EndFunc   ;==>UpperAttackVictor

Func Shoot()
	Send("{Up}")
EndFunc   ;==>Shoot
