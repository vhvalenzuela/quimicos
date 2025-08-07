<%@ Language="VBScript" %>
<%
Response.ContentType = "text/html; charset=utf-8"
Response.CodePage = 65001

' Funciones para generar folios y tokens
Function GenerarFolio()
    Dim contador, folio
    contador = ObtenerContador()
    folio = "INV" & Right("000" & contador, 3)
    GenerarFolio = folio
End Function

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

' Procesar formulario
Dim mensaje, codigoGenerado
If Request.Form("accion") = "generar" Then
    Dim nombre, email, maxAcomp, folio, token, fso, archivo
    nombre = Request.Form("nombre")
    email = Request.Form("email")
    maxAcomp = Request.Form("max_acompanantes")
    
    If nombre <> "" And email <> "" Then
        folio = GenerarFolio()
        token = GenerarToken()
        codigoGenerado = folio & "-" & token
        
        ' Guardar en archivo de invitados
        Set fso = CreateObject("Scripting.FileSystemObject")
        Set archivo = fso.OpenTextFile(Server.MapPath("invitados.txt"), 8, True)
        archivo.WriteLine(folio & "," & nombre & "," & email & "," & maxAcomp & "," & token)
        archivo.Close
        
        mensaje = "Invitado generado correctamente"
    Else
        mensaje = "Por favor completa todos los campos obligatorios"
    End If
End If
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Generador de Invitados</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>👥 Generador de Invitados</h1>
            <p>Crea códigos únicos para nuevos invitados</p>
        </header>

        <main class="main">
            <div class="welcome-card">
                <h2>Agregar Nuevo Invitado</h2>
                
                <form method="post" action="generador.asp">
                    <input type="hidden" name="accion" value="generar">
                    
                    <div class="input-group">
                        <label for="nombre">Nombre Completo *:</label>
                        <input type="text" id="nombre" name="nombre" required>
                    </div>
                    
                    <div class="input-group">
                        <label for="email">Email *:</label>
                        <input type="email" id="email" name="email" required>
                    </div>
                    
                    <div class="input-group">
                        <label for="max_acompanantes">Máximo de Acompañantes:</label>
                        <select id="max_acompanantes" name="max_acompanantes">
                            <option value="0">Sin acompañantes</option>
                            <option value="1" selected>1 acompañante</option>
                            <option value="2">2 acompañantes</option>
                            <option value="3">3 acompañantes</option>
                            <option value="4">4 acompañantes</option>
                            <option value="5">5 acompañantes</option>
                        </select>
                    </div>
                    
                    <button type="submit" class="btn btn-primary">Generar Invitado</button>
                </form>

                <% If mensaje <> "" Then %>
                <div class="<%= IIf(InStr(mensaje, "correctamente") > 0, "success-message", "error-message") %>">
                    <%= mensaje %>
                    <% If codigoGenerado <> "" Then %>
                    <div style="margin-top: 1rem; padding: 1rem; background: #f0f9ff; border-radius: 8px;">
                        <strong>Código generado:</strong><br>
                        <code style="font-size: 1.2rem; color: #1e40af;"><%= codigoGenerado %></code>
                        <br><small>Comparte este código con el invitado</small>
                    </div>
                    <% End If %>
                </div>
                <% End If %>

                <div class="admin-actions" style="margin-top: 2rem;">
                    <a href="default.asp" class="btn btn-secondary">← Volver al Inicio</a>
                    <a href="admin.asp" class="btn btn-outline">Ver Confirmaciones</a>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
