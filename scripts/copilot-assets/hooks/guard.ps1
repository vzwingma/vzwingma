# Garde-fou preToolUse (Windows) : refuse les commandes shell destructives listées dans guard-patterns.txt.
# Reçoit l'événement JSON sur stdin ; répond {"permissionDecision": "deny"|"ask", ...} ou rien (appel autorisé).
$ErrorActionPreference = 'Stop'
try {
    $raw = [Console]::In.ReadToEnd()
    $command = $raw
    try {
        $toolArgs = ($raw | ConvertFrom-Json).toolArgs
        if ($toolArgs -is [string]) { $toolArgs = $toolArgs | ConvertFrom-Json }
        if ($toolArgs.command) { $command = [string]$toolArgs.command }
    } catch { } # payload illisible : analyse du texte brut
    $command = $command -replace '[\r\n\t]', ' ' # une seule ligne : un DELETE … suivi de WHERE à la ligne n'est pas refusé

    foreach ($line in Get-Content -LiteralPath (Join-Path $PSScriptRoot 'guard-patterns.txt') -Encoding UTF8) {
        $pattern = $line.Trim()
        if (-not $pattern -or $pattern.StartsWith('#')) { continue }
        if ([regex]::IsMatch($command, $pattern, 'IgnoreCase')) {
            @{
                permissionDecision       = 'deny'
                permissionDecisionReason = "Commande destructive refusee par le garde-fou (.github/hooks/guard-patterns.txt, motif : $pattern). Regle absolue : le developpeur l'execute lui-meme si elle est voulue."
            } | ConvertTo-Json -Compress
            break
        }
    }
} catch {
    # Garde-fou en erreur : demander confirmation plutôt que bloquer ou laisser passer en silence.
    @{
        permissionDecision       = 'ask'
        permissionDecisionReason = "Garde-fou indisponible ($($_.Exception.Message)) : confirmer la commande."
    } | ConvertTo-Json -Compress
}
exit 0
