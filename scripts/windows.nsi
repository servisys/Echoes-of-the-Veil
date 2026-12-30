; The installer for Windows, built by scripts/apps.sh. For the current user
; only: no administrator is asked for. Characters stay in %APPDATA%.
Unicode true
!include MUI2.nsh
!include FileFunc.nsh
!include LogicLib.nsh
!define NAME "Echoes of the Veil"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\EchoesOfTheVeil"
Name "${NAME}"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\${NAME}"
InstallDirRegKey HKCU "${KEY}" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}"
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

; With /S /RENEW the game itself asks for its update (renew.gd): wait up to a
; minute until it is closed, then open it again.
Var RENEW
Function .onInit
    StrCpy $RENEW 0
    ${GetParameters} $1
    ClearErrors
    ${GetOptions} $1 "/RENEW" $2
    IfErrors +2 0
    StrCpy $RENEW 1
FunctionEnd

Section
    ${If} $RENEW == 1
        StrCpy $1 0
        ${While} $1 < 120
            ${IfNot} ${FileExists} "$INSTDIR\Echoes.exe"
                ${Break}
            ${EndIf}
            ClearErrors
            FileOpen $0 "$INSTDIR\Echoes.exe" a
            ${IfNot} ${Errors}
                FileClose $0
                ${Break}
            ${EndIf}
            Sleep 500
            IntOp $1 $1 + 1
        ${EndWhile}
    ${EndIf}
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
    ${If} $RENEW == 1
        Exec '"$INSTDIR\Echoes.exe"'
    ${EndIf}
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
