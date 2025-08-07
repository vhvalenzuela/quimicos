<%@ Language="VBScript" %>
<%
Response.ContentType = "text/html; charset=utf-8"
Response.CodePage = 65001

' Función para generar folio único
Function GenerarFolio()
    Dim contador, folio
    contador = ObtenerContador()
    folio = "INV" & Right("000" & contador, 3)
    GenerarFolio = folio
End Function

' Función para generar token simple
Function GenerarToken()
    Dim chars, token, i
    chars = "abcdefghijklmnopqrstuvwxyz0123456789"
    token = ""
    Randomize
    For i = 1 To 12
        token = token & Mid(chars, Int(Rnd() * Len(chars)) + 1, 1)
    Next
    GenerarToken = token
End Function

' Función para obtener y actualizar contador
Function ObtenerContador()
    Dim fso, archivo, contador
    Set fso = CreateObject("Scripting.FileSystemObject")
    
    If fso.FileExists(Server.MapPath("contador.txt")) Then
        Set archivo = fso.OpenTextFile(Server.MapPath("contador.txt"), 1)
        contador = CInt(archivo.ReadLine())
        archivo.Close
    Else
        contador = 0
    End If
    
    contador = contador + 1
    
    Set archivo = fso.CreateTextFile(Server.MapPath("contador.txt"), True)
    archivo.WriteLine(contador)
    archivo.Close
    
    ObtenerContador = contador
End Function

' Función para cargar invitados
Function CargarInvitados()
    Dim fso, archivo, linea, invitados, campos
    Set fso = CreateObject("Scripting.FileSystemObject")
    invitados = ""
    
    If fso.FileExists(Server.MapPath("invitados.txt")) Then
        Set archivo = fso.OpenTextFile(Server.MapPath("invitados.txt"), 1)
        Do While Not archivo.AtEndOfStream
            linea = archivo.ReadLine()
            If Len(linea) > 0 And Left(linea, 1) <> "#" Then
                invitados = invitados & linea & "|"
            End If
        Loop
        archivo.Close
    End If
    
    CargarInvitados = invitados
End Function

' Función para verificar código
Function VerificarCodigo(codigo)
    Dim invitados, arrInvitados, i, campos, folio, token
    invitados = CargarInvitados()
    
    If InStr(codigo, "-") > 0 Then
        folio = Split(codigo, "-")(0)
        token = Split(codigo, "-")(1)
        
        arrInvitados = Split(invitados, "|")
        For i = 0 To UBound(arrInvitados) - 1
            campos = Split(arrInvitados(i), ",")
            If UBound(campos) >= 4 Then
                If campos(0) = folio And campos(4) = token Then
                    VerificarCodigo = arrInvitados(i)
                    Exit Function
                End If
            End If
        Next
    End If
    
    VerificarCodigo = ""
End Function

' Función para guardar confirmación
Function GuardarConfirmacion(datos)
    Dim fso, archivo, fecha
    Set fso = CreateObject("Scripting.FileSystemObject")
    fecha = Now()
    
    Set archivo = fso.OpenTextFile(Server.MapPath("confirmaciones.txt"), 8, True)
    archivo.WriteLine(datos & "," & fecha)
    archivo.Close
    
    GuardarConfirmacion = True
End Function

' Procesar formulario si se envió
Dim accion, resultado, mensaje
accion = Request.Form("accion")

If accion = "verificar" Then
    Dim codigo, datosInvitado
    codigo = Request.Form("codigo")
    datosInvitado = VerificarCodigo(codigo)
    
    If datosInvitado <> "" Then
        Session("invitado_actual") = datosInvitado
        Response.Redirect("confirmacion.asp")
    Else
        mensaje = "Código de invitación no válido"
    End If
ElseIf accion = "generar_invitados" Then
    ' Generar archivo de invitados de ejemplo
    Dim fso, archivo, i, folio, token
    Set fso = CreateObject("Scripting.FileSystemObject")
    Set archivo = fso.CreateTextFile(Server.MapPath("invitados.txt"), True)
    
    archivo.WriteLine("# Archivo de invitados - Formato: folio,nombre,email,max_acompanantes,token")
    
    Dim nombres(9), emails(9), maxAcomp(9)
    nombres(0) = "María García": emails(0) = "maria@email.com": maxAcomp(0) = 1
    nombres(1) = "Juan Pérez": emails(1) = "juan@email.com": maxAcomp(1) = 2
    nombres(2) = "Ana López": emails(2) = "ana@email.com": maxAcomp(2) = 0
    nombres(3) = "Carlos Ruiz": emails(3) = "carlos@email.com": maxAcomp(3) = 1
    nombres(4) = "Laura Martín": emails(4) = "laura@email.com": maxAcomp(4) = 3
    nombres(5) = "Pedro Sánchez": emails(5) = "pedro@email.com": maxAcomp(5) = 1
    nombres(6) = "Carmen Díaz": emails(6) = "carmen@email.com": maxAcomp(6) = 2
    nombres(7) = "Miguel Torres": emails(7) = "miguel@email.com": maxAcomp(7) = 0
    nombres(8) = "Isabel Moreno": emails(8) = "isabel@email.com": maxAcomp(8) = 1
    nombres(9) = "Roberto Silva": emails(9) = "roberto@email.com": maxAcomp(9) = 2
    
    For i = 0 To 9
        folio = GenerarFolio()
        token = GenerarToken()
        archivo.WriteLine(folio & "," & nombres(i) & "," & emails(i) & "," & maxAcomp(i) & "," & token)
    Next
    
    archivo.Close
    mensaje = "Archivo de invitados generado correctamente con 10 invitados de ejemplo"
End If
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sistema de Confirmación de Asistencia</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>🎉 Confirmación de Asistencia</h1>
            <p>Por favor confirma tu asistencia a nuestro evento especial</p>
        </header>

        <main class="main">
            <div class="welcome-card">
                <h2>¡Bienvenido!</h2>
                <p>Para confirmar tu asistencia, necesitamos tu código de invitación único.</p>
                
                <form method="post" action="default.asp">
                    <input type="hidden" name="accion" value="verificar">
                    <div class="input-group">
                        <label for="codigo">Código de Invitación:</label>
                        <input type="text" id="codigo" name="codigo" placeholder="Ej: INV001-a1b2c3d4e5f6" required>
                        <button type="submit" class="btn btn-primary">Verificar Código</button>
                    </div>
                </form>

                <% If mensaje <> "" Then %>
                <div class="<%= IIf(InStr(mensaje, "correctamente") > 0, "success-message", "error-message") %>">
                    <%= mensaje %>
                </div>
                <% End If %>

                <div class="help-section">
                    <details>
                        <summary>¿Dónde encuentro mi código?</summary>
                        <p>Tu código de invitación fue enviado por email o mensaje. Tiene el formato: <strong>INV###-############</strong></p>
                    </details>
                </div>
            </div>

            <!-- Panel de administración -->
            <div class="admin-panel">
                <button id="admin-toggle" class="btn btn-secondary" onclick="toggleAdmin()">Panel Admin</button>
                <div id="admin-section" class="admin-section hidden">
                    <h3>Panel de Administración</h3>
                    <div class="admin-actions">
                        <form method="post" action="default.asp" style="display: inline;">
                            <input type="hidden" name="accion" value="generar_invitados">
                            <button type="submit" class="btn btn-outline">Generar Invitados de Ejemplo</button>
                        </form>
                        <a href="admin.asp" class="btn btn-outline">Ver Confirmaciones</a>
                        <a href="generador.asp" class="btn btn-outline">Generador de Invitados</a>
                    </div>
                </div>
            </div>
        </main>

        <footer class="footer">
            <p>Sistema de Confirmación de Asistencia v2.0 - ASP</p>
        </footer>
    </div>

    <script>
        function toggleAdmin() {
            const adminSection = document.getElementById('admin-section');
            adminSection.classList.toggle('hidden');
        }
    </script>
</body>
</html>
