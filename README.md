# Sistema de Confirmación de Asistencia

## 📋 Descripción
Sistema completo para manejar confirmaciones de asistencia a eventos, con códigos únicos de seguridad y gestión de acompañantes.

## 🚀 Características
- ✅ Códigos únicos de invitación (folio + token)
- 👥 Gestión de acompañantes por invitado
- 📱 Diseño completamente responsivo
- 💾 Persistencia con localStorage
- 📊 Panel de administración con estadísticas
- 📄 Exportación de confirmaciones a CSV
- 🔒 Validaciones de seguridad

## 📁 Estructura de Archivos
\`\`\`
/
├── index.html          # Página principal
├── styles.css          # Estilos CSS
├── script.js           # Lógica JavaScript
├── invitados.csv       # Archivo de ejemplo con invitados
└── README.md           # Este archivo
\`\`\`

## 🔧 Configuración

### 1. Archivo de Invitados (CSV)
Crea un archivo `invitados.csv` con la siguiente estructura:

\`\`\`csv
folio,nombre,email,max_acompanantes,token
INV001,María García,maria@email.com,1,a1b2c3d4e5f6
INV002,Juan Pérez,juan@email.com,2,g7h8i9j0k1l2
\`\`\`

**Campos obligatorios:**
- `folio`: Código único del invitado (ej: INV001)
- `nombre`: Nombre completo del invitado
- `email`: Email del invitado
- `max_acompanantes`: Número máximo de acompañantes (0-5)
- `token`: Token de seguridad único (12 caracteres alfanuméricos)

### 2. Generación de Tokens
Para generar tokens seguros, puedes usar:
\`\`\`javascript
function generateToken() {
    return Math.random().toString(36).substring(2, 14);
}
\`\`\`

### 3. Códigos de Invitación
El formato del código es: `FOLIO-TOKEN`
Ejemplo: `INV001-a1b2c3d4e5f6`

## 📖 Instrucciones de Uso

### Para Invitados:
1. Ingresa tu código de invitación único
2. Confirma si asistirás o no
3. Si asistes, indica el número de acompañantes
4. Completa información adicional (opcional)
5. Envía la confirmación

### Para Administradores:
1. Haz clic en "Panel Admin"
2. Carga el archivo CSV con invitados
3. Ve estadísticas en tiempo real
4. Descarga confirmaciones en CSV

## 💾 Almacenamiento
- **localStorage**: Guarda invitados y confirmaciones
- **Exportación**: Descarga confirmaciones como archivo CSV
- **Persistencia**: Los datos se mantienen entre sesiones

## 🔒 Seguridad
- Códigos únicos por invitado
- Validación de tokens
- Prevención de confirmaciones duplicadas
- Sanitización de inputs

## 📱 Compatibilidad
- ✅ Chrome, Firefox, Safari, Edge
- ✅ Dispositivos móviles y tablets
- ✅ Funciona sin conexión a internet

## 🎨 Personalización
Puedes personalizar:
- Colores en `:root` del CSS
- Textos e instrucciones
- Campos adicionales del formulario
- Validaciones específicas

## 🚀 Despliegue
1. Sube todos los archivos a tu hosting
2. Carga el archivo CSV con tus invitados
3. Comparte los códigos únicos con tus invitados
4. ¡Listo para recibir confirmaciones!

## 📊 Estadísticas Incluidas
- Total de invitados
- Confirmaciones recibidas
- Asistentes confirmados
- No asistentes
- Total de acompañantes
- Invitaciones pendientes

## 🆘 Soporte
Si tienes problemas:
1. Verifica que el código tenga el formato correcto
2. Asegúrate de que el CSV esté bien formateado
3. Revisa la consola del navegador para errores
4. Los datos se guardan automáticamente en localStorage
