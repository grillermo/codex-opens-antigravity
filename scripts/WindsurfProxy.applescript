on open location theURL
	do shell script "/bin/bash " & quoted form of (POSIX path of (path to home folder) & "bin/ag-windsurf-proxy.sh") & " " & quoted form of theURL
end open location
