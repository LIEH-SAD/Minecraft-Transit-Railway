# RCON client used for the in-world nonOpaque/translucent block verification.
#
# Sends a single command to a Minecraft server started by `gradlew -p gradle262 runServer`
# (gradle262/run/server.properties has enable-rcon=true, rcon.port=25575, rcon.password=mtrtest).
#
# Usage:
#   powershell -File gradle262\tools\send-rcon.ps1 -Command "list"
param(
	[string]$Command = "list",
	[string]$Server = "127.0.0.1",
	[int]$Port = 25575,
	[string]$Password = "mtrtest"
)

$ErrorActionPreference = "Stop"
$client = New-Object System.Net.Sockets.TcpClient
$client.Connect($Server, $Port)
$stream = $client.GetStream()

function Send-Packet([int]$id, [int]$type, [string]$body) {
	$bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($body)
	$length = $bodyBytes.Length + 10
	$buffer = New-Object System.IO.MemoryStream
	$writer = New-Object System.IO.BinaryWriter($buffer)
	$writer.Write([int]$length)
	$writer.Write([int]$id)
	$writer.Write([int]$type)
	$writer.Write($bodyBytes)
	$writer.Write([byte]0)
	$writer.Write([byte]0)
	$writer.Flush()
	$bytes = $buffer.ToArray()
	$stream.Write($bytes, 0, $bytes.Length)
	$writer.Close()
}

function Read-Packet {
	$lengthBytes = New-Object byte[] 4
	$read = 0
	while ($read -lt 4) { $read += $stream.Read($lengthBytes, $read, 4 - $read) }
	$length = [System.BitConverter]::ToInt32($lengthBytes, 0)
	$payload = New-Object byte[] $length
	$read = 0
	while ($read -lt $length) { $read += $stream.Read($payload, $read, $length - $read) }
	$id = [System.BitConverter]::ToInt32($payload, 0)
	$type = [System.BitConverter]::ToInt32($payload, 4)
	if ($length -gt 10) {
		$body = [System.Text.Encoding]::UTF8.GetString($payload, 8, $length - 10)
	} else {
		$body = ""
	}
	return [pscustomobject]@{ Id = $id; Type = $type; Body = $body }
}

Send-Packet 1 3 $Password
$auth = Read-Packet
if ($auth.Id -eq -1) {
	throw "RCON authentication failed"
}

Send-Packet 2 2 $Command
$response = Read-Packet
Write-Output $response.Body

$stream.Close()
$client.Close()
