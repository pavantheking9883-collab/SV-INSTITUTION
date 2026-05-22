$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8080/")
$listener.Start()
Write-Host "Listening on http://localhost:8080/"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        try {
            $urlPath = $request.Url.LocalPath
            if ($urlPath -eq "/") {
                $urlPath = "/index.html"
            }
            
            $relativePath = $urlPath.TrimStart('/')
            $relativePath = [uri]::UnescapeDataString($relativePath)
            
            $filePath = Join-Path $PWD $relativePath
            
            if (Test-Path $filePath -PathType Leaf) {
                $fileInfo = New-Object System.IO.FileInfo($filePath)
                
                $ext = $fileInfo.Extension.ToLower()
                switch ($ext) {
                    ".html" { $response.ContentType = "text/html" }
                    ".css"  { $response.ContentType = "text/css" }
                    ".js"   { $response.ContentType = "application/javascript" }
                    ".pdf"  { $response.ContentType = "application/pdf" }
                    ".png"  { $response.ContentType = "image/png" }
                    ".jpg"  { $response.ContentType = "image/jpeg" }
                    ".svg"  { $response.ContentType = "image/svg+xml" }
                    default { $response.ContentType = "application/octet-stream" }
                }
                
                $response.ContentLength64 = $fileInfo.Length
                $response.AddHeader("Access-Control-Allow-Origin", "*")
                $response.AddHeader("Accept-Ranges", "none")
                
                if ($request.HttpMethod -ne "HEAD") {
                    $content = [System.IO.File]::ReadAllBytes($filePath)
                    $response.OutputStream.Write($content, 0, $content.Length)
                }
            } else {
                $response.StatusCode = 404
            }
        } catch {
            Write-Host "Error serving request: $_"
        } finally {
            $response.Close()
        }
    }
} finally {
    $listener.Stop()
}
