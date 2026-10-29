Set objShell = CreateObject("Wscript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Get the exact folder where this VBScript is located
strPath = objFSO.GetParentFolderName(WScript.ScriptFullName)

' Set the working directory to that folder
objShell.CurrentDirectory = strPath

' Run inventory_server.exe (or server.exe fallback) silently (0) from that exact folder
If objFSO.FileExists(strPath & "\inventory_server.exe") Then
    objShell.Run chr(34) & strPath & "\inventory_server.exe" & chr(34), 0, False
Else
    objShell.Run chr(34) & strPath & "\server.exe" & chr(34), 0, False
End If

Set objShell = Nothing
Set objFSO = Nothing
