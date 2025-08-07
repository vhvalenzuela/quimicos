<%@ Language="VBScript" %>
<%
Response.ContentType = "text/html; charset=utf-8"
Response.CodePage = 65001

' Función para cargar confirmaciones
Function CargarConfirmaciones()
    Dim fso, archivo, confirmaciones, linea
    Set fso = CreateObject("Scripting.FileSystemObject")
    confirmaciones = ""
    
    If fso.FileExists(Server.MapPath("confirmaciones.txt")) Then
        Set archivo = fso.OpenTextFile(Server.MapPath("confirmaciones.txt"), 1)
        Do While Not archivo.AtEndOfStream
            linea = archivo.ReadLine()
            If Len(linea) > 0 Then
                confirmaciones = confirmaciones & linea & "|"
            End If
        Loop
        archivo.Close
    End If
    
    CargarConfirmaciones = confirmaciones
End Function

' Función para contar invitados
Function ContarInvitados()
    Dim fso, archivo, contador
    Set fso = CreateObject("Scripting.FileSystemObject")
    contador = 0
    
    If fso.FileExists(Server.MapPath("invitados.txt")) Then
        Set archivo = fso.OpenTextFile(Server.MapPath("invitados.txt"), 1)
        Do While Not archivo.AtEndOfStream
            If Left(archivo.ReadLine(), 1) <> "#" Then
                contador = contador + 1
            End If
        Loop
        archivo.Close
    End If
    
    ContarInvitados = contador
End Function

Dim confirmaciones, arrConfirmaciones, totalInvitados, totalConfirmaciones, asistentes, noAsistentes
confirmaciones = CargarConfirmaciones()
totalInvitados = ContarInvitados()
asistentes = 0
noAsistentes = 0

If confirmaciones <> "" Then
    arrConfirmaciones = Split(confirmaciones, "|")
    totalConfirmaciones = UBound(arrConfirmaciones)
    
    Dim i, campos
    For i = 0 To UBound(arrConfirmaciones) - 1
        campos = Split(arrConfirmaciones(i), ",")
        If UBound(campos) >= 3 Then
            If campos(3) = "si" Then
                asistentes = asistentes + 1
            Else
                noAsistentes = noAsistentes + 1
            End If
        End If
    Next
Else
    totalConfirmaciones = 0
    arrConfirmaciones = Array()
End If
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel de Administración</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <div class="container">
        <header class="header">
            <h1>📊 Panel de Administración</h1>
            <p>Gestión de confirmaciones y estadísticas</p>
        </header>

        <main class="main">
            <!-- Estadísticas -->
            <div class="welcome-card">
                <h2>📈 Estadísticas del Evento</h2>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-top: 1rem;">
                    <div style="background: #f0f9ff; padding: 1rem; border-radius: 8px; text-align: center;">
                        <div style="font-size: 2rem; color: #1e40af; font-weight: bold;"><%= totalInvitados %></div>
                        <div>Total Invitados</div>
                    </div>
                    <div style="background: #f0fdf4; padding: 1rem; border-radius: 8px; text-align: center;">
                        <div style="font-size: 2rem; color: #16a34a; font-weight: bold;"><%= asistentes %></div>
                        <div>Confirman Asistencia</div>
                    </div>
                    <div style="background: #fef2f2; padding: 1rem; border-radius: 8px; text-align: center;">
                        <div style="font-size: 2rem; color: #dc2626; font-weight: bold;"><%= noAsistentes %></div>
                        <div>No Asisten</div>
                    </div>
                    <div style="background: #fffbeb; padding: 1rem; border-radius: 8px; text-align: center;">
                        <div style="font-size: 2rem; color: #d97706; font-weight: bold;"><%= totalInvitados - totalConfirmaciones %></div>
                        <div>Pendientes</div>
                    </div>
                </div>
            </div>

            <!-- Lista de confirmaciones -->
            <div class="welcome-card">
                <h2>📋 Confirmaciones Recibidas</h2>
                
                <% If totalConfirmaciones > 0 Then %>
                <div style="overflow-x: auto;">
                    <table style="width: 100%; border-collapse: collapse; margin-top: 1rem;">
                        <thead>
                            <tr style="background: #f8fafc;">
                                <th style="padding: 0.75rem; text-align: left; border-bottom: 2px solid #e2e8f0;">Folio</th>
                                <th style="padding: 0.75rem; text-align: left; border-bottom: 2px solid #e2e8f0;">Nombre</th>
                                <th style="padding: 0.75rem; text-align: left; border-bottom: 2px solid #e2e8f0;">Asistencia</th>
                                <th style="padding: 0.75rem; text-align: left; border-bottom: 2px solid #e2e8f0;">Acompañantes</th>
                                <th style="padding: 0.75rem; text-align: left; border-bottom: 2px solid #e2e8f0;">Fecha</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            For i = 0 To UBound(arrConfirmaciones) - 1
                                If Len(arrConfirmaciones(i)) > 0 Then
                                    campos = Split(arrConfirmaciones(i), ",")
                                    If UBound(campos) >= 7 Then
                            %>
                            <tr style="border-bottom: 1px solid #e2e8f0;">
                                <td style="padding: 0.75rem;"><%= campos(0) %></td>
                                <td style="padding: 0.75rem;"><%= campos(1) %></td>
                                <td style="padding: 0.75rem;">
                                    <span style="padding: 0.25rem 0.5rem; border-radius: 4px; font-size: 0.875rem; 
                                          background: <%= IIf(campos(3) = "si", "#dcfce7; color: #166534", "#fee2e2; color: #991b1b") %>;">
                                        <%= IIf(campos(3) = "si", "✅ Asiste", "❌ No asiste") %>
                                    </span>
                                </td>
                                <td style="padding: 0.75rem;"><%= IIf(campos(4) <> "", campos(4), "Ninguno") %></td>
                                <td style="padding: 0.75rem; font-size: 0.875rem;"><%= campos(7) %></td>
                            </tr>
                            <% 
                                    End If
                                End If
                            Next 
                            %>
                        </tbody>
                    </table>
                </div>
                <% Else %>
                <p style="text-align: center; color: #64748b; margin: 2rem 0;">No hay confirmaciones registradas aún.</p>
                <% End If %>
            </div>

            <div class="admin-actions">
                <a href="default.asp" class="btn btn-secondary">← Volver al Inicio</a>
                <a href="generador.asp" class="btn btn-outline">Generar Invitados</a>
                <a href="descargar.asp" class="btn btn-primary">📥 Descargar CSV</a>
            </div>
        </main>
    </div>
</body>
</html>
