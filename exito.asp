<%@ Language="VBScript" %>
<%
Response.ContentType = "text/html; charset=utf-8"
Response.CodePage = 65001

If Session("confirmacion_exitosa") <> "true" Then
    Response.Redirect("default.asp")
End If

Dim campos, folio, nombre, asistencia
campos = Split(Session("datos_confirmacion"), ",")
folio = campos(0)
nombre = campos(1)
asistencia = campos(3)

' Limpiar sesión
Session("invitado_actual") = ""
Session("confirmacion_exitosa") = ""
Session("datos_confirmacion") = ""
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Confirmación Exitosa</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>🎉 ¡Confirmación Exitosa!</h1>
        </header>

        <main class="main">
            <div class="success-card">
                <div class="success-icon">🎉</div>
                <h2>¡Gracias, <%= nombre %>!</h2>
                
                <div class="success-message">
                    <% If asistencia = "si" Then %>
                        <p>¡Excelente! Hemos confirmado tu asistencia al evento.</p>
                        <p>Te esperamos con mucha emoción.</p>
                    <% Else %>
                        <p>Hemos registrado que no podrás asistir.</p>
                        <p>¡Esperamos verte en una próxima ocasión!</p>
                    <% End If %>
                </div>
                
                <div class="success-details">
                    <p><strong>Folio:</strong> <%= folio %></p>
                    <p><strong>Fecha de confirmación:</strong> <%= Now() %></p>
                </div>
                
                <a href="default.asp" class="btn btn-primary">Nueva Confirmación</a>
            </div>
        </main>
    </div>
</body>
</html>
