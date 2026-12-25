#include-once
#include <File.au3>
#include "Common.au3"
#Region LogEx.au3 - #FUNCTION#

; #FUNCTION# ====================================================================================================================
; Description ...: Loads the Log from previous session
; Parameters ....: $iLogPath             - Path to the log file
;                  $iLog                 - Edit control
; Return values .:
; ===============================================================================================================================
Func LoadLog($iLog)
	Sleep(100)
	Local $iBS2Section1 = 0, $iBS2Section2 = 0, $iBS2Section3 = 0, $iBS2Section4 = 0, $iBS2Failed = 0, $iBS2Retried = 0, _
			$iBS2Section1SB = 0, $iBS2Section2SB = 0, $iBS2Section3SB = 0, $iBS2Section4SB = 0, $iBonusStage2 = 0, $iBonusStage2SB = 0, _
			$iBS3Section1 = 0, $iBS3Section2 = 0, $iBS3Section3 = 0, $iBS3Section4 = 0, $iBS3Failed = 0, $iBS3FailedSB = 0, $iBS3Retried = 0, $iBS3RetriedSB = 0, _
			$iBS3Section1SB = 0, $iBS3Section2SB = 0, $iBS3Section3SB = 0, $iBS3Section4SB = 0, $iBonusStage3 = 0, $iBonusStage3SB = 0, _
			$iMinionsClaimed = 0, $iQuestClaimed = 0, $iSilverboxColl = 0, $iMegaHordeRage = 0, $iMegaHordeRageSoul = 0, $iChesthunt = 0, $iPerfectChestHunt = 0, _
			$iAscendingHeights = 0, $iAscendingHeightsWon = 0, $iAscendingHeightsFailed = 0, _
			$iBossFightVictor = 0, $iBossFightVictorWon = 0, $iBossFightVictorLost = 0, _
			$iBossFightKnight = 0, $iBossFightKnightWon = 0, $iBossFightKnightLost = 0, $iBossFightKnightSkipped = 0, _
			$iBossFightSoulStone = 0, $iBossFightSoulStoneWon = 0, $iBossFightSoulStoneLost = 0, _
			$iGrappleRun = 0, $iGrappleRunWon = 0, $iGrappleRunFailed = 0
	Local $hFile = FileOpen("IdleRunnerLogs\Logs.txt", $FO_READ)
	If $hFile <> -1 Then
		While 1
			Local $sLine = FileReadLine($hFile)
			If @error = -1 Then ExitLoop
			; Drop the "yyyy-mm-dd hh:mm:ss : " timestamp that _FileWriteLog puts in front of every message
			$sLine = StringTrimLeft($sLine, 22)
			; Every Soul Stone loss text starts with "Soul Stone Lost": phase 1/2, lost or timed out, and the Spanish
			; texts written by older versions of the script
			If StringLeft($sLine, 15) = "Soul Stone Lost" Then
				$iBossFightSoulStoneLost += 1
				ContinueLoop
			EndIf
			; The Bonus Stage texts are built from parts in BonusStage.au3, so they are matched as plain text here
			Switch $sLine
				Case $sLogSilverBox
					$iSilverboxColl += 1
				Case $sLogMinions, $sLogMinionsDailyBonus
					$iMinionsClaimed += 1
				Case $sLogChestHuntStart, "Chesthunt" ; "Chesthunt" was written by older versions
					$iChesthunt += 1
				Case $sLogChestHuntPerfect
					$iPerfectChestHunt += 1
				Case $sLogQuest
					$iQuestClaimed += 1
				Case $sLogRage
					$iMegaHordeRage += 1
				Case $sLogRageSoulBonus
					$iMegaHordeRageSoul += 1
				Case "BonusStage2SB Section 1 Complete"
					$iBS2Section1SB += 1
				Case "BonusStage2SB Section 2 Complete"
					$iBS2Section2SB += 1
				Case "BonusStage2SB Section 3 Complete"
					$iBS2Section3SB += 1
				Case "BonusStage2SB Section 4 Complete"
					$iBS2Section4SB += 1
				Case "BonusStage2 Section 1 Complete"
					$iBS2Section1 += 1
				Case "BonusStage2 Section 2 Complete"
					$iBS2Section2 += 1
				Case "BonusStage2 Section 3 Complete"
					$iBS2Section3 += 1
				Case "BonusStage2 Section 4 Complete"
					$iBS2Section4 += 1
				Case "BonusStage2 Failed"
					$iBS2Failed += 1
				Case "BonusStage2 Retry", "BonusStage2SB Retry"
					$iBS2Retried += 1
				Case "BonusStage2"
					$iBonusStage2 += 1
				Case "BonusStage2SB"
					$iBonusStage2SB += 1
				Case "BonusStage3SB Section 1 Complete"
					$iBS3Section1SB += 1
				Case "BonusStage3SB Section 2 Complete"
					$iBS3Section2SB += 1
				Case "BonusStage3SB Section 3 Complete"
					$iBS3Section3SB += 1
				Case "BonusStage3SB Section 4 Complete"
					$iBS3Section4SB += 1
				Case "BonusStage3 Section 1 Complete"
					$iBS3Section1 += 1
				Case "BonusStage3 Section 2 Complete"
					$iBS3Section2 += 1
				Case "BonusStage3 Section 3 Complete"
					$iBS3Section3 += 1
				Case "BonusStage3 Section 4 Complete"
					$iBS3Section4 += 1
				Case "BonusStage3 Failed"
					$iBS3Failed += 1
				Case "BonusStage3SB Failed"
					$iBS3FailedSB += 1
				Case "BonusStage3 Retry"
					$iBS3Retried += 1
				Case "BonusStage3SB Retry"
					$iBS3RetriedSB += 1
				Case "BonusStage3"
					$iBonusStage3 += 1
				Case "BonusStage3SB"
					$iBonusStage3SB += 1
				Case $sLogAscendingStart
					$iAscendingHeights += 1
				Case $sLogAscendingWon
					$iAscendingHeightsWon += 1
				Case $sLogAscendingFailed, $sLogAscendingTimeout
					$iAscendingHeightsFailed += 1
				Case $sLogVictorStart
					$iBossFightVictor += 1
				Case $sLogVictorWon
					$iBossFightVictorWon += 1
				Case $sLogVictorLost
					$iBossFightVictorLost += 1
				Case $sLogKnightStart
					$iBossFightKnight += 1
				Case $sLogKnightWon
					$iBossFightKnightWon += 1
				Case $sLogKnightLost
					$iBossFightKnightLost += 1
				Case $sLogKnightSkipped
					$iBossFightKnightSkipped += 1
				Case $sLogSoulStoneStart
					$iBossFightSoulStone += 1
				Case $sLogSoulStoneWon
					$iBossFightSoulStoneWon += 1
				Case $sLogGrappleStart
					$iGrappleRun += 1
				Case $sLogGrappleWon
					$iGrappleRunWon += 1
				Case $sLogGrappleFailed, $sLogGrappleTimeout
					$iGrappleRunFailed += 1
			EndSwitch
		WEnd
		FileClose($hFile)
	EndIf

	Local $iBS2TotalAttempts = $iBonusStage2 + $iBonusStage2SB
	Local $iBS2TotalCompletes = $iBS2Section4 + $iBS2Section4SB
	Local $iBS2SuccessPerc = $iBS2TotalAttempts == 0 ? 0 : Round($iBS2TotalCompletes / $iBS2TotalAttempts * 100, 2)

	Local $iBS3TotalAttempts = $iBonusStage3 + $iBonusStage3SB
	Local $iBS3TotalCompletes = $iBS3Section4 + $iBS3Section4SB
	Local $iBS3SuccessPerc = $iBS3TotalAttempts == 0 ? 0 : Round($iBS3TotalCompletes / $iBS3TotalAttempts * 100, 2)

	Local $iBS3TotalFails = $iBS3Failed + $iBS3FailedSB
	Local $iBS3TotalRetried = $iBS3Retried + $iBS3RetriedSB

	GUICtrlSetData($iLog, "")
	CustomConsole($iLog, "Rage with only MegaHorde: " & $iMegaHordeRage - $iMegaHordeRageSoul)
	CustomConsole($iLog, "Rage with MegaHorde and SoulBonus: " & $iMegaHordeRageSoul)
	CustomConsole($iLog, "Claimed Quest: " & $iQuestClaimed)
	CustomConsole($iLog, "Claimed Minions: " & $iMinionsClaimed)
	CustomConsole($iLog, "ChestHunts: " & $iChesthunt)
	CustomConsole($iLog, "Perfect ChestHunts: " & $iPerfectChestHunt)
	CustomConsole($iLog, "Collected SilverBoxes: " & $iSilverboxColl)
	CustomConsole($iLog, "---------------------BONUS-STAGE-2----------------------")
	CustomConsole($iLog, "Total Attempts: " & $iBS2TotalAttempts)
	CustomConsole($iLog, "Total Completes: " & $iBS2TotalCompletes)
	CustomConsole($iLog, "Retried (Second Wind): " & $iBS2Retried)
	CustomConsole($iLog, "Failed: " & $iBS2Failed)
	CustomConsole($iLog, "Success: " & $iBS2SuccessPerc & "%")
	CustomConsole($iLog, "BS2: Attempts (No Spirit Boost): " & $iBonusStage2)
	CustomConsole($iLog, "BS2: Attempts (Spirit Boost): " & $iBonusStage2SB)
	CustomConsole($iLog, "BS2: Completes (No Spirit Boost): " & $iBS2Section4)
	CustomConsole($iLog, "BS2: Completes (Spirit Boost): " & $iBS2Section4SB)
	CustomConsole($iLog, "BS2: Section 1 Complete (No Spirit Boost): " & $iBS2Section1)
	CustomConsole($iLog, "BS2: Section 2 Complete (No Spirit Boost): " & $iBS2Section2)
	CustomConsole($iLog, "BS2: Section 3 Complete (No Spirit Boost): " & $iBS2Section3)
	CustomConsole($iLog, "BS2: Section 4 Complete (No Spirit Boost): " & $iBS2Section4)
	CustomConsole($iLog, "BS2: Section 1 Complete (Spirit Boost): " & $iBS2Section1SB)
	CustomConsole($iLog, "BS2: Section 2 Complete (Spirit Boost): " & $iBS2Section2SB)
	CustomConsole($iLog, "BS2: Section 3 Complete (Spirit Boost): " & $iBS2Section3SB)
	CustomConsole($iLog, "BS2: Section 4 Complete (Spirit Boost): " & $iBS2Section4SB)
	CustomConsole($iLog, "---------------------BONUS-STAGE-3----------------------")
	CustomConsole($iLog, "Total Attempts: " & $iBS3TotalAttempts)
	CustomConsole($iLog, "Total Completes: " & $iBS3TotalCompletes)
	CustomConsole($iLog, "Retried: " & $iBS3TotalRetried)
	CustomConsole($iLog, "Failed: " & $iBS3TotalFails)
	CustomConsole($iLog, "Success: " & $iBS3SuccessPerc & "%")
	CustomConsole($iLog, "BS3: Attempts (No Spirit Boost): " & $iBonusStage3)
	CustomConsole($iLog, "BS3: Attempts (Spirit Boost): " & $iBonusStage3SB)
	CustomConsole($iLog, "BS3: Completes (No Spirit Boost): " & $iBS3Section4)
	CustomConsole($iLog, "BS3: Completes (Spirit Boost): " & $iBS3Section4SB)
	CustomConsole($iLog, "BS3: Section 1 Complete (No Spirit Boost): " & $iBS3Section1)
	CustomConsole($iLog, "BS3: Section 2 Complete (No Spirit Boost): " & $iBS3Section2)
	CustomConsole($iLog, "BS3: Section 3 Complete (No Spirit Boost): " & $iBS3Section3)
	CustomConsole($iLog, "BS3: Section 4 Complete (No Spirit Boost): " & $iBS3Section4)
	CustomConsole($iLog, "BS3: Section 1 Complete (Spirit Boost): " & $iBS3Section1SB)
	CustomConsole($iLog, "BS3: Section 2 Complete (Spirit Boost): " & $iBS3Section2SB)
	CustomConsole($iLog, "BS3: Section 3 Complete (Spirit Boost): " & $iBS3Section3SB)
	CustomConsole($iLog, "BS3: Section 4 Complete (Spirit Boost): " & $iBS3Section4SB)
	CustomConsole($iLog, "-------------------ASCENDING-HEIGHTS--------------------")
	ShowActivityStats($iLog, "Ascending Heights", $iAscendingHeights, $iAscendingHeightsWon, $iAscendingHeightsFailed, "Failed")
	CustomConsole($iLog, "----------------------BOSS-FIGHTS-----------------------")
	ShowActivityStats($iLog, "Victor Fights", $iBossFightVictor, $iBossFightVictorWon, $iBossFightVictorLost)
	CustomConsole($iLog, "--------------------------------------------------------")
	ShowActivityStats($iLog, "Knight Fights", $iBossFightKnight, $iBossFightKnightWon, $iBossFightKnightLost)
	CustomConsole($iLog, "Knight Fights Skipped (disabled): " & $iBossFightKnightSkipped)
	CustomConsole($iLog, "--------------------------------------------------------")
	ShowActivityStats($iLog, "SoulStone Fights", $iBossFightSoulStone, $iBossFightSoulStoneWon, $iBossFightSoulStoneLost)
	CustomConsole($iLog, "----------------------GRAPPLE-RUN----------------------")
	ShowActivityStats($iLog, "GrappleRun", $iGrappleRun, $iGrappleRunWon, $iGrappleRunFailed, "Failed", True)
EndFunc   ;==>LoadLog

; Shows Done / Won / Lost / Interrupted for one activity.
; Won and Lost are counted from their own log lines. A start with neither (the user stopped the script mid-run, or the
; game or PC closed) is shown as Interrupted, so stopping a session doesn't count as a loss. Clamped at 0 so an
; incomplete or edited log never shows a negative number.
Func ShowActivityStats($iLog, $sName, $iStarted, $iWon, $iLost, $sLostWord = "Lost", $bLast = False)
	Local $iInterrupted = $iStarted - $iWon - $iLost
	If $iInterrupted < 0 Then $iInterrupted = 0
	CustomConsole($iLog, $sName & " Done: " & $iStarted)
	CustomConsole($iLog, $sName & " Won: " & $iWon)
	CustomConsole($iLog, $sName & " " & $sLostWord & ": " & $iLost)
	CustomConsole($iLog, $sName & " Interrupted: " & $iInterrupted, $bLast)
EndFunc   ;==>ShowActivityStats

; #FUNCTION# ====================================================================================================================
; Description ...: Loads the Log with instructions
; Parameters ....: $iLogData                 - Edit control
; Return values .:
; ===============================================================================================================================
Func LoadDataLog($iLogData)
	Sleep(100)
	GUICtrlSetData($iLogData, "")

	If WinExists($sGameWindow) == 1 Then
		Local $aArray = WinGetClientSize($sGameWindow)
		If $aArray[0] == "1280" And $aArray[1] == "720" Then
			CustomConsole($iLogData, "Size of game is correct :" & $aArray[0] & "x" & $aArray[1] & ".")
		Else
			CustomConsole($iLogData, "Size of game is incorrect correct size is: 1280x720.")
			CustomConsole($iLogData, "Your size is: " & $aArray[0] & "x" & $aArray[1] & ".")
		EndIf
	Else
		CustomConsole($iLogData, "Idle Slayer not Active")
	EndIf
	CustomConsole($iLogData, "Set keybinds: jump to up arrow, boost to right arrow.")
	CustomConsole($iLogData, "Only Bonus Stage 2 and 3 works otherwise skip it.")
	CustomConsole($iLogData, "Disable Hard Mode for Bonus Stage 2.")
	CustomConsole($iLogData, "Do not buy the Random Box Vertical Magnet or the Special Random Box Vertical Magnet.")
	CustomConsole($iLogData, "Disable dialogue for Portal in setting.")
	CustomConsole($iLogData, "Enable rounded bulk in setting.")
	CustomConsole($iLogData, "Enable hide locked quest rewards in setting.")
	CustomConsole($iLogData, "The game must be in English.")
	CustomConsole($iLogData, "Game must be in focus.")
	CustomConsole($iLogData, "Ascension Upgrade Leadership Master is mandatory.")
	CustomConsole($iLogData, "Ascension Upgrade Protect is mandatory for Bonus Stage 2.")
	CustomConsole($iLogData, "Ascension Upgrade Board The Platforms is mandatory for")
	CustomConsole($iLogData, "       Bonus Stage 3.")
	CustomConsole($iLogData, "Use Anna Default-Skin for boss fights, Ascending")
	CustomConsole($iLogData, "       Heights and Grapple Run.")
	CustomConsole($iLogData, "Soul Stone Guardian EX boss fight needs:")
	CustomConsole($iLogData, "  - Dark Divinities Buckshot, Aerial Barrage and")
	CustomConsole($iLogData, "       Arrow Choke.")
	CustomConsole($iLogData, "  - Controls: jump on Up arrow (primary) and")
	CustomConsole($iLogData, "       Space (secondary).")
	CustomConsole($iLogData, "  - A +0 bow with the Electroshot skill.")
	CustomConsole($iLogData, "  - A ring with at least +15 attack speed.")
	CustomConsole($iLogData, "Grapple Run needs these game settings:")
	CustomConsole($iLogData, "  - Aim Assist ON, Auto-unhook ON,")
	CustomConsole($iLogData, "       Unhook Mode: Tap or Click.")
	CustomConsole($iLogData, "Run the script as Administrator in Windows 11.")
	CustomConsole($iLogData, "Disable custom cursor in setting.")
	CustomConsole($iLogData, "Tip: Hover over the Text-Boxes")
	CustomConsole($iLogData, "       on the Idle Runner to read what they do!", True)
EndFunc   ;==>LoadDataLog

Func CustomConsole($iComponent, $sText, $bAppend = False)
	If $bAppend Then
		$sText = $sText & "	"
	Else
		$sText = $sText & @CRLF
	EndIf
	GUICtrlSetData($iComponent, $sText, 1)
EndFunc   ;==>CustomConsole
