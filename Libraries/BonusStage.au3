#include-once
#include "Common.au3"

Func BonusStage($bSkipBonusStageState)
	WriteInLogs("Start of BonusStage")
	Sleep(200)
	PixelSearch(160, 498, 200, 498, 0x16171F)
	If Not @error Then
		$bBonusStage3 = True
	Else
		$bBonusStage3 = False
	EndIf

	Do
		Slider()
		Sleep(500)
		PixelSearch(775, 448, 775, 448, 0xFFFFFF)
	Until @error

	If $bSkipBonusStageState Then
		BonusStageDoNothing($bBonusStage3 ? 3 : 2)
		Return
	EndIf

	Sleep(3900)
	PixelSearch(454, 91, 454, 91, 0xE1E0E2)
	If Not @error Then
		If $bBonusStage3 Then
			BonusStage3SB()
		Else
			BonusStage2Play(True)
		EndIf
	Else
		If $bBonusStage3 Then
			BonusStage3()
		Else
			BonusStage2Play(False)
		EndIf
	EndIf
EndFunc   ;==>BonusStage

; Returns True if the Bonus Stage start screen is shown. Checks three solid pixels of the blue Bonus Sphere icon
; (white highlight, dark navy centre, cyan rim). The icon is identical on every start-screen layout; all three are
; needed because other popups (e.g. Second Wind) share the white pixel.
Func IsBonusStageStartScreen()
	PixelSearch(628, 208, 628, 208, 0xFFFFFF) ; White highlight
	If @error Then Return False
	PixelSearch(655, 208, 655, 208, 0x0D2030) ; Dark navy centre
	If @error Then Return False
	PixelSearch(639, 197, 639, 197, 0x25E2CD) ; Cyan rim
	Return Not @error
EndFunc   ;==>IsBonusStageStartScreen

; Skip Bonus Stage: waits until the stage fails on its own, then closes it. Close (not Second Wind), so the stage
; isn't played a second time.
Func BonusStageDoNothing($iNumber)
	WriteInLogs("Do nothing BonusStage Active")
	Do
		Sleep(200)
	Until IsBonusStageFailScreen()
	MouseClick("left", 716, 600, 1, 0) ; Close
	WriteInLogs("BonusStage" & $iNumber & " Failed")
EndFunc   ;==>BonusStageDoNothing

; Returns True if the Bonus Stage fail screen is shown (its red Close button). Second Wind is at (560, 600).
Func IsBonusStageFailScreen()
	PixelSearch(716, 600, 716, 600, 0xAF0000)
	Return Not @error
EndFunc   ;==>IsBonusStageFailScreen

Func BonusStageRetry($iNumber, $bSpiritBoost)
	Local $sLogMsg = "BonusStage" & $iNumber & ($bSpiritBoost ? "SB" : "")

	PixelSearch(615, 590, 615, 590, 0x00A400)
	If Not @error Then
		MouseClick("left", 560, 600, 1, 0)
		WriteInLogs($sLogMsg & " Retry")
		Sleep(1000)
		Return True
	EndIf

	Return False
EndFunc   ;==>BonusStageRetry

Func BonusStage3Fail($bSpiritBoost)
	Local $sLogMsg = GetBS3LogText($bSpiritBoost)
	Local $bRetry = BonusStageRetry(3, $bSpiritBoost)

	If $bRetry Then
		Return True
	EndIf

	; Search for Items icon
	PixelSearch(1130, 604, 1130, 604, 0x989898)
	If Not @error Then
		WriteInLogs($sLogMsg & " Failed")
		Return True
	EndIf

	; Search for Boost icon
	PixelSearch(115, 570, 125, 590, 0x09439b)
	If Not @error Then
		WriteInLogs($sLogMsg & " Failed")
		Return True
	EndIf

	; Search for Wind Rush icon
	PixelSearch(115, 570, 125, 590, 0x099b66)
	If Not @error Then
		WriteInLogs($sLogMsg & " Failed")
		Return True
	EndIf

	Return False
EndFunc   ;==>BonusStage3Fail

; Result of playing one Bonus Stage 2 section
Global Const $iBSSectionDone = 1 ; Section completed
Global Const $iBSSectionFailed = 0 ; The fail screen appeared
Global Const $iBSSectionNoSync = -1 ; After a Second Wind the section's sync pixel never appeared
; How many times one section is restarted with Second Wind before the stage is given up
Global Const $iBS2MaxSecondWinds = 5

; Plays Bonus Stage 2 section by section. Stops at the first section that can't be completed.
Func BonusStage2Play($bSpiritBoost)
	Local $sLogName = "BonusStage2" & ($bSpiritBoost ? "SB" : "")
	WriteInLogs($sLogName)
	For $iSection = 1 To 4
		If Not BonusStage2PlaySection($bSpiritBoost, $iSection, $sLogName) Then Return
	Next
EndFunc   ;==>BonusStage2Play

; Plays one section. When it fails, Second Wind (free) restarts that same section, so it is clicked and the section
; is played again, up to $iBS2MaxSecondWinds times. If the section doesn't restart (no Second Wind offered, or its
; sync pixel never appears) or it keeps failing, the fail screen is closed and the stage is given up.
; Returns True if the section was completed.
Func BonusStage2PlaySection($bSpiritBoost, $iSection, $sLogName)
	Local $iResult
	For $iTry = 0 To $iBS2MaxSecondWinds
		If $iTry > 0 Then
			MouseClick("left", 560, 600, 1, 0) ; Second Wind
			WriteInLogs($sLogName & " Retry")
		EndIf
		$iResult = BonusStage2Section($bSpiritBoost, $iSection, $iTry > 0)
		If $iResult = $iBSSectionDone Then
			WriteInLogs($sLogName & " Section " & $iSection & " Complete")
			Return True
		EndIf
		If $iResult = $iBSSectionNoSync Then ExitLoop
	Next
	If IsBonusStageFailScreen() Then MouseClick("left", 716, 600, 1, 0) ; Close
	WriteInLogs("BonusStage2 Failed")
	Return False
EndFunc   ;==>BonusStage2PlaySection

Func BonusStage2Section($bSpiritBoost, $iSection, $bRetry)
	If $bSpiritBoost Then
		Switch $iSection
			Case 1
				Return BonusStage2SBSection1($bRetry)
			Case 2
				Return BonusStage2SBSection2($bRetry)
			Case 3
				Return BonusStage2SBSection3($bRetry)
			Case 4
				Return BonusStage2SBSection4($bRetry)
		EndSwitch
	EndIf
	Switch $iSection
		Case 1
			Return BonusStage2Section1($bRetry)
		Case 2
			Return BonusStage2Section2($bRetry)
		Case 3
			Return BonusStage2Section3($bRetry)
		Case 4
			Return BonusStage2Section4($bRetry)
	EndSwitch
EndFunc   ;==>BonusStage2Section

; Waits for a section's sync pixel. Returns False only on a retry where the pixel never appears, which means
; Second Wind didn't restart the section. On the first try a missed sync is ignored, as it always was.
Func BonusStage2Sync($iX1, $iY1, $iX2, $iY2, $iColor, $bRetry)
	If IsArray(FindPixelUntilFound($iX1, $iY1, $iX2, $iY2, $iColor)) Then Return True
	Return Not $bRetry
EndFunc   ;==>BonusStage2Sync

; Bonus Stage 2 with Spirit Boost, Section 1
Func BonusStage2SBSection1($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(220, 465, 220, 465, 0xCFBCB8, $bRetry) Then Return $iBSSectionNoSync
	Sleep(200)
	;Section 1 start
	cSend(94, 1640) ;1
	cSend(47, 2072) ;2
	cSend(187, 688) ;3
	cSend(31, 672) ;4
	cSend(31, 1700) ;5
	cSend(94, 1640) ;1
	cSend(47, 2072) ;2
	cSend(187, 688) ;3
	cSend(31, 672) ;4
	cSend(31, 1700) ;5
	cSend(94, 5000) ;1
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	; Section 1 Collection
	cSend(40, 2500)
	For $iX = 1 To 19
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2SBSection1

; Bonus Stage 2 with Spirit Boost, Section 2
Func BonusStage2SBSection2($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(780, 513, 780, 513, 0xBB26DF, $bRetry) Then Return $iBSSectionNoSync
	; Section 2 start
	cSend(156, 719) ;1
	cSend(47, 687) ;2
	cSend(360, 1390) ;3
	cSend(485, 344) ;4
	cSend(406, 749) ;5
	cSend(78, 600) ;6
	cSend(94, 900) ;7
	cSend(109, 954) ;8
	cSend(31, 672) ;9
	cSend(515, 1344) ;10
	cSend(484, 297) ;11
	cSend(406, 749) ;12
	cSend(78, 600) ;13
	cSend(94, 900) ;14
	cSend(109, 954) ;15
	cSend(31, 672) ;16
	cSend(515, 1344) ;17
	cSend(469, 219) ;18
	cSend(297, 750) ;19
	cSend(156, 500) ;20
	cSend(110, 3000) ;21
	cSend(360, 2984) ;22
	cSend(531, 2313) ;23
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	; Section 2 Collection
	cSend(350, 1000)
	For $iX = 1 To 20
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2SBSection2

; Bonus Stage 2 with Spirit Boost, Section 3
Func BonusStage2SBSection3($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(151, 465, 220, 465, 0xCFBCB8, $bRetry) Then Return $iBSSectionNoSync
	; Section 3 Start
	cSend(109, 1203) ;1
	cSend(31, 641) ;2
	cSend(47, 1200) ;3
	cSend(1, 3100) ;4
	;repeat
	cSend(109, 1203) ;5
	cSend(31, 641) ;6
	cSend(47, 1200) ;7
	cSend(1, 3100) ;8
	;repeat
	cSend(109, 1203) ;9
	cSend(31, 641) ;10
	cSend(47, 1200) ;11
	cSend(1, 3100) ;12
	;repeat
	cSend(109, 1203) ;13
	cSend(31, 641) ;14
	cSend(47, 5125) ;15
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	;Section 3 Collection
	cSend(900, 200)
	For $iX = 1 To 20
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2SBSection3

; Bonus Stage 2 with Spirit Boost, Section 4
Func BonusStage2SBSection4($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(250, 472, 100, 250, 0x0D2030, $bRetry) Then Return $iBSSectionNoSync
	Sleep(200)
	;Section 4 Start
	cSend(32, 2800) ;1
	cSend(31, 809) ;2
	cSend(41, 1200) ;3
	cSend(100, 900) ;4
	cSend(641, 500) ;5

	cSend(31, 850) ;6
	cSend(41, 770) ;7
	cSend(641, 400) ;8

	cSend(31, 850) ;9
	cSend(41, 870) ;10
	cSend(641, 300) ;11

	cSend(31, 850) ;12
	cSend(41, 790) ;13
	cSend(641, 400) ;14

	cSend(31, 850) ;15
	cSend(41, 840) ;16
	cSend(641, 300) ;17

	cSend(31, 850) ;18
	cSend(41, 840) ;19
	cSend(641, 300) ;20
	;Section 4 Collection
	For $iX = 1 To 23
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2SBSection4

; Bonus Stage 2, Section 1
Func BonusStage2Section1($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(220, 465, 220, 465, 0xCFBCB8, $bRetry) Then Return $iBSSectionNoSync
	Sleep(200)
	;Section 1 start
	cSend(94, 1640) ;1
	cSend(32, 1218) ;2
	cSend(94, 600) ;3
	cSend(109, 1828) ;4
	cSend(63, 640) ;5
	cSend(47, 688) ;6
	cSend(78, 1906) ;7
	cSend(141, 1625) ;8
	cSend(47, 3187) ;9
	cSend(47, 734) ;10
	cSend(47, 750) ;11
	cSend(78, 1203) ;12
	cSend(110, 5000) ;13
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	; Section 1 Collection
	cSend(40, 5000)
	For $iX = 1 To 17
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2Section1

; Bonus Stage 2, Section 2. Jumps before the sync on every try, as it always has.
Func BonusStage2Section2($bRetry)
	cSend(150, 1200)
	; Section 2 sync
	If Not BonusStage2Sync(780, 513, 780, 513, 0xBB26DF, $bRetry) Then Return $iBSSectionNoSync
	; Section 2 start
	cSend(156, 719) ;1
	cSend(47, 687) ;2
	cSend(360, 1390) ;3
	cSend(485, 344) ;4
	cSend(406, 829) ;5
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	cSend(78, 600) ;6
	cSend(94, 900) ;7
	cSend(109, 954) ;8
	cSend(31, 672) ;9
	cSend(515, 1344) ;10
	cSend(484, 297) ;11
	cSend(406, 789) ;12
	cSend(78, 600) ;13
	cSend(94, 900) ;14
	cSend(109, 954) ;15
	cSend(31, 672) ;16
	cSend(515, 1344) ;17
	cSend(469, 219) ;18
	cSend(297, 960) ;19
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	cSend(156, 500) ;20
	cSend(110, 3000) ;21
	cSend(360, 2984) ;22
	cSend(531, 2313) ;23
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	; Section 2 Collection
	cSend(350, 1000)
	For $iX = 1 To 20
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2Section2

; Bonus Stage 2, Section 3
Func BonusStage2Section3($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(151, 465, 220, 465, 0xCFBCB8, $bRetry) Then Return $iBSSectionNoSync
	; Section 3 Start
	cSend(109, 1203) ;1
	cSend(31, 641) ;2
	cSend(47, 1578) ;3
	cSend(47, 2437) ;4
	;repeat
	cSend(109, 1203) ;5
	cSend(31, 641) ;6
	cSend(47, 1578) ;7
	cSend(47, 2437) ;8
	;repeat
	cSend(109, 1203) ;9
	cSend(31, 641) ;10
	cSend(47, 1578) ;11
	cSend(47, 2437) ;12
	;repeat
	cSend(109, 1203) ;13
	cSend(31, 641) ;14
	cSend(47, 5125) ;15
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	;Section 3 Collection
	cSend(900, 200)
	For $iX = 1 To 20
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2Section3

; Bonus Stage 2, Section 4
Func BonusStage2Section4($bRetry)
	If $bRetry Then cSend(150, 1200) ; Same jump the Section 2 retry always used after Second Wind
	If Not BonusStage2Sync(250, 472, 100, 250, 0x0D2030, $bRetry) Then Return $iBSSectionNoSync
	Sleep(200)
	;Section 4 Start
	cSend(32, 1375) ;1
	cSend(641, 690) ;2
	cSend(41, 1375) ;3
	cSend(41, 1374) ;4
	cSend(641, 690) ;5
	cSend(41, 1373) ;6
	cSend(41, 2500) ;7
	cSend(31, 809) ;8
	cSend(41, 1375) ;9
	cSend(41, 1374) ;10
	cSend(641, 800) ;11
	cSend(41, 1373) ;12
	cSend(41, 1372) ;13
	cSend(641, 690) ;14
	cSend(41, 1371) ;15
	; extra jump just in case
	cSend(41) ;16
	;Section 4 Collection
	For $iX = 1 To 23
		Send("{Up}")
		Sleep(500)
	Next
	If IsBonusStageFailScreen() Then Return $iBSSectionFailed
	Return $iBSSectionDone
EndFunc   ;==>BonusStage2Section4

Func BonusStage3($iCurrentSection = 0)
	Local $iTotalSections = 4

	If $iCurrentSection == 0 Then
		WriteInLogs("BonusStage3")
	ElseIf $iCurrentSection >= 2 * $iTotalSections Then
		Return
	EndIf

	Local $iSection = Mod($iCurrentSection, $iTotalSections)

	If $iSection == 0 Then
		If Not BonusStage3Section1() Then
			BonusStage3($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 1
	EndIf
	If $iSection == 1 Then
		If Not BonusStage3Section2() Then
			BonusStage3($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 2
	EndIf
	If $iSection == 2 Then
		If Not BonusStage3Section3() Then
			BonusStage3($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 3
	EndIf
	If $iSection == 3 Then
		If Not BonusStage3Section4() Then
			BonusStage3($iCurrentSection + $iTotalSections)
			Return
		EndIf
	EndIf

EndFunc   ;==>BonusStage3

Func BonusStage3SB($iCurrentSection = 0)
	Local $iTotalSections = 4

	If $iCurrentSection == 0 Then
		WriteInLogs("BonusStage3SB")
	ElseIf $iCurrentSection >= 2 * $iTotalSections Then
		Return
	EndIf

	Local $iSection = Mod($iCurrentSection, $iTotalSections)

	If $iSection == 0 Then
		If Not BonusStage3Section1(True) Then
			BonusStage3SB($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 1
	EndIf
	If $iSection == 1 Then
		If Not BonusStage3Section2(True) Then
			BonusStage3SB($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 2
	EndIf
	If $iSection == 2 Then
		If Not BonusStage3Section3(True) Then
			BonusStage3SB($iCurrentSection + $iTotalSections)
			Return
		EndIf
		$iCurrentSection += 1
		$iSection = 3
	EndIf
	If $iSection == 3 Then
		If Not BonusStage3Section4(True) Then
			BonusStage3SB($iCurrentSection + $iTotalSections)
			Return
		EndIf
	EndIf

EndFunc   ;==>BonusStage3SB

Func BonusStage3Section1($bSpiritBoost = False)
	; Section 1 sync
	FindPixelUntilFound(520, 200, 580, 250, 0xFFFFFF)
	Sleep(360)
	;Section 1 start
	cSend(140, 530) ;1
	cSend(70, 640) ;2
	cSend(80, 740) ;3
	cSend(150, 765) ;4
	cSend(65, 625) ;5
	cSend(65, 500) ; 6

	FindPixelUntilFound(540, 335, 555, 360, 0xFFFFFF, 700)
	cSend(150, 750) ;7
	cSend(200, 200) ;8

	FindPixelUntilFound(390, 230, 410, 250, 0xFFFFFF, 3500)
	cSend(130, 545) ;9
	cSend(70, 620) ;10
	cSend(80, 400) ;11
	FindPixelUntilFound(500, 200, 515, 250, 0xFFFFFF, 1500)

	cSend(150, 755) ;12
	cSend(65, 625) ;13
	cSend(65, 500) ;14

	FindPixelUntilFound(540, 335, 555, 360, 0xFFFFFF, 700)
	cSend(180, 740) ;15
	cSend(200, $bSpiritBoost ? 1510 : 1530) ;16 (previously 1490)

	cSend(110, 580) ;17
	cSend(65, 640) ;18
	cSend(80, 740) ;19
	cSend(150, 765) ;20

	cSend(130, 560) ;21
	cSend(70, 650) ;22

	Sleep(800)

	If CollectLootBS3($bSpiritBoost, 21) == False Then Return False
	WriteInLogs(GetBS3LogText($bSpiritBoost) & " Section 1 Complete")

	Return True
EndFunc   ;==>BonusStage3Section1

Func BonusStage3Section2($bSpiritBoost = False)
	; Section 2 sync
	FindPixelUntilFound(306, 200, 309, 275, 0xFFFFFF)
	; Section 2 start

	For $iX = 1 To 2
		cSend(80, 440) ;1
		cSend(95, $bSpiritBoost ? 660 : 665) ;2
		cSend(105, 500) ;3

		FindPixelUntilFound(475, 445, 482, 475, 0xFFFFFF, 1000)

		cSend(79, 601) ;4
		; Jump 5: only the first lap with Spirit Boost needs the longer 1020 ms delay,
		; every other case keeps the original 980 ms
		If $bSpiritBoost And $iX = 1 Then
			cSend(63, 1020) ;5
		Else
			cSend(63, 980) ;5
		EndIf
		cSend(82, 440) ;6
		cSend(95, $bSpiritBoost ? 660 : 650) ;7 (previously 660 for both)

		cSend(48, 750) ;8
		FindPixelUntilFound(515, 265, 522, 285, 0xFFFFFF, 1200)

		cSend(63, 500) ;9
		BonusStage3WallJump(1) ; 10
		Sleep(80)
		BonusStage3WallJump(1) ; 11
		Sleep(300)
		BonusStage3WallJump(4) ; 12

		FindPixelUntilFound(306, 200, 309, 275, 0xFFFFFF, 1000)

	Next

	cSend(80, 440)
	cSend(95, 660)

	If CollectLootBS3($bSpiritBoost) == False Then Return False
	WriteInLogs(GetBS3LogText($bSpiritBoost) & " Section 2 Complete")
	Return True
EndFunc   ;==>BonusStage3Section2

Func BonusStage3Section3($bSpiritBoost = False)
	Local $bUpperWay = False
	;Stage 3 sync
	FindPixelUntilFound(280, 385, 330, 435, 0xFFFFFF)
	Sleep(600)

	For $iX = 1 To 2
		If $bUpperWay Then
			BonusStage3WallJump()
			$bUpperWay = False
		Else
			cSend(120, 100) ;1

			FindPixelUntilFound(205, 395, 215, 410, 0xFFFFFF, 780)

			cSend(95, 225) ;2
			BonusStage3WallJump() ;3
		EndIf

		Sleep(2000) ;4

		cSend(300, 500) ;5
		BonusStage3WallJump() ;6
		FindPixelUntilFound(205, 395, 215, 410, 0xFFFFFF, 900)

		If $iX < 3 Then
			cSend(95, 250) ;7
			BonusStage3WallJump(1, 715) ;8
			BonusStage3WallJump($bSpiritBoost ? 6 : 4) ;9 (previously 6 for both)

			Local $bFound = FindPixelUntilFound(300, 415, 330, 435, 0xFFFFFF, $bSpiritBoost ? 1000 : 2500)
			If $bFound == False Then
				$bUpperWay = True
			Else
				Sleep(2500)
			EndIf

			Sleep(150)
		EndIf
	Next

	If CollectLootBS3($bSpiritBoost) == False Then Return False
	WriteInLogs(GetBS3LogText($bSpiritBoost) & " Section 3 Complete")
	Return True
EndFunc   ;==>BonusStage3Section3

Func BonusStage3WallJump($iCount = 5, $iSleep = 50)
	For $iX = 1 To $iCount
		cSend(30, $iSleep) ;2
	Next
EndFunc   ;==>BonusStage3WallJump

Func BonusStage3Section4($bSpiritBoost = False)
	;Section 4 sync
	FindPixelUntilFound(330, 170, 380, 195, 0xFFFFFF)
	;Section 4 Starts
	If Not $bSpiritBoost Then
		For $iX = 1 To 5
			cSend(300, 600) ;1

			cSend(300, 420) ;2

			cSend(35, 748) ;3
			cSend(35, 540) ;4
			cSend(35, 1160) ;5s
		Next
	Else
		For $iX = 1 To 14
			cSend(110, 1180) ;1
		Next

		cSend(300, 300)
	EndIf

	If CollectLootBS3($bSpiritBoost, 25, False) == False Then Return False
	WriteInLogs(GetBS3LogText($bSpiritBoost) & " Section 4 Complete")
	Return True
EndFunc   ;==>BonusStage3Section4

Func GetBS3LogText($bSpiritBoost)
	Return "BonusStage3" & ($bSpiritBoost ? "SB" : "")
EndFunc   ;==>GetBS3LogText

Func CollectLootBS3($bSpiritBoost, $iCount = 25, $bStopEarly = True)
	If BonusStage3Fail($bSpiritBoost) Then
		Return False
	EndIf
	;Section 3 Collection
	For $iX = 1 To $iCount
		; Check if next section already begins then end earlier
		If $bStopEarly = True And $iX > 8 Then
			$aPos = FindPixelUntilFound(1100, 240, 1100, 440, 0x8D87A2, 480)
			If IsArray($aPos) Then ExitLoop
		Else
			Sleep(500)
		EndIf

		cSend(0, 0)
	Next
	If BonusStage3Fail($bSpiritBoost) Then
		Return False
	EndIf

	Return True
EndFunc
