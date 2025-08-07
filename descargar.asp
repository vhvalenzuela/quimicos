<%@ Language="VBScript" %>
<%
Response.ContentType = "text/csv; charset=utf-8"
Response.AddHeader "Content-Disposition", "attachment; filename=confirmaciones_" & Replace(Date(), "/", "-") & ".csv"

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

' Generar CSV
Response.Write("Folio,Nombre,Email,Asistencia,Acompañantes,Restricciones,Comentarios,Fecha" & vbCrLf)

Dim confirmaciones, arrConfirmaciones, i, campos
confirmaciones = CargarConfirmaciones()

If confirmaciones <> "" Then
    arrConfirmaciones = Split(confirmaciones, "|")
    
    For i = 0 To UBound(arrConfirmaciones) - 1
        If Len(arrConfirmaciones(i)) > 0 Then
            campos = Split(arrConfirmaciones(i), ",")
            If UBound(campos) >= 7 Then
                Response.Write("""" & campos(0) & """,")  ' Folio
                Response.Write("""" & campos(1) & """,")  ' Nombre
                Response.Write("""" & campos(2) & """,")  ' Email
                Response.Write("""" & IIf(campos(3) = "si", "Sí", "No") & """,")  ' Asistencia
                Response.Write("""" & campos(4) & """,")  ' Acompañantes
                Response.Write("""" & campos(5) & """,")  ' Restricciones
                Response.Write("""" & campos(6) & """,")  ' Comentarios
                Response.Write("""" & campos(7) & """")   ' Fecha
                Response.Write(vbCrLf)
            End If
        End If
    Next
End If
%>
