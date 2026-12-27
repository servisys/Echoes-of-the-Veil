; The installer for Windows, built by scripts/apps.sh. For the current user
; only: no administrator is asked for. Characters stay in %APPDATA%.
Unicode true
!include MUI2.nsh
!define NAME "Echoes of the Veil"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\EchoesOfTheVeil"
Name "${NAME}"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\${NAME}"
InstallDirRegKey HKCU "${KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NAME}"
VIAddVersionKey "FileDescription" "Installazione di ${NAME}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" ""
!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\Echoes.exe"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Italian"

; An open game keeps its files: ask to close it before replacing them.
!macro CLOSED
    IfFileExists "$INSTDIR\Echoes.exe" 0 +7
    ClearErrors
    FileOpen $0 "$INSTDIR\Echoes.exe" a
    IfErrors 0 +3
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "${NAME} è aperto. Chiudilo e riprova." /SD IDCANCEL IDRETRY -3
    Abort
    FileClose $0
!macroend

Section
    !insertmacro CLOSED
    SetOutPath "$INSTDIR"
    File "${SOURCE}\*.*"
    WriteUninstaller "$INSTDIR\Disinstalla.exe"
    CreateShortcut "$SMPROGRAMS\${NAME}.lnk" "$INSTDIR\Echoes.exe"
    CreateShortcut "$DESKTOP\${NAME}.lnk" "$INSTDIR\Echoes.exe"
    WriteRegStr HKCU "${KEY}" "DisplayName" "${NAME}"
    WriteRegStr HKCU "${KEY}" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\Echoes.exe"
    WriteRegStr HKCU "${KEY}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Disinstalla.exe"'
    WriteRegDWORD HKCU "${KEY}" "NoModify" 1
    WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
SectionEnd

Section Uninstall
    !insertmacro CLOSED
    ; Only what was installed: the folder may have been chosen among other things.
    Delete "$INSTDIR\Echoes.exe"
    Delete "$INSTDIR\Echoes.pck"
    Delete "$INSTDIR\Godot-LICENSE.txt"
    Delete "$INSTDIR\Godot-COPYRIGHT.txt"
    Delete "$INSTDIR\Disinstalla.exe"
    RMDir "$INSTDIR"
    Delete "$SMPROGRAMS\${NAME}.lnk"
    Delete "$DESKTOP\${NAME}.lnk"
    DeleteRegKey HKCU "${KEY}"
SectionEnd
