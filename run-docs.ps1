# GitHub CLI in Action - Local Server

Write-Host "========================================"
Write-Host "  GitHub CLI in Action - Local Server"
Write-Host "========================================"
Write-Host ""
Write-Host "Starting local documentation server..."
Write-Host ""
Write-Host "Open http://localhost:3000 in your browser"
Write-Host "Press Ctrl+C to stop the server"
Write-Host ""

# Try Python first
if (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Using Python HTTP server..."
    python -m http.server 3000
}
# Try npx/docsify-cli
elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "Using docsify-cli..."
    npx docsify-cli serve . --port 3000
}
else {
    Write-Host "Error: Neither Python nor npx found." -ForegroundColor Red
    Write-Host "Please install Python or Node.js to run the local server."
    Write-Host ""
    Write-Host "Alternative: Open index.html directly in your browser."
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}
