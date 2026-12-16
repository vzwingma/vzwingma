<#
.SYNOPSIS
    Generates GitHub Copilot files (.github/) from Claude Code files (.claude/), the single
    source of truth (ADR 003). One direction only: claude -> github.

    - Agents : Copilot frontmatter generated (name + description from .claude/, model/tools/skills
               derived from the Claude frontmatter, per-agent overrides such as MAINa
               disable-model-invocation from scripts/copilot-mapping.psd1; unmapped Claude tools are
               reported with a warning). Claude `skills:` -> Copilot `skills:` without conventions-<role>
               (rendered as .github/instructions/roles/<role>.template.md) and without vzw-agents:<skill>
               duplicates, plus a "Skills préchargées" notice at the top of the profile. Other Claude-only
               fields (hooks, memory, effort, color, ...) are dropped; a missing `tools` (= all tools)
               and restrictive fields (disallowedTools, permissionMode) raise a visible warning.
    - Skills : frontmatter reduced to Agent Skills spec fields (name, description, license,
               compatibility, metadata, allowed-tools).
    - Agents and skills: `conventions-<role>` -> `.github/instructions/roles/<role>.md`.
    - Text   : path/term substitution on delimited tokens + platform blocks:
                 <!-- claude-only --> ... <!-- /claude-only -->   removed for Copilot
                 <!-- copilot-only ... -->                        unwrapped for Copilot
                 <!-- copilot-literal ... -->                     unwrapped for Copilot, not substituted
#>

$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# Agent Skills spec fields (agentskills.io) — the only ones kept in Copilot SKILL.md.
$script:SkillSpecKeys = @('name', 'description', 'license', 'compatibility', 'metadata', 'allowed-tools')

# ── Internal helpers ──────────────────────────────────────────────────────────

function Write-File {
    param([string]$Path, [string]$Content)
    [System.IO.File]::WriteAllText($Path, $Content, $script:Utf8NoBom)
}

function Get-Newline {
    param([string]$Content)
    if ($Content -match "`r`n") { return "`r`n" }
    return "`n"
}

function Split-Frontmatter {
    <#
    .SYNOPSIS
        Splits a file into (frontmatter, body).
        Returns @{ Frontmatter = '---\n...\n---'; Body = '\n...' } or $null if no frontmatter.
    #>
    param([string]$Content)
    if ($Content -match '(?s)^(---\r?\n.*?\r?\n---)([\s\S]*)$') {
        return @{ Frontmatter = $Matches[1]; Body = $Matches[2] }
    }
    return $null
}

function Get-FrontmatterEntries {
    <#
    .SYNOPSIS
        Parses top-level YAML keys of a frontmatter block into an ordered dictionary
        key -> raw value text. Indented continuation lines are kept with their key ("`n"-joined).
    #>
    param([Parameter(Mandatory)][string]$Frontmatter)

    $entries = [ordered]@{}
    $lines   = $Frontmatter -split "\r?\n"
    $current = $null
    foreach ($line in $lines[1..($lines.Count - 2)]) {
        if ($line -match '^([A-Za-z][\w-]*):[ \t]?(.*)$') {
            $current = $Matches[1]
            $entries[$current] = $Matches[2]
        } elseif ($null -ne $current) {
            $entries[$current] = $entries[$current] + "`n" + $line
        }
    }
    return $entries
}

function Get-ScalarValue {
    param([string]$Raw)
    if ($null -eq $Raw) { return $null }
    return $Raw.Trim().Trim('"').Trim("'")
}

function Get-FrontmatterList {
    <#
    .SYNOPSIS
        Parses a raw frontmatter list value into a string array. Accepts a block list ("`n  - a`n  - b"),
        an inline list ("[a, b]") or a comma-separated string ("a, b").
    #>
    param([AllowNull()][string]$Raw)

    if ([string]::IsNullOrWhiteSpace($Raw)) { return @() }
    $items = foreach ($line in ($Raw -split "\r?\n")) {
        $text = $line.Trim()
        if ($text -match '^-\s+(.+)$') {
            Get-ScalarValue $Matches[1]
        } elseif ($text) {
            $text.TrimStart('[').TrimEnd(']') -split ',' | ForEach-Object { Get-ScalarValue $_ }
        }
    }
    return @($items | Where-Object { $_ })
}

function ConvertTo-FrontmatterBlock {
    param([Parameter(Mandatory)]$Entries, [Parameter(Mandatory)][string]$Newline)
    $lines = foreach ($key in $Entries.Keys) {
        "${key}: " + ($Entries[$key] -replace "`n", $Newline)
    }
    return '---' + $Newline + ($lines -join $Newline) + $Newline + '---'
}

# ── Text substitution ─────────────────────────────────────────────────────────

function ConvertTo-CopilotText {
    <#
    .SYNOPSIS
        Claude -> Copilot text conversion: platform blocks, then delimited path/file tokens,
        then product names. Model names (Claude Sonnet/Opus/Haiku/Fable) are left untouched.
    #>
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Content)

    # <!-- copilot-literal ... --> : unwrapped for Copilot like copilot-only, but NOT substituted (text that
    # must name Claude as such, e.g. a migration note). Protected by placeholders, restored at the end.
    $literals = New-Object System.Collections.Generic.List[string]
    $Content = [regex]::Replace($Content, '(?s)<!--\s*copilot-literal\s*(.*?)\s*-->', {
        param($m)
        $literals.Add($m.Groups[1].Value)
        return [string][char]0xE000 + ($literals.Count - 1) + [char]0xE001
    })

    # Block form (markers own their lines): drop the lines. Inline form: drop the span only.
    $r = [regex]::Replace($Content, '(?ms)^[ \t]*<!--\s*claude-only\s*-->.*?<!--\s*/claude-only\s*-->[ \t]*\r?\n', '')
    $r = [regex]::Replace($r, '(?s)<!--\s*claude-only\s*-->.*?<!--\s*/claude-only\s*-->', '')
    $r = [regex]::Replace($r, '(?s)<!--\s*copilot-only\s*(.*?)\s*-->', '$1')

    # Longest tokens first: QUICK_START_CLAUDE.md and CLAUDE.template.md both contain "CLAUDE.md".
    $r = $r.Replace('.claude/', '.github/')
    $r = $r.Replace('QUICK_START_CLAUDE', 'QUICK_START_COPILOT')
    $r = $r.Replace('CLAUDE.template.md', 'copilot-instructions.template.md')
    $r = $r.Replace('CLAUDE.md', 'copilot-instructions.md')
    $r = $r.Replace('ARCHITECTURE.template.md', 'ARCHITECTURE.copilot.template.md')

    $r = $r.Replace('Claude Code', 'GitHub Copilot')
    $r = [regex]::Replace($r, '\bClaude\b(?!\s+(Sonnet|Opus|Haiku|Fable)\b)', 'Copilot')
    if ($literals.Count -gt 0) {
        $r = [regex]::Replace($r, '\uE000(\d+)\uE001', { param($m) $literals[[int]$m.Groups[1].Value] })
    }
    return $r
}

function ConvertTo-CopilotToolList {
    <#
    .SYNOPSIS
        Converts a Claude `tools` value ("Read, Grep" or "[Read, Grep]") into a Copilot inline list.
    .DESCRIPTION
        Legacy mode (no -DroppedTools): names missing from -ToolMap are passed through unchanged.
        Strict mode (-DroppedTools given): only names found in -ToolMap are emitted; any other name is
        dropped with a visible warning (never added silently). Names listed in -DroppedTools are
        reported with their documented reason; unknown names are reported as unmapped.
    #>
    param(
        [Parameter(Mandatory)][string]$Raw,
        [hashtable]$ToolMap = @{},
        [hashtable]$DroppedTools,
        [string]$AgentName = ''
    )

    $strict = $PSBoundParameters.ContainsKey('DroppedTools')
    $items  = Get-FrontmatterList $Raw
    $mapped = foreach ($tool in $items) {
        if ($ToolMap.ContainsKey($tool)) {
            $ToolMap[$tool]
        } elseif (-not $strict) {
            $tool
        } elseif ($DroppedTools.ContainsKey($tool)) {
            Write-Warning "Agent '$AgentName': Claude tool '$tool' not projected to Copilot ($($DroppedTools[$tool]))."
        } else {
            Write-Warning "Agent '$AgentName': Claude tool '$tool' has no Copilot mapping (declare it in ToolMap or DroppedTools); not emitted."
        }
    }
    return '[' + (($mapped | Select-Object -Unique) -join ', ') + ']'
}

function Remove-PrechargedWording {
    <#
    .SYNOPSIS
        Copilot CLI loads skills on relevance, not by deterministic preloading: removes the
        "preloaded" wording (Claude `skills:` semantics) from Copilot agent text.
    #>
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Content)

    # Non-ASCII characters are written as \u escapes: the module file has no BOM (Windows PowerShell 5.1 safe).
    $r = [regex]::Replace($Content, '(?i)\(\s*pr\u00e9charg\u00e9(e?s?)\s*\)', '(' + [char]0x00e0 + ' charger)')
    $r = [regex]::Replace($r, '(?i)\bpr\u00e9chargement(s?)\b', 'chargement$1')
    $r = [regex]::Replace($r, '(?i)\bpr\u00e9charg\u00e9(e?s?)\b', 'charg' + [char]0x00e9 + '$1')
    return $r
}

function Get-CodePointLength {
    param([AllowEmptyString()][string]$Text)
    # Surrogate pairs (emoji) count as one character, like a text editor column.
    return ($Text.Length - ([regex]::Matches($Text, '[\uDC00-\uDFFF]')).Count)
}

function Format-QuoteBlock {
    <#
    .SYNOPSIS
        Greedy word wrap of a Markdown quote ("> " prefix) at -Width characters. A French guillemets span
        (« ... ») is never split.
    #>
    param([Parameter(Mandatory)][string]$Text, [int]$Width = 115, [string]$Newline = "`n")

    $lines   = New-Object System.Collections.Generic.List[string]
    $current = '>'
    foreach ($m in [regex]::Matches($Text, '\u00ab[^\u00bb]*\u00bb\S*|\S+')) {
        $token = $m.Value
        if ($current -ne '>' -and ((Get-CodePointLength $current) + 1 + (Get-CodePointLength $token)) -gt $Width) {
            $lines.Add($current)
            $current = '> ' + $token
        } else {
            $current = $current + ' ' + $token
        }
    }
    $lines.Add($current)
    return ($lines -join $Newline)
}

function Get-CopilotAgentSkills {
    <#
    .SYNOPSIS
        Skills projected into the Copilot `skills:` field: Claude `skills:` without `conventions-<role>`
        (rendered as .github/instructions/roles/<role>.template.md, not as skills) and without the
        plugin-qualified duplicates `vzw-agents:<skill>` (Claude plugin only).
    #>
    param([AllowNull()][string]$Raw)
    return @(Get-FrontmatterList $Raw | Where-Object { $_ -notlike 'conventions-*' -and $_ -notlike 'vzw-agents:*' })
}

function New-SkillPreloadNotice {
    <#
    .SYNOPSIS
        Notice placed at the top of a Copilot agent profile: lists the skills preloaded by the Copilot
        `skills:` field, with a fallback, and points to the role conventions (a file, not a skill).
    #>
    param(
        [Parameter(Mandatory)][string[]]$Skills,
        [switch]$WithConventions,
        [string]$Newline = "`n"
    )

    # Non-ASCII characters are built from code points: the module file has no BOM (Windows PowerShell 5.1 safe).
    $e = [char]0x00e9
    $list = ($Skills | ForEach-Object { '`' + $_ + '`' }) -join ', '
    $text = "**Skills pr${e}charg${e}es** (frontmatter ``skills:``) : $list. " +
            "Contenu absent du contexte $([char]0x2192) invoquer la skill de ce nom, sinon lire son ``SKILL.md``."
    if ($WithConventions) {
        $text += " Conventions du r$([char]0x00f4)le (fichier, pas une skill) : voir $([char]0x00ab) " +
                 [char]::ConvertFromUtf32(0x1F4C2) + " Sp${e}cificit${e}s projet $([char]0x00bb)."
    }
    return Format-QuoteBlock -Text $text -Newline $Newline
}

function ConvertTo-CopilotRoleReference {
    <#
    .SYNOPSIS
        Agents and skills: a reference to a `conventions-<role>` skill (Claude) becomes the Copilot role
        conventions file `.github/instructions/roles/<role>.md`, and the agents index link points to
        .github/agents/README.md (.github/README.md is not copied into projects).
    #>
    param([Parameter(Mandatory)][AllowEmptyString()][string]$Content)

    $r = [regex]::Replace($Content, '`conventions-([\w<>-]+)`', '`.github/instructions/roles/$1.md`')
    $r = $r.Replace('[`.github/README.md`](../README.md)', '[`.github/agents/README.md`](README.md)')
    return $r
}

# ── Generators ────────────────────────────────────────────────────────────────

function New-CopilotAgentContent {
    <#
    .SYNOPSIS
        Builds a Copilot *.agent.md from a Claude agent file content.
        Field precedence: per-agent override (mapping) > derived from Claude > omitted.
    #>
    param(
        [Parameter(Mandatory)][string]$SourceContent,
        [Parameter(Mandatory)][hashtable]$Mapping
    )

    $nl    = Get-Newline $SourceContent
    $parts = Split-Frontmatter $SourceContent
    if ($null -eq $parts) { throw 'Agent file has no frontmatter' }

    $src  = Get-FrontmatterEntries $parts.Frontmatter
    $name = Get-ScalarValue $src['name']
    $ov   = @{}
    if ($Mapping.Agents -and $Mapping.Agents.ContainsKey($name)) { $ov = $Mapping.Agents[$name] }
    $modelMap = if ($Mapping.ModelMap) { $Mapping.ModelMap } else { @{} }
    $toolMap  = if ($Mapping.ToolMap)  { $Mapping.ToolMap }  else { @{} }

    $out = [ordered]@{}
    $out['description'] = ConvertTo-CopilotText $src['description']
    $out['name']        = $src['name']

    if ($ov.ContainsKey('model')) {
        $out['model'] = $ov['model']
    } elseif ($src.Contains('model') -and $modelMap.ContainsKey((Get-ScalarValue $src['model']))) {
        $out['model'] = $modelMap[(Get-ScalarValue $src['model'])]
    }

    # Other per-agent Copilot-only fields (e.g. disable-model-invocation), before tools/skills.
    foreach ($key in ($ov.Keys | Sort-Object)) {
        if ($key -notin @('model', 'tools', 'skills')) { $out[$key] = $ov[$key] }
    }

    if ($ov.ContainsKey('tools')) {
        $out['tools'] = $ov['tools']
    } elseif ($src.Contains('tools')) {
        $toolArgs = @{ Raw = $src['tools']; ToolMap = $toolMap; AgentName = $name }
        if ($Mapping.ContainsKey('DroppedTools')) { $toolArgs['DroppedTools'] = $Mapping['DroppedTools'] }
        $out['tools'] = ConvertTo-CopilotToolList @toolArgs
    }

    # Claude `skills:` (preloading) -> Copilot `skills:` (preloads too, does not restrict; CLI 1.0.128).
    $skills = if ($ov.ContainsKey('skills')) { @(Get-FrontmatterList $ov['skills']) } else { @(Get-CopilotAgentSkills $src['skills']) }
    if ($skills.Count -gt 0) { $out['skills'] = '[' + ($skills -join ', ') + ']' }

    # No silent loss: restrictive Claude settings that have no Copilot projection are reported.
    if (-not $out.Contains('tools')) {
        Write-Warning "Agent '$name': no 'tools' in Claude source nor mapping override -> Copilot profile has no 'tools' field (ALL tools available, no least privilege)."
    }
    foreach ($restrictive in @('disallowedTools', 'permissionMode')) {
        if ($src.Contains($restrictive)) {
            Write-Warning "Agent '$name': Claude field '$restrictive' ($(Get-ScalarValue $src[$restrictive])) is not projected to Copilot (restriction lost)."
        }
    }

    # Notice at the top of the profile: preloaded skills + fallback + pointer to the role conventions.
    $body = ConvertTo-CopilotRoleReference (Remove-PrechargedWording (ConvertTo-CopilotText $parts.Body))
    if ($skills.Count -gt 0) {
        $hasConventions = @(Get-FrontmatterList $src['skills'] | Where-Object { $_ -like 'conventions-*' }).Count -gt 0
        $notice = New-SkillPreloadNotice -Skills $skills -WithConventions:$hasConventions -Newline $nl
        $body = $nl + $nl + $notice + $nl + $nl + $body.TrimStart([char[]]@("`r", "`n"))
    }

    return (ConvertTo-FrontmatterBlock -Entries $out -Newline $nl) + $body
}

function New-CopilotSkillContent {
    <#
    .SYNOPSIS
        Builds a Copilot SKILL.md from a Claude SKILL.md: frontmatter reduced to Agent Skills
        spec fields, Claude-only fields (context, agent, disable-model-invocation, ...) dropped.
    #>
    param([Parameter(Mandatory)][string]$SourceContent)

    $nl    = Get-Newline $SourceContent
    $parts = Split-Frontmatter $SourceContent
    if ($null -eq $parts) { return ConvertTo-CopilotText $SourceContent }

    $src = Get-FrontmatterEntries $parts.Frontmatter
    $out = [ordered]@{}
    foreach ($key in $src.Keys) {
        if ($script:SkillSpecKeys -contains $key) { $out[$key] = $src[$key] }
    }
    if ($out.Contains('description')) { $out['description'] = ConvertTo-CopilotText $out['description'] }

    return (ConvertTo-FrontmatterBlock -Entries $out -Newline $nl) + (ConvertTo-CopilotRoleReference (ConvertTo-CopilotText $parts.Body))
}

function New-CopilotInstructionContent {
    <#
    .SYNOPSIS
        Builds a Copilot role conventions template (.github/instructions/roles/<role>.template.md) from a
        Claude conventions skill (conventions-<role>): frontmatter = description only, body substituted.
        No `applyTo` and no *.instructions.md name: the file must not be loaded in every session, only
        read by the agent of that role.
    #>
    param([Parameter(Mandatory)][string]$SourceContent)

    $nl    = Get-Newline $SourceContent
    $parts = Split-Frontmatter $SourceContent
    if ($null -eq $parts) { throw 'Conventions skill has no frontmatter' }

    $src = Get-FrontmatterEntries $parts.Frontmatter
    $out = [ordered]@{}
    $out['description'] = ConvertTo-CopilotText $src['description']

    return (ConvertTo-FrontmatterBlock -Entries $out -Newline $nl) + (ConvertTo-CopilotText $parts.Body)
}

# ── File writers ──────────────────────────────────────────────────────────────

function Write-GeneratedFile {
    <#
    .SYNOPSIS
        Writes generated content to a target file when it differs.
    .OUTPUTS
        'synced' or 'ok'
    #>
    param(
        [Parameter(Mandatory)][string]$TargetFile,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Content,
        [switch]$WhatIf
    )

    $label = $TargetFile
    $isNew = -not (Test-Path $TargetFile)
    if (-not $isNew) {
        $current = [System.IO.File]::ReadAllText($TargetFile, $script:Utf8NoBom)
        if ($current -eq $Content) {
            Write-Host "  [OK]     $label" -ForegroundColor Green
            return 'ok'
        }
    }

    $action = if ($isNew) { 'CREATE' } else { 'SYNC' }
    if ($WhatIf) {
        Write-Host "  [WHATIF] Would $action $label" -ForegroundColor Cyan
    } else {
        $dir = Split-Path $TargetFile -Parent
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        Write-File $TargetFile $Content
        Write-Host "  [$action] $label" -ForegroundColor Cyan
    }
    return 'synced'
}

function Sync-AgentFile {
    param(
        [Parameter(Mandatory)][string]$SourceFile,
        [Parameter(Mandatory)][string]$TargetFile,
        [Parameter(Mandatory)][hashtable]$Mapping,
        [switch]$WhatIf
    )
    $content = New-CopilotAgentContent -SourceContent ([System.IO.File]::ReadAllText($SourceFile, $script:Utf8NoBom)) -Mapping $Mapping
    return Write-GeneratedFile -TargetFile $TargetFile -Content $content -WhatIf:$WhatIf
}

function Sync-SkillFile {
    param(
        [Parameter(Mandatory)][string]$SourceFile,
        [Parameter(Mandatory)][string]$TargetFile,
        [switch]$WhatIf
    )
    $content = New-CopilotSkillContent -SourceContent ([System.IO.File]::ReadAllText($SourceFile, $script:Utf8NoBom))
    return Write-GeneratedFile -TargetFile $TargetFile -Content $content -WhatIf:$WhatIf
}

function Sync-InstructionFile {
    param(
        [Parameter(Mandatory)][string]$SourceFile,
        [Parameter(Mandatory)][string]$TargetFile,
        [switch]$WhatIf
    )
    $content = New-CopilotInstructionContent -SourceContent ([System.IO.File]::ReadAllText($SourceFile, $script:Utf8NoBom))
    return Write-GeneratedFile -TargetFile $TargetFile -Content $content -WhatIf:$WhatIf
}

function Sync-StandaloneFile {
    <#
    .SYNOPSIS
        Full-file sync with text substitution (.md) or raw copy (other extensions).
    .OUTPUTS
        'synced', 'ok', or 'warn'
    #>
    param(
        [Parameter(Mandatory)][string]$SourceFile,
        [Parameter(Mandatory)][string]$TargetFile,
        [switch]$WhatIf
    )
    if (-not (Test-Path $SourceFile)) {
        Write-Host "  [WARN]   Source not found: $SourceFile" -ForegroundColor Yellow
        return 'warn'
    }
    $raw = [System.IO.File]::ReadAllText($SourceFile, $script:Utf8NoBom)
    $content = if ($SourceFile -like '*.md') { ConvertTo-CopilotText $raw } else { $raw }
    return Write-GeneratedFile -TargetFile $TargetFile -Content $content -WhatIf:$WhatIf
}

Export-ModuleMember -Function `
    Split-Frontmatter, Get-FrontmatterEntries, Get-FrontmatterList, Get-ScalarValue, `
    ConvertTo-CopilotText, ConvertTo-CopilotToolList, Remove-PrechargedWording, New-SkillPreloadNotice, `
    Format-QuoteBlock, Get-CopilotAgentSkills, ConvertTo-CopilotRoleReference, `
    New-CopilotAgentContent, New-CopilotSkillContent, New-CopilotInstructionContent, `
    Write-GeneratedFile, Sync-AgentFile, Sync-SkillFile, Sync-InstructionFile, Sync-StandaloneFile
