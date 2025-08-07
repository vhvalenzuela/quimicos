<%@ Language="VBScript" %>
<%
Response.ContentType = "text/html; charset=utf-8"
Response.CodePage = 65001

' Verificar que hay un invitado en sesión
If Session("invitado_actual") = "" Then
    Response.Redirect("default.asp")
End If

Dim campos, folio, nombre, email, maxAcomp, token
campos = Split(Session("invitado_actual"), ",")
folio = campos(0)
nombre = campos(1)
email = campos(2)
maxAcomp = CInt(campos(3))
token = campos(4)

' Procesar confirmación
Dim mensaje
If Request.Form("accion") = "confirmar" Then
    Dim asistencia, acompanantes, restricciones, comentarios, datosConfirmacion
    asistencia = Request.Form("asistencia")
    acompanantes = Request.Form("acompanantes")
    restricciones = Request.Form("restricciones")
    comentarios = Request.Form("comentarios")
    
    ' Construir datos de confirmación
    datosConfirmacion = folio & "," & nombre & "," & email & "," & asistencia & "," & acompanantes & "," & restricciones & "," & comentarios
    
    If GuardarConfirmacion(datosConfirmacion) Then
        Session("confirmacion_exitosa") = "true"
        Session("datos_confirmacion") = datosConfirmacion
        Response.Redirect("exito.asp")
    Else
        mensaje = "Error al guardar la confirmación"
    End If
End If

' Función para guardar confirmación (repetida aquí para acceso)
Function GuardarConfirmacion(datos)
    Dim fso, archivo, fecha
    Set fso = CreateObject("Scripting.FileSystemObject")
    fecha = Now()
    
    Set archivo = fso.OpenTextFile(Server.MapPath("confirmaciones.txt"), 8, True)
    archivo.WriteLine(datos & "," & fecha)
    archivo.Close
    
    GuardarConfirmacion = True
End Function
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Confirmación de Asistencia</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>🎉 Confirmación de Asistencia</h1>
        </header>

        <main class="main">
            <div class="confirmation-card">
                <div class="guest-info">
                    <h2>Hola, <%= nombre %>! 👋</h2>
                    <p>Nos alegra saber de ti. Por favor confirma tu asistencia:</p>
                    <p><strong>Folio:</strong> <%= folio %></p>
                </div>

                <form method="post" action="confirmacion.asp" class="rsvp-form">
                    <input type="hidden" name="accion" value="confirmar">
                    
                    <div class="attendance-section">
                        <h3>¿Confirmas tu asistencia?</h3>
                        <div class="radio-group">
                            <label class="radio-option">
                                <input type="radio" name="asistencia" value="si" required onchange="toggleCompanions()">
                                <span class="radio-custom"></span>
                                <span class="radio-label">✅ Sí, asistiré</span>
                            </label>
                            <label class="radio-option">
                                <input type="radio" name="asistencia" value="no" required onchange="toggleCompanions()">
                                <span class="radio-custom"></span>
                                <span class="radio-label">❌ No podré asistir</span>
                            </label>
                        </div>
                    </div>

                    <% If maxAcomp > 0 Then %>
                    <div id="companions-section" class="companions-section hidden">
                        <h3>Acompañantes</h3>
                        <p>Puedes traer hasta <%= maxAcomp %> acompañante(s):</p>
                        
                        <div class="input-group">
                            <label for="acompanantes">Nombres de acompañantes (separados por comas):</label>
                            <textarea id="acompanantes" name="acompanantes" placeholder="Ej: Juan Pérez, María López" rows="3"></textarea>
                            <small>Máximo <%= maxAcomp %> acompañante(s). Deja vacío si vienes solo.</small>
                        </div>
                    </div>
                    <% End If %>

                    <div class="dietary-section">
                        <h3>Restricciones Alimentarias</h3>
                        <textarea name="restricciones" placeholder="¿Tienes alguna restricción alimentaria o alergia que debamos conocer? (Opcional)" rows="3"></textarea>
                    </div>

                    <div class="comments-section">
                        <h3>Comentarios Adicionales</h3>
                        <textarea name="comentarios" placeholder="¿Algo más que quieras compartir con nosotros? (Opcional)" rows="3"></textarea>
                    </div>

                    <% If mensaje <> "" Then %>
                    <div class="error-message">
                        <%= mensaje %>
                    </div>
                    <% End If %>

                    <div class="form-actions">
                        <a href="default.asp" class="btn btn-secondary">← Volver</a>
                        <button type="submit" class="btn btn-primary">Confirmar Asistencia</button>
                    </div>
                </form>
            </div>
        </main>
    </div>

    <script>
        function toggleCompanions() {
            const asistencia = document.querySelector('input[name="asistencia"]:checked');
            const companionsSection = document.getElementById('companions-section');
            
            if (asistencia && asistencia.value === 'si' && companionsSection) {
                companionsSection.classList.remove('hidden');
            } else if (companionsSection) {
                companionsSection.classList.add('hidden');
            }
        }
    </script>
</body>
</html>
