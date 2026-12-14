<# Pilzhut5's RetroMC Nation Population Counter
   Copyright (C) 2026 Pilzhut5

   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, version 3.

   This program is distributed in the hope that it will be useful, but
   WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
   General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program. If not, see <https://www.gnu.org/licenses/>.
#>
# SPDX-License-Identifier: GPL-3.0-only
clear
Write-Host "Pilzhut5's RetroMC Nation Population Counter 1.0" -ForegroundColor Magenta
Write-Host "Copyright (C) 2026 Pilzhut5"
Write-Host "(written without any AI btw)"
Write-Host "------------------------------------------------"
Write-Host -NoNewLine "Obtaining nation list from the RetroMC API..."
$response = Invoke-RestMethod -Uri "https://api.retromc.org/api/v1/nation/getNationList"
if ($response.error) {
    Write-Error "Failed"
    Exit
} else {
    Write-Host "Done" -ForegroundColor Green
}
$nationPlayers = @()
$overallNationPlayers = @()
$output = @()
$counter = 0
ForEach ($Nuuid in $response.nations.uuid) {
    $nationPlayers = @()
    Write-Host -NoNewLine "Getting village list for nation $($response.nations.name[$counter])..."
    $nationResponse = Invoke-RestMethod -Uri "https://api.retromc.org/api/v1/nation/getNation?uuid=$($Nuuid)"
    if ($nationResponse.error) {
        Write-Error "Failed"
        Exit
    } else {
        Write-Host "Done" -ForegroundColor Green
    }
    Write-Host -NoNewLine "Counting members..."
    ForEach ($Vuuid in $nationResponse.villages.uuid) {
        $villageResponse = Invoke-RestMethod -Uri "https://api.retromc.org/api/v1/village/getVillage?uuid=$($Vuuid)"
        if ($villageResponse.error) {
            Write-Error "Failed"
            Exit
        } else {
            Write-Host -NoNewLine "."
        }
        $owner = $villageResponse.owner
        if (!($nationPlayers -contains $owner)) {
            $nationPlayers += $owner
        }
        ForEach ($assistant in $villageResponse.assistants) {
            if (!($nationPlayers -contains $assistant)) {
                $nationPlayers += $assistant
            }
        }
        ForEach ($member in $villageResponse.members) {
            if (!($nationPlayers -contains $member)) {
                $nationPlayers += $member
            }
        }
    }
    #$overallNationPlayers += $nationPlayers.Count
    $output += [PSCustomObject]@{Name=$response.nations.name[$counter];Population=$nationPlayers.Count}
    $counter += 1
    Write-Host "Done" -ForegroundColor Green
}
$output | Format-Table
Pause
