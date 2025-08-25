; VARIABLES GLOBALES
global tipoact, email, tipoevento

; INGRESAR ICONO AL SISTEMA
I_Icon = % A_ScriptDir . "\images\icono.ico"
IfExist, %I_Icon%
    Menu, Tray, Icon, %I_Icon%

;Menu, Tray, NoStandard ;USAR ESTE SCRIPT PARA ELIMINAR LAS FUNCIONES

; ============================CREACION DEL GUI=============================
Gui, 1:+ToolWindow -Caption +E0x8000000
Gui, 1:Color, 6633cc ;

; Agrega botones con imágenes
Gui, 1:Font, s10, Verdana
Gui, 1:Add, Picture, x10 y0 w70 h40, % A_ScriptDir . "\images\titulo.png"
Gui, 1:Add, Picture, x10 y40 w70 h70 gregbloqueo, % A_ScriptDir . "\images\bloqueo.png"
Gui, 1:Add, Picture, x10 y110 w70 h70 gConfirmarCerrarSesion, % A_ScriptDir . "\images\cerrar.png"
Gui, 1:Add, Picture, x10 y180 w70 h70 gConfirmarReinicio, % A_ScriptDir . "\images\btnreiniciar.png"
Gui, 1:Add, Picture, x10 y250 w70 h70 gConfirmarApagar, % A_ScriptDir . "\images\btnapagar.png"
Gui, 1:Add, Text, x15 y330 w70 h30 vHoraLabel cWhite, H

; Muestra la GUI y la alinea a la derecha y centrada verticalmente
Gui, 1:Show, , Control de Apagado

WinGetPos, , , Ancho, Alto, Control de Apagado ; Obtiene el tamaño de la ventana

ScreenWidth := A_ScreenWidth ; Ancho de la pantalla
ScreenHeight := A_ScreenHeight ; Alto de la pantalla
NewX := ScreenWidth - Ancho + 5 ; Posición X (10 píxeles desde el borde derecho)
NewY := (ScreenHeight - Alto) / 2 ; Posición Y (centrada verticalmente)

; Mueve la ventana a la nueva posición
Gui, 1:Show, x%NewX% y%NewY%, GoXpert

tipoact := "Inicio"
tipoevento := "Inicio"
email := obtenernombreasist()
SetTimer, MostrarHora, 1000 ; 1000 milisegundos = 1 segundo
iniciodeactividad()
return
; =================================================================================

; ==============VERIFICA INTERNET ANTES DE (APAGAR EL SISTEMA)=====================
Shutdown(){
    if verificainternet() = 1
    {
        tipoact := "Apagar"
        enviarjson()
        Loop, 5
        {
            Sleep, 1000
            ToolTip, % "El Sistema se Apagara en " (5 - A_Index) " segundos."
        }

        Shutdown, 1 ; Apaga el sistema

    }
    else
    {
        MsgBox, No hay internet
    }
    return
}
; =================================================================================

; ==============VERIFICA INTERNET ANTES DE (INICIO DE ACTIVIDAD)=====================
iniciodeactividad(){
    Gui, 2:+ToolWindow -Caption +E0x8000000 +AlwaysOnTop
    Gui, 2:Color, 6633cc ;

    ; Agrega botones con imágenes
    Gui, 2:Font, s10, Verdana
    Gui, 2:Add, Picture, x10 y10 w800 h402, % A_ScriptDir . "\images\cuadro11.png"

    Gui, 2:Add, Picture, x90 y303 w149 h83 gregentrada, % A_ScriptDir . "\images\entrada.png"
    Gui, 2:Add, Picture, x260 y303 w155 h83 gregalmuerzo, % A_ScriptDir . "\images\almuerzo.png"
    Gui, 2:Add, Picture, x425 y303 w154 h83 gregbreak, % A_ScriptDir . "\images\break.png"
    Gui, 2:Add, Picture, x587 y303 w158 h83 gregotro, % A_ScriptDir . "\images\otro.png"
    Gui, 2:Show, , Control de Horas
}

sininternet(){
    Gui, 2:+ToolWindow -Caption +E0x8000000 +AlwaysOnTop
    Gui, 2:Color, 6633cc ;

    ; Agrega botones con imágenes
    Gui, 2:Font, s10, Verdana
    Gui, 2:Add, Picture, x10 y10 w800 h402, % A_ScriptDir . "\images\sininternet.png"

    Gui, 2:Add, Picture, x616 y291 w161 h107 gvolvermenu, % A_ScriptDir . "\images\aceptar2.png"

    Gui, 2:Show, , Control de Horas
}
; =================================================================================

volviste(){
    Gui, 2:+ToolWindow -Caption +E0x8000000 +AlwaysOnTop
    Gui, 2:Color, 6633cc ;

    ; Agrega botones con imágenes
    Gui, 2:Font, s10, Verdana
    Gui, 2:Add, Picture, x10 y10 w800 h402, % A_ScriptDir . "\images\cuadro3.png"
    Gui, 2:Add, Picture, x448 y258 w148 h82 gaceptarregreso, % A_ScriptDir . "\images\aceptar3.png"

    Gui, 2:Show, , Control de Horas
}

aceptarregreso(){
    if (verificainternet() = 1) {

        if(tipoact = "Almuerzo"){
            tipoact := "Regreso Almuerzo"
            enviarjson()
        }
        if(tipoact = "Break"){
            tipoact := "Regreso Break"
            enviarjson()
        }
        if(tipoact = "Otro"){
            tipoact := "Regreso Otro"
            enviarjson()
        }
        if(tipoact = "Entrada"){
            tipoact := "Regreso Entrada"
            enviarjson()
        }
        if(tipoact = "Bloquear"){
            tipoact := "Regreso Otro"
            enviarjson()
        }
        Gui, 2:Destroy
    } else {
        Gui, 2:Destroy
        sininternet()
    }
}

regentrada() {
    if (verificainternet() = 1) {
        tipoact := "Entrada"
        enviarjson()
        if(tipoevento = "Bloquear"){
            bloquearpantalla()
            Gui, 2:Destroy
            volviste()
        }else{
            Gui, 2:Destroy
        }
    } else {
        Gui, 2:Destroy
        sininternet()
    }
}

volvermenu(){
    Gui, 2:Destroy
    if(tipoevento = "Volver"){
        volviste()
    }
    else{
        iniciodeactividad()
    }

}

regbloqueo() {
    tipoevento := "Bloquear"
    iniciodeactividad()
}

regalmuerzo() {
    if (verificainternet() = 1) {
        tipoact := "Almuerzo"
        enviarjson()
        if(tipoevento = "Bloquear"){
            bloquearpantalla()
            tipoevento := "Volver"
            Gui, 2:Destroy
            volviste()
        }else{
            Gui, 2:Destroy

        }
    } else {
        Gui, 2:Destroy
        sininternet()
    }
}

regbreak() {
    if (verificainternet() = 1) {
        tipoact := "Break"
        enviarjson()
        if(tipoevento = "Bloquear"){
            bloquearpantalla()
            tipoevento := "Volver"
            Gui, 2:Destroy
            volviste()
        }else{
            Gui, 2:Destroy
        }
    } else {
        Gui, 2:Destroy
        sininternet()
    }
}

regotro() {
    if (verificainternet() = 1) {
        tipoact := "Otro"
        enviarjson()

        if(tipoevento = "Bloquear"){
            bloquearpantalla()
            tipoevento := "Volver"
            Gui, 2:Destroy
            volviste()
        }else{
            Gui, 2:Destroy
        }
    } else {
        Gui, 2:Destroy
        sininternet()
    }
}

; =======================FUNCION DE (REINICIAR EL SISTEMA)=========================
Restart(){
    tipoact := "Reinicio"

    Loop, 5
    {
        Sleep, 1000
        ToolTip, % "El Sistema se Reiniciara en " (5 - A_Index) " segundos."
    }
    Shutdown, 2

    return
}

cerrarsesion(){
    tipoact := "Cerrar Sesion"
    tipoevento := "Volver"
    Run, shutdown /l

    return

}

; =================================================================================

; =========================FUNCION DE BLOQUEAR PANTALLA============================
bloquearpantalla() {
    Send, #d
    DllCall("LockWorkStation") ; Bloquea la estación de trabajo
    ConfirmarAlmuerzo()
}

; =========================FUNCION DE BLOQUEAR PANTALLA============================
ConfirmarAlmuerzo() {

}

; =========================FUNCION DE CONFIRMAR REINICIO===========================
ConfirmarReinicio() {
    MsgBox, 4, Confirmación, ¿Estás seguro de que deseas Reiniciar la PC?
    IfMsgBox, No
        Return ; Si el usuario selecciona "No", se detiene la función
    tipoact := "Reiniciar"
    if (verificainternet() = 1) {
        enviarjson()
        Restart() ; Llama a la función bloquearpantalla
    } else {
        MsgBox, Conéctate a Internet para poder Reiniciar la PC
    }
}
; =================================================================================

; =========================FUNCION DE CONFIRMAR CIERRE===========================
ConfirmarCerrarSesion() {
    MsgBox, 4, Confirmación, ¿Estás seguro de que deseas Cerrar la Sesión?
    IfMsgBox, No
        Return ; Si el usuario selecciona "No", se detiene la función
    tipoact := "Cerrar Sesion"
    if (verificainternet() = 1) {
        enviarjson()
        cerrarsesion() ; Llama a la función bloquearpantalla
    } else {
        MsgBox, Conéctate a Internet para poder cerrar la sesión
    }
}
; =================================================================================

; =========================FUNCION DE CONFIRMAR APAGADO===========================
ConfirmarApagar() {
    MsgBox, 4, Confirmación, ¿Estás seguro de que deseas Apagar la PC?
    IfMsgBox, No
        Return ; Si el usuario selecciona "No", se detiene la función
    tipoact := "Apagar"
    if (verificainternet() = 1) {

        Shutdown() ; Llama a la función bloquearpantalla
    } else {
        MsgBox, Conéctate a Internet para poder Apagar la PC
    }
}
; =================================================================================

; =========================FUNCION DE VERIFICAR INTERNET===========================
verificainternet(){
    url := "www.google.com"
    RunWait, ping.exe %url% -n 1,, Hide UseErrorlevel
    If Errorlevel
        return 0
    Else
        return 1
}
; =================================================================================

; =======================FUNCION DE (REGISTRAR ALMUERZO)===========================

regninguna(){
    if(verificainternet() = 1){
        tipoact := "Desbloqueo"
        enviarjson()

        Gui, 2:Destroy

    }else{
        MsgBox, +AlwaysOnTop, Conexión a Internet, Conéctate a Internet para Registrar su Actividad
    }
}

; =========================        FUNCION DE EXIT     ============================
Exit:
; Cerrar el script
ExitApp
return
; =================================================================================

; ========================= OBTENER CORREO DEL USUARIO ============================
obtenernombreasist(){
    filePath := % A_ScriptDir . "\images\archivo.txt"
    FileRead, fileContent, %filePath%
    return %fileContent%
}
; =================================================================================

; creararchivo(){
;     filePath := "C:\WILLIAMGODOY.txt" ; Cambia esta ruta según sea necesario
;     contenido := "Este es el contenido del archivo de texto."
;     FileAppend, %contenido%`n, %filePath%
;     MsgBox, El archivo ha sido creado y el contenido ha sido escrito.
; }

; ============================    ENVIAR JSON API      ============================
enviarjson(){
    url := "https://goactivity.goxpert.net/pruebajson"

    jsonData := "{""tipogoxpert"": """ tipoact """, ""email"": """ email """}"
    jsonData := StrReplace(jsonData, """", "\""")
    curlCommand := "curl -X POST " . url . " -H ""Content-Type: application/json"" -d """ . jsonData . """"

    ; Ejecuta el comando curl
    Run, %comspec% /c %curlCommand%, , Hide, OutputVar
}
; =================================================================================

; =================    DETECTA CUANDO BLOQUEAN CON ATAJOS      ===================
~LWin & l::
    if (verificainternet() = 1){
        Send, #d
        tipoact := "Bloquear"

        enviarjson()
        tipoevento := "Volver"

        volviste()

    }else{
        Send, #d
        tipoact := "Bloquear"

        enviarjson()
        tipoevento := "Volver"

        volviste()

    }
return

f9::
    ListOpenWindows2()
return

VerVentanas(){
    ; Inicializa una variable para almacenar los nombres de las ventanas
    ventanasNombres := ""

    ; Obtiene una lista de todas las ventanas abiertas
    WinGet, listaVentanas, List

    ; Itera a través de la lista de ventanas
    Loop, % listaVentanas
    {
        ; Obtiene el estado de la ventana actual (minimizada o no)
        WinGet, estado, MinMax, % "ahk_id " listaVentanas%A_Index%

        ; Solo procesa ventanas que están visibles (estado = 0)
        if (estado = 0)
        {
            ; Obtiene el título de la ventana actual
            WinGetTitle, tituloVentana, % "ahk_id " listaVentanas%A_Index%

            ; Agrega el título a la variable de nombres de ventanas
            ventanasNombres .= tituloVentana . "`n" ; Agrega un salto de línea
        }
    }

    ; Muestra los nombres de las ventanas visibles en un cuadro de mensaje
    if (ventanasNombres = "")
    {
        MsgBox, No hay ventanas visibles en el escritorio.
    }
    else
    {
        MsgBox, Las ventanas visibles son:`n%ventanasNombres%
    }
    return
}

ListOpenWindows() {
    WinGet, id, List  ; Obtiene una lista de todas las ventanas abiertas
    windowList := ""   ; Inicializa una variable para almacenar los títulos de las ventanas

    ; Recorre la lista de ventanas
    Loop, %id% {
        this_id := id%A_Index%
        WinGetTitle, title, ahk_id %this_id%  ; Obtiene el título de la ventana
        if (title != "")  ; Solo agrega títulos no vacíos
            windowList .= title . "`n"  ; Agrega el título a la lista
    }

    ; Muestra los títulos de las ventanas en un cuadro de mensaje
    MsgBox, % "Ventanas abiertas:`n" windowList
}

ListOpenWindows2() {
    WinGet, id, List  ; Obtiene una lista de todas las ventanas abiertas
    windowList := ""   ; Inicializa una variable para almacenar los títulos y nombres de procesos

    ; Recorre la lista de ventanas
    Loop, %id% {
        this_id := id%A_Index%
        WinGetTitle, title, ahk_id %this_id%  ; Obtiene el título de la ventana
        WinGet, processName, ProcessName, ahk_id %this_id%  ; Obtiene el nombre del proceso

        if (title != "")  ; Solo agrega títulos no vacíos
            MsgBox, %title%
        windowList .= title . " (" . processName . ")" . "`n"  ; Agrega el título y el nombre del proceso a la lista
    }

    ; Muestra los títulos de las ventanas y sus nombres de proceso en un cuadro de mensaje
    MsgBox, % "Ventanas abiertas:`n" windowList
}

; Función que se ejecuta cada segundo
MostrarHora:
    ; Obtiene la hora actual
    FormatTime, horaActual,, HH:mm:ss ; Formato de 24 horas
    ; Muestra la hora en un cuadro de mensaje

    GuiControl, , HoraLabel, %horaActual%
return

;=================================================

; Mantiene la GUI abierta
GuiClose:
ExitApp