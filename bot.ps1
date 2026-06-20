$TOKEN    = '8975727878:AAFcLkNfIbBuFHXmgi9iAzT5ATzde88U2oc'
$API_URL  = "https://api.telegram.org/bot$TOKEN"
$DAYS_BEFORE = 3

$family = @(
    @{
        name        = 'Papa'
        displayName = "Папа"
        telegramId  = '849671416'
        appointments = @(
            @{ doctor = "Кардиолог";  date = '2026-06-25'; time = '14:00' }
            @{ doctor = "Терапевт";        date = '2026-06-28'; time = '11:00' }
            @{ doctor = "УЗИ сердца"; date = '2026-07-02'; time = '10:00' }
        )
    }
    @{
        name        = 'Mama'
        displayName = "Мама"
        telegramId  = $null
        appointments = @(
            @{ doctor = "Гинеколог"; date = '2026-06-26'; time = '15:00' }
            @{ doctor = "Терапевт";       date = '2026-06-30'; time = '10:00' }
        )
    }
    @{
        name        = 'Son'
        displayName = "Сын"
        telegramId  = $null
        appointments = @(
            @{ doctor = "Терапевт (диспансеризация)"; date = '2026-07-03'; time = '14:00' }
        )
    }
    @{
        name        = 'Daughter'
        displayName = "Дочка"
        telegramId  = $null
        appointments = @(
            @{ doctor = "Офтальмолог"; date = '2026-07-05'; time = '13:00' }
        )
    }
)

function Send-TelegramMessage($chatId, $text) {
    $body = @{ chat_id = $chatId; text = $text; parse_mode = 'HTML' } | ConvertTo-Json -Compress
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($body)
        $r = Invoke-RestMethod -Uri "$API_URL/sendMessage" -Method Post -Body $bytes -ContentType 'application/json; charset=utf-8'
        if ($r.ok) { Write-Host "  OK -> chat_id=$chatId" }
        else { Write-Host "  ERROR: $($r.description)" }
    } catch { Write-Host "  EXCEPTION: $_" }
}

function Format-RuDate($dateStr) {
    $months = @('',"января","февраля","марта","апреля","мая","июня","июля","августа","сентября","октября","ноября","декабря")
    $d = [datetime]::ParseExact($dateStr, 'yyyy-MM-dd', $null)
    return "$($d.Day) $($months[$d.Month]) $($d.Year)"
}

$today = (Get-Date).Date
Write-Host "========================================"
Write-Host "  Family Health Bot"
Write-Host "  $(Get-Date -Format 'dd.MM.yyyy HH:mm')"
Write-Host "========================================"

$sent = 0
foreach ($member in $family) {
    if (-not $member.telegramId) {
        Write-Host "SKIP $($member.name): no telegramId"
        continue
    }
    foreach ($appt in $member.appointments) {
        $apptDate = [datetime]::ParseExact($appt.date, 'yyyy-MM-dd', $null)
        $diffDays  = ($apptDate.Date - $today).Days
        if ($diffDays -eq $DAYS_BEFORE) {
            $ruDate = Format-RuDate $appt.date
            $dn = [System.Text.Encoding]::Unicode.GetString([System.Text.Encoding]::Unicode.GetBytes($member.displayName))
            $dr = [System.Text.Encoding]::Unicode.GetString([System.Text.Encoding]::Unicode.GetBytes($appt.doctor))
            $text = "❤️ <b>Напоминание о приёме врача!</b>`n`n👤 <b>$dn</b>`n🏥 <b>Врач:</b> $dr`n📅 <b>Дата:</b> $ruDate`n🕐 <b>Время:</b> $($appt.time)`n`n⏰ До приёма осталось <b>$DAYS_BEFORE дня</b>"
            Write-Host "SEND $($member.name) -> $($appt.doctor) ($($appt.date))"
            Send-TelegramMessage $member.telegramId $text
            $sent++
        }
    }
}

if ($sent -eq 0) {
    Write-Host "No reminders today ($($today.ToString('dd.MM.yyyy')))"
    Write-Host "Upcoming reminders:"
    foreach ($member in $family) {
        if (-not $member.telegramId) { continue }
        foreach ($appt in $member.appointments) {
            $apptDate = [datetime]::ParseExact($appt.date, 'yyyy-MM-dd', $null)
            $diffDays  = ($apptDate.Date - $today).Days
            if ($diffDays -gt 0) {
                $reminderDate = $apptDate.AddDays(-$DAYS_BEFORE).ToString('dd.MM.yyyy')
                Write-Host "  -> $($member.name): $($appt.doctor) ($($appt.date)) -- reminder: $reminderDate"
            }
        }
    }
} else {
    Write-Host "Sent $sent reminder(s)."
}
Write-Host "========================================"
