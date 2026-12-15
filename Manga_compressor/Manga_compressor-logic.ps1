# Manga Chapter Compressor - localized PowerShell utility.
# Combines chapter archives or image folders into one CBZ or separate volume files.
# Requirements: Windows 10/11, Windows PowerShell 5.1 or PowerShell 7+.

$ErrorActionPreference = 'Stop'

$ImageExtensions = @('.jpg', '.jpeg', '.png', '.webp', '.gif', '.bmp', '.avif', '.tif', '.tiff')
$ArchiveExtensions = @('.cbz', '.zip')
$ExportFolderName = 'CBZ_Export'

# Detect the Windows display language. Russian is supported; English is the fallback.
$script:IsRussian = (Get-UICulture).TwoLetterISOLanguageName -eq 'ru'
$script:Text = if ($script:IsRussian) {
    @{
        Header = ' Manga Compressor | Создание CBZ-архивов для читалки'
        FolderDialog = 'Выберите папку одной манги (папку с главами или архивами CBZ/ZIP).'
        ArchiveReadError = 'Не удалось прочитать архив «{0}»: {1}. Экспорт отменён, чтобы не пропустить главы.'
        EmptyGroup = 'В выбранной группе нет изображений.'
        MissingPage = 'Не найдена страница {0} внутри {1}'
        ProgressActivity = 'Создание CBZ: {0}'
        Cancelled = 'Папка не выбрана. Работа отменена.'
        SelectedFolder = 'Выбрана папка: {0}'
        WhatToDo = 'Что сделать с главами?'
        MergeChoice = 'Собрать всё в один CBZ'
        SplitChoice = 'Разделить по томам (по обозначениям в именах архивов/папок)'
        PreviewChoice = 'Проверить распределение по томам без экспорта'
        ReviewChoice = 'Проверить и вручную изменить тома перед экспортом'
        ReviewRow = '  [{0}] {1} — {2}'
        ReviewUnassigned = 'том не определён'
        ReviewPrompt = 'Введите номер главы и том через пробел (пример: 3 2), Enter — экспорт, Q — отмена'
        ReviewInvalid = 'Укажите номер главы из списка и целый номер тома больше нуля.'
        ReviewBlocked = 'Осталось глав без тома: {0}. Назначьте им том или введите Q.'
        ReviewCancelled = 'Экспорт отменён. Файлы не записаны.'
        ModePrompt = 'Ваш выбор [1/2/3/4]'
        ModeInvalid = 'Введите 1, 2, 3 или 4.'
        MangaPrompt = 'Название манги'
        MangaNameEmpty = 'Название манги не может быть пустым.'
        Scanning = 'Ищу главы и архивы...'
        NoImages = 'Изображения не найдены. Выберите папку одной манги, внутри которой находятся папки глав или архивы CBZ/ZIP.'
        FoundChapters = 'Найдено глав: {0}'
        FoundPages = 'Найдено страниц: {0}'
        VolumeSummary = 'Том {0}: глав — {1}, страниц — {2}'
        VolumeMissing = 'Нет номера тома: {0}'
        VolumeConflict = 'Противоречивые номера томов ({0}): {1}'
        VolumeInvalid = 'Недопустимый номер тома ({0}): {1}'
        VolumeUnresolved = 'Не удалось однозначно определить том для {0} глав. Назначьте тома в режиме 4 или выберите режим 1. Файлы не записаны.'
        VolumePreviewDone = 'Распределение проверено. Файлы не записаны.'
        VolumeLabel = 'Том {0}'
        ResultSaved = 'Результат будет сохранён в: {0}'
        Creating = 'Создаю {0}...'
        Created = 'Готово: {0}'
        AllDone = 'Все архивы успешно созданы!'
        OutputFolder = 'Папка: {0}'
        CleanupError = 'Не удалось удалить {0}: {1}'
        Error = 'Ошибка: {0}'
        ClosePrompt = 'Нажмите Enter, чтобы закрыть окно...'
    }
} else {
    @{
        Header = ' Manga Compressor | Create CBZ archives for e-readers'
        FolderDialog = 'Select the folder containing one manga title (chapter folders or CBZ/ZIP archives).'
        ArchiveReadError = 'Could not read archive "{0}": {1}. Export cancelled to avoid missing chapters.'
        EmptyGroup = 'The selected group contains no images.'
        MissingPage = 'Page {0} was not found inside {1}'
        ProgressActivity = 'Creating CBZ: {0}'
        Cancelled = 'No folder selected. Operation cancelled.'
        SelectedFolder = 'Selected folder: {0}'
        WhatToDo = 'What would you like to do with the chapters?'
        MergeChoice = 'Merge everything into one CBZ'
        SplitChoice = 'Split into volumes (using labels in archive/folder names)'
        PreviewChoice = 'Preview volume assignments without exporting'
        ReviewChoice = 'Review and manually change volume assignments before export'
        ReviewRow = '  [{0}] {1} — {2}'
        ReviewUnassigned = 'unassigned'
        ReviewPrompt = 'Enter chapter and volume numbers separated by a space (e.g. 3 2), Enter to export, or Q to cancel'
        ReviewInvalid = 'Enter a chapter number from the list and a positive whole volume number.'
        ReviewBlocked = '{0} chapter(s) still need a volume. Assign them or enter Q.'
        ReviewCancelled = 'Export cancelled. No files were written.'
        ModePrompt = 'Choose [1/2/3/4]'
        ModeInvalid = 'Enter 1, 2, 3 or 4.'
        MangaPrompt = 'Manga title'
        MangaNameEmpty = 'Manga title cannot be empty.'
        Scanning = 'Scanning for chapters and archives...'
        NoImages = 'No images found. Select one manga folder containing chapter folders or CBZ/ZIP archives.'
        FoundChapters = 'Detected chapters: {0}'
        FoundPages = 'Detected pages: {0}'
        VolumeSummary = 'Volume {0}: {1} chapter(s), {2} page(s)'
        VolumeMissing = 'Missing volume number: {0}'
        VolumeConflict = 'Conflicting volume numbers ({0}): {1}'
        VolumeInvalid = 'Invalid volume number ({0}): {1}'
        VolumeUnresolved = 'Could not assign {0} chapter(s) unambiguously. Assign volumes in mode 4 or use mode 1. No files were written.'
        VolumePreviewDone = 'Volume assignments checked. No files were written.'
        VolumeLabel = 'Volume {0}'
        ResultSaved = 'Output will be saved to: {0}'
        Creating = 'Creating {0}...'
        Created = 'Created: {0}'
        AllDone = 'All archives were created successfully!'
        OutputFolder = 'Folder: {0}'
        CleanupError = 'Could not remove {0}: {1}'
        Error = 'Error: {0}'
        ClosePrompt = 'Press Enter to close this window...'
    }
}

function Get-NaturalKey {
    param([Parameter(Mandatory = $true)][string]$Value)

    $lower = $Value.ToLowerInvariant()
    return [regex]::Replace($lower, '\d+', {
        param($match)
        try {
            return ([int64]$match.Value).ToString('D20')
        }
        catch {
            return $match.Value.PadLeft(20, '0')
        }
    })
}

function Get-VolumeLabels {
    param([string[]]$Names)

    $numbers = New-Object System.Collections.Generic.List[int]
    $invalid = New-Object System.Collections.Generic.List[string]
    $prefix = '(?i)(?<![\p{L}\p{N}])(?:том|tom|volume|vol|v)[\s._-]*(?<number>[0-9]+)'
    $suffix = '(?i)(?<![\p{L}\p{N}])(?<number>[0-9]+)[\s._-]*(?:том|tom|volume|vol)(?![\p{L}\p{N}])'
    foreach ($name in $Names) {
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        # A marker already used by a prefix cannot also consume a preceding chapter number.
        $labelMatches = @([regex]::Matches($name, $prefix)) +
                   @([regex]::Matches([regex]::Replace($name, $prefix, '#'), $suffix))
        foreach ($label in $labelMatches) {
            $digits = $label.Groups['number'].Value
            $number = 0
            if ([int]::TryParse($digits.TrimStart('0'), [ref]$number) -and $number -gt 0) {
                if (-not $numbers.Contains($number)) { $numbers.Add($number) }
            } elseif (-not $invalid.Contains($digits)) {
                $invalid.Add($digits)
            }
        }
    }

    return [pscustomobject]@{
        Numbers = $numbers.ToArray()
        Invalid = $invalid.ToArray()
    }
}

function Resolve-ChapterVolume {
    param([string]$Root, [string]$RelativeDir, [string]$ArchiveName)

    $names = @($ArchiveName)
    if (-not [string]::IsNullOrWhiteSpace($RelativeDir)) { $names += $RelativeDir -split '[\\/]' }
    $labels = Get-VolumeLabels -Names $names
    if ($labels.Numbers.Count -eq 0 -and $labels.Invalid.Count -eq 0) {
        $labels = Get-VolumeLabels -Names @((Split-Path -Leaf $Root))
    }

    $volume = $null
    if ($labels.Numbers.Count -eq 1 -and $labels.Invalid.Count -eq 0) { $volume = $labels.Numbers[0] }
    return [pscustomobject]@{ Number = $volume; Labels = $labels }
}

function Show-VolumePlan {
    param([object[]]$Chapters, [switch]$ListChapters, [switch]$AllowUnresolved)

    $groups = @{}
    $unresolved = 0
    Write-Host ''
    foreach ($chapter in $Chapters) {
        if ($null -ne $chapter.Volume) {
            $number = $chapter.Volume
            if (-not $groups.ContainsKey($number)) {
                $groups[$number] = New-Object System.Collections.Generic.List[object]
            }
            $groups[$number].Add($chapter)
            continue
        }

        $unresolved++
        $labels = $chapter.VolumeLabels
        if ($labels.Invalid.Count -gt 0) {
            Write-Host ($script:Text.VolumeInvalid -f ($labels.Invalid -join ', '), $chapter.RelativeName) -ForegroundColor Yellow
        } elseif ($labels.Numbers.Count -gt 1) {
            Write-Host ($script:Text.VolumeConflict -f (($labels.Numbers | Sort-Object) -join ', '), $chapter.RelativeName) -ForegroundColor Yellow
        } else {
            Write-Host ($script:Text.VolumeMissing -f $chapter.RelativeName) -ForegroundColor Yellow
        }
    }

    foreach ($number in @($groups.Keys | Sort-Object { [int]$_ })) {
        $pages = 0
        foreach ($chapter in $groups[$number]) { $pages += $chapter.Pages.Count }
        Write-Host ($script:Text.VolumeSummary -f $number, $groups[$number].Count, $pages) -ForegroundColor Cyan
        if ($ListChapters) {
            foreach ($chapter in $groups[$number]) { Write-Host ('  ' + $chapter.RelativeName) }
        }
    }
    if ($unresolved -gt 0 -and -not $AllowUnresolved) { throw ($script:Text.VolumeUnresolved -f $unresolved) }
    return $groups
}

function Write-NumberedChapter {
    param([int]$Index, [object]$Chapter)

    $assignment = if ($null -eq $Chapter.Volume) { $script:Text.ReviewUnassigned }
                  else { $script:Text.VolumeLabel -f $Chapter.Volume }
    Write-Host ($script:Text.ReviewRow -f $Index, $Chapter.RelativeName, $assignment)
}

function Edit-VolumePlan {
    param([object[]]$Chapters)

    while ($true) {
        $command = Read-Host $script:Text.ReviewPrompt
        if ($null -eq $command -or $command.Trim() -eq 'q') { return $false }
        if ([string]::IsNullOrWhiteSpace($command)) {
            $remaining = @($Chapters | Where-Object { $null -eq $_.Volume }).Count
            if ($remaining -eq 0) { return $true }
            Write-Host ($script:Text.ReviewBlocked -f $remaining) -ForegroundColor Yellow
            continue
        }

        $parts = $command.Trim() -split '\s+'
        $index = 0
        $volume = 0
        if ($parts.Count -ne 2 -or $parts[0] -notmatch '^[0-9]+$' -or
            $parts[1] -notmatch '^[0-9]+$' -or
            -not [int]::TryParse($parts[0], [ref]$index) -or
            -not [int]::TryParse($parts[1], [ref]$volume) -or
            $index -lt 1 -or $index -gt $Chapters.Count -or $volume -lt 1) {
            Write-Host $script:Text.ReviewInvalid -ForegroundColor Yellow
            continue
        }

        $Chapters[$index - 1].Volume = $volume
        Write-NumberedChapter -Index $index -Chapter $Chapters[$index - 1]
    }
}

function ConvertTo-SafeFileName {
    param([string]$Value)

    $safe = [regex]::Replace($Value, '[<>:"/\\|?*\x00-\x1F]', '_')
    $safe = [regex]::Replace($safe, '\s+', ' ').Trim()
    $safe = $safe.TrimEnd([char[]]@('.', ' '))
    if ([string]::IsNullOrWhiteSpace($safe)) { return 'Manga' }
    return $safe
}

function Get-UniqueOutputPath {
    param(
        [string]$Folder,
        [string]$FileName
    )

    $candidate = Join-Path $Folder $FileName
    if (-not (Test-Path -LiteralPath $candidate)) { return $candidate }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $extension = [System.IO.Path]::GetExtension($FileName)
    $number = 2
    do {
        $candidate = Join-Path $Folder ("{0}_{1}{2}" -f $baseName, $number, $extension)
        $number++
    } while (Test-Path -LiteralPath $candidate)

    return $candidate
}

function Select-MangaFolder {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = $script:Text.FolderDialog
    $dialog.ShowNewFolderButton = $false

    try {
        $result = $dialog.ShowDialog()
        if ($result -eq [System.Windows.Forms.DialogResult]::OK -and -not [string]::IsNullOrWhiteSpace($dialog.SelectedPath)) {
            return $dialog.SelectedPath
        }
        return $null
    }
    finally {
        $dialog.Dispose()
    }
}

function Find-Chapters {
    param([Parameter(Mandatory = $true)][string]$Root)

    $chapters = New-Object System.Collections.Generic.List[object]
    $allFiles = @(Get-ChildItem -LiteralPath $Root -File -Recurse -Force -ErrorAction SilentlyContinue |
        Where-Object {
            $_.FullName -notmatch '(?i)(^|[\\/])CBZ_Export([\\/]|$)' -and
            $_.FullName.Substring($Root.Length) -notmatch '(^|[\\/])\.[^\\/]+'
        })

    # 1) Каждый CBZ/ZIP является отдельной главой.
    # Раньше архивы из одной папки объединялись в одну группу, из-за чего
    # определялся только первый найденный номер тома.
    foreach ($file in @($allFiles | Where-Object {
        $ArchiveExtensions -contains $_.Extension.ToLowerInvariant()
    })) {
        $pageRefs = New-Object System.Collections.Generic.List[object]
        $inputZip = $null
        try {
            $inputZip = [System.IO.Compression.ZipFile]::OpenRead($file.FullName)
            $members = @($inputZip.Entries | Where-Object {
                -not [string]::IsNullOrEmpty($_.Name) -and
                $ImageExtensions -contains [System.IO.Path]::GetExtension($_.FullName).ToLowerInvariant()
            } | Sort-Object { Get-NaturalKey $_.FullName })

            foreach ($member in $members) {
                $pageRefs.Add([pscustomobject]@{
                    Path = $file.FullName
                    EntryName = $member.FullName
                    Name = $member.Name
                    IsArchived = $true
                    SortKey = Get-NaturalKey $member.FullName
                })
            }
        }
        catch {
            throw ($script:Text.ArchiveReadError -f $file.FullName, $_.Exception.Message)
        }
        finally {
            if ($null -ne $inputZip) { $inputZip.Dispose() }
        }

        if ($pageRefs.Count -eq 0) { continue }

        $relativeDir = $file.DirectoryName.Substring($Root.Length).TrimStart([char[]]@('\', '/'))
        $relativeName = if ([string]::IsNullOrWhiteSpace($relativeDir)) {
            $file.BaseName
        } else {
            ($relativeDir -replace '\\', '/') + '/' + $file.BaseName
        }

        $assignment = Resolve-ChapterVolume -Root $Root -RelativeDir $relativeDir -ArchiveName $file.BaseName

        $chapters.Add([pscustomobject]@{
            RelativeName = $relativeName
            Pages = @($pageRefs.ToArray())
            Volume = $assignment.Number
            VolumeLabels = $assignment.Labels
        })
    }

    # 2) Изображения, лежащие непосредственно в папках, считаются одной главой на папку.
    $imageFiles = @($allFiles | Where-Object {
        $ImageExtensions -contains $_.Extension.ToLowerInvariant()
    })
    foreach ($group in @($imageFiles | Group-Object -Property DirectoryName)) {
        $directory = $group.Name
        $pageRefs = New-Object System.Collections.Generic.List[object]

        foreach ($file in $group.Group) {
            $pageRefs.Add([pscustomobject]@{
                Path = $file.FullName
                EntryName = $null
                Name = $file.Name
                IsArchived = $false
                SortKey = Get-NaturalKey $file.Name
            })
        }

        if ($pageRefs.Count -eq 0) { continue }

        $relativeDir = $directory.Substring($Root.Length).TrimStart([char[]]@('\', '/'))
        if ([string]::IsNullOrWhiteSpace($relativeDir)) {
            $relativeName = Split-Path -Leaf $Root
        } else {
            $relativeName = $relativeDir -replace '\\', '/'
        }

        $assignment = Resolve-ChapterVolume -Root $Root -RelativeDir $relativeDir

        $chapters.Add([pscustomobject]@{
            RelativeName = $relativeName
            Pages = @($pageRefs.ToArray())
            Volume = $assignment.Number
            VolumeLabels = $assignment.Labels
        })
    }

    return @($chapters | Sort-Object { Get-NaturalKey $_.RelativeName })
}

function New-CbzArchive {
    param(
        [Parameter(Mandatory = $true)][object[]]$Chapters,
        [Parameter(Mandatory = $true)][string]$OutputPath,
        [Parameter(Mandatory = $true)][string]$Label
    )

    $total = 0
    foreach ($chapter in $Chapters) { $total += $chapter.Pages.Count }
    if ($total -le 0) { throw $script:Text.EmptyGroup }

    $completed = 0
    $startTime = Get-Date
    $outputStream = $null
    $outputZip = $null
    $inputZip = $null
    $currentInputPath = $null

    try {
        $outputStream = [System.IO.File]::Open(
            $OutputPath,
            [System.IO.FileMode]::CreateNew,
            [System.IO.FileAccess]::ReadWrite,
            [System.IO.FileShare]::None
        )
        $outputZip = [System.IO.Compression.ZipArchive]::new(
            $outputStream,
            [System.IO.Compression.ZipArchiveMode]::Create,
            $false
        )

        foreach ($chapter in $Chapters) {
            foreach ($page in $chapter.Pages) {
                $inputStream = $null
                $pageOutputStream = $null
                try {
                    if ($page.IsArchived) {
                        if ($currentInputPath -ne $page.Path) {
                            if ($null -ne $inputZip) { $inputZip.Dispose() }
                            $inputZip = [System.IO.Compression.ZipFile]::OpenRead($page.Path)
                            $currentInputPath = $page.Path
                        }
                        $inputEntry = $inputZip.GetEntry($page.EntryName)
                        if ($null -eq $inputEntry) {
                            throw ($script:Text.MissingPage -f $page.EntryName, $page.Path)
                        }
                        $inputStream = $inputEntry.Open()
                    }
                    else {
                        $inputStream = [System.IO.File]::OpenRead($page.Path)
                    }

                    $extension = [System.IO.Path]::GetExtension($page.Name).ToLowerInvariant()
                    if ($ImageExtensions -notcontains $extension) { $extension = '.jpg' }
                    $entryName = '{0:D7}{1}' -f ($completed + 1), $extension
                    $outputEntry = $outputZip.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::NoCompression)
                    $pageOutputStream = $outputEntry.Open()
                    $inputStream.CopyTo($pageOutputStream)
                }
                finally {
                    if ($null -ne $pageOutputStream) { $pageOutputStream.Dispose() }
                    if ($null -ne $inputStream) { $inputStream.Dispose() }
                }

                $completed++
                $percent = [math]::Floor(($completed / $total) * 100)
                $elapsed = (Get-Date) - $startTime
                $remaining = 0
                if ($completed -gt 0) {
                    $remaining = [int][math]::Max(0, ($elapsed.TotalSeconds / $completed) * ($total - $completed))
                }
                $currentName = [System.IO.Path]::GetFileName($page.Name)
                Write-Progress -Activity ($script:Text.ProgressActivity -f $Label) `
                    -Status ("{0}% | {1}/{2} | {3}" -f $percent, $completed, $total, $currentName) `
                    -PercentComplete $percent -SecondsRemaining $remaining
            }
        }
    }
    finally {
        Write-Progress -Activity ($script:Text.ProgressActivity -f $Label) -Completed
        if ($null -ne $inputZip) { $inputZip.Dispose() }
        if ($null -ne $outputZip) { $outputZip.Dispose() }
        if ($null -ne $outputStream) { $outputStream.Dispose() }
    }
}

$exitCode = 0
try {
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    Clear-Host
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host $script:Text.Header -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host ''

    $root = Select-MangaFolder
    if ([string]::IsNullOrWhiteSpace($root)) {
        Write-Host $script:Text.Cancelled -ForegroundColor Yellow
        exit 0
    }

    Write-Host ($script:Text.SelectedFolder -f $root) -ForegroundColor Gray
    Write-Host ''
    Write-Host $script:Text.WhatToDo -ForegroundColor Cyan
    Write-Host ("  1 - {0}" -f $script:Text.MergeChoice)
    Write-Host ("  2 - {0}" -f $script:Text.SplitChoice)
    Write-Host ("  3 - {0}" -f $script:Text.PreviewChoice)
    Write-Host ("  4 - {0}" -f $script:Text.ReviewChoice)

    do {
        $mode = Read-Host $script:Text.ModePrompt
        if ($mode -notin @('1', '2', '3', '4')) { Write-Host $script:Text.ModeInvalid -ForegroundColor Yellow }
    } while ($mode -notin @('1', '2', '3', '4'))

    if ($mode -in @('1', '2')) {
        $mangaNameInput = Read-Host $script:Text.MangaPrompt
        if ([string]::IsNullOrWhiteSpace($mangaNameInput)) {
            throw $script:Text.MangaNameEmpty
        }
        $mangaName = ConvertTo-SafeFileName $mangaNameInput
    }

    Write-Host ''
    Write-Host $script:Text.Scanning -ForegroundColor Cyan
    $chapters = @(Find-Chapters -Root $root)
    if ($chapters.Count -eq 0) {
        throw $script:Text.NoImages
    }

    $totalPages = 0
    foreach ($chapter in $chapters) { $totalPages += $chapter.Pages.Count }
    Write-Host ($script:Text.FoundChapters -f $chapters.Count) -ForegroundColor Green
    Write-Host ($script:Text.FoundPages -f $totalPages) -ForegroundColor Green

    if ($mode -in @('2', '4')) {
        for ($i = 0; $i -lt $chapters.Count; $i++) {
            Write-NumberedChapter -Index ($i + 1) -Chapter $chapters[$i]
        }
    }
    if ($mode -eq '4') {
        $null = Show-VolumePlan -Chapters $chapters -AllowUnresolved
        if (-not (Edit-VolumePlan -Chapters $chapters)) {
            Write-Host $script:Text.ReviewCancelled -ForegroundColor Yellow
            exit 0
        }
        $mangaNameInput = Read-Host $script:Text.MangaPrompt
        if ([string]::IsNullOrWhiteSpace($mangaNameInput)) {
            throw $script:Text.MangaNameEmpty
        }
        $mangaName = ConvertTo-SafeFileName $mangaNameInput
    }
    if ($mode -ne '1') {
        $volumeGroups = Show-VolumePlan -Chapters $chapters -ListChapters:($mode -eq '3')
        if ($mode -eq '3') {
            Write-Host $script:Text.VolumePreviewDone -ForegroundColor Green
            Write-Host ''
            Write-Host $script:Text.ClosePrompt
            [void](Read-Host)
            exit 0
        }
    }

    $outputFolder = Join-Path $root $ExportFolderName
    New-Item -ItemType Directory -Path $outputFolder -Force | Out-Null

    $jobs = New-Object System.Collections.Generic.List[object]
    if ($mode -eq '1') {
        $outputPath = Get-UniqueOutputPath -Folder $outputFolder -FileName ("{0}.cbz" -f $mangaName)
        $jobs.Add([pscustomobject]@{ Chapters = $chapters; OutputPath = $outputPath; Label = $mangaName })
    }
    else {
        foreach ($volume in @($volumeGroups.Keys | Sort-Object { [int]$_ })) {
            $fileName = "{0}-tom-{1}.cbz" -f $mangaName, $volume
            $outputPath = Get-UniqueOutputPath -Folder $outputFolder -FileName $fileName
            $jobs.Add([pscustomobject]@{
                Chapters = @($volumeGroups[$volume].ToArray())
                OutputPath = $outputPath
                Label = ($script:Text.VolumeLabel -f $volume)
            })
        }
    }

    Write-Host ''
    Write-Host ($script:Text.ResultSaved -f $outputFolder) -ForegroundColor Gray

    # Build every archive in the destination filesystem before publishing any of them.
    $stagingFolder = Join-Path $outputFolder ('.cbz-work-' + [guid]::NewGuid().ToString('N'))
    $stagedJobs = New-Object System.Collections.Generic.List[object]
    $publishedPaths = New-Object System.Collections.Generic.List[string]
    New-Item -ItemType Directory -Path $stagingFolder | Out-Null
    try {
        foreach ($job in $jobs) {
            Write-Host ''
            Write-Host ($script:Text.Creating -f [System.IO.Path]::GetFileName($job.OutputPath)) -ForegroundColor Cyan
            $stagedPath = Join-Path $stagingFolder ('{0}.tmp' -f ($stagedJobs.Count + 1))
            New-CbzArchive -Chapters $job.Chapters -OutputPath $stagedPath -Label $job.Label
            $stagedJobs.Add([pscustomobject]@{ StagedPath = $stagedPath; OutputPath = $job.OutputPath })
        }

        foreach ($stagedJob in $stagedJobs) {
            # File.Move without an overwrite flag leaves any competing destination intact.
            [System.IO.File]::Move($stagedJob.StagedPath, $stagedJob.OutputPath)
            $publishedPaths.Add($stagedJob.OutputPath)
        }
    }
    catch {
        foreach ($publishedPath in $publishedPaths) {
            try { [System.IO.File]::Delete($publishedPath) }
            catch { Write-Warning ($script:Text.CleanupError -f $publishedPath, $_.Exception.Message) }
        }
        throw
    }
    finally {
        try { Remove-Item -LiteralPath $stagingFolder -Recurse -Force -ErrorAction Stop }
        catch { Write-Warning ($script:Text.CleanupError -f $stagingFolder, $_.Exception.Message) }
    }

    foreach ($publishedPath in $publishedPaths) {
        Write-Host ($script:Text.Created -f $publishedPath) -ForegroundColor Green
    }

    Write-Host ''
    Write-Host $script:Text.AllDone -ForegroundColor Green
    Write-Host ($script:Text.OutputFolder -f $outputFolder) -ForegroundColor Gray
}
catch {
    $exitCode = 1
    Write-Host ''
    Write-Host ($script:Text.Error -f $_.Exception.Message) -ForegroundColor Red
}

Write-Host ''
Write-Host $script:Text.ClosePrompt
[void](Read-Host)
exit $exitCode
