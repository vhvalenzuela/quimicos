class RSVPSystem {
    constructor() {
        this.guests = [];
        this.confirmations = [];
        this.currentGuest = null;
        this.init();
    }

    init() {
        this.loadData();
        this.bindEvents();
        this.loadDefaultGuests();
    }

    loadData() {
        // Cargar confirmaciones desde localStorage
        const savedConfirmations = localStorage.getItem('rsvp_confirmations');
        if (savedConfirmations) {
            this.confirmations = JSON.parse(savedConfirmations);
        }

        // Cargar invitados desde localStorage
        const savedGuests = localStorage.getItem('rsvp_guests');
        if (savedGuests) {
            this.guests = JSON.parse(savedGuests);
        }
    }

    saveData() {
        localStorage.setItem('rsvp_confirmations', JSON.stringify(this.confirmations));
        localStorage.setItem('rsvp_guests', JSON.stringify(this.guests));
    }

    loadDefaultGuests() {
        if (this.guests.length === 0) {
            // Datos por defecto basados en el CSV
            this.guests = [
                { folio: 'INV001', nombre: 'María García', email: 'maria@email.com', max_acompanantes: 1, token: 'a1b2c3d4e5f6' },
                { folio: 'INV002', nombre: 'Juan Pérez', email: 'juan@email.com', max_acompanantes: 2, token: 'g7h8i9j0k1l2' },
                { folio: 'INV003', nombre: 'Ana López', email: 'ana@email.com', max_acompanantes: 0, token: 'm3n4o5p6q7r8' },
                { folio: 'INV004', nombre: 'Carlos Ruiz', email: 'carlos@email.com', max_acompanantes: 1, token: 's9t0u1v2w3x4' },
                { folio: 'INV005', nombre: 'Laura Martín', email: 'laura@email.com', max_acompanantes: 3, token: 'y5z6a7b8c9d0' },
                { folio: 'INV006', nombre: 'Pedro Sánchez', email: 'pedro@email.com', max_acompanantes: 1, token: 'e1f2g3h4i5j6' },
                { folio: 'INV007', nombre: 'Carmen Díaz', email: 'carmen@email.com', max_acompanantes: 2, token: 'k7l8m9n0o1p2' },
                { folio: 'INV008', nombre: 'Miguel Torres', email: 'miguel@email.com', max_acompanantes: 0, token: 'q3r4s5t6u7v8' },
                { folio: 'INV009', nombre: 'Isabel Moreno', email: 'isabel@email.com', max_acompanantes: 1, token: 'w9x0y1z2a3b4' },
                { folio: 'INV010', nombre: 'Roberto Silva', email: 'roberto@email.com', max_acompanantes: 2, token: 'c5d6e7f8g9h0' }
            ];
            this.saveData();
        }
    }

    bindEvents() {
        // Verificar código de invitación
        document.getElementById('verify-code').addEventListener('click', () => {
            this.verifyInvitationCode();
        });

        // Enter en el input de código
        document.getElementById('invitation-code').addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                this.verifyInvitationCode();
            }
        });

        // Formulario de confirmación
        document.getElementById('rsvp-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.submitRSVP();
        });

        // Radio buttons de asistencia
        document.querySelectorAll('input[name="attendance"]').forEach(radio => {
            radio.addEventListener('change', () => {
                this.toggleCompanionsSection();
            });
        });

        // Selector de acompañantes
        document.getElementById('companions-count').addEventListener('change', () => {
            this.updateCompanionInputs();
        });

        // Botones de navegación
        document.getElementById('back-btn').addEventListener('click', () => {
            this.showScreen('welcome-screen');
        });

        document.getElementById('new-confirmation').addEventListener('click', () => {
            this.resetForm();
            this.showScreen('welcome-screen');
        });

        // Panel de administración
        document.getElementById('admin-toggle').addEventListener('click', () => {
            this.toggleAdminPanel();
        });

        document.getElementById('load-csv').addEventListener('click', () => {
            document.getElementById('csv-file').click();
        });

        document.getElementById('csv-file').addEventListener('change', (e) => {
            this.loadCSVFile(e.target.files[0]);
        });

        document.getElementById('download-confirmations').addEventListener('click', () => {
            this.downloadConfirmations();
        });

        document.getElementById('view-stats').addEventListener('click', () => {
            this.showStats();
        });
    }

    verifyInvitationCode() {
        const code = document.getElementById('invitation-code').value.trim();
        const errorDiv = document.getElementById('error-message');
        
        if (!code) {
            this.showError('Por favor ingresa tu código de invitación.');
            return;
        }

        // Formato esperado: INV001-a1b2c3d4e5f6
        const parts = code.split('-');
        if (parts.length !== 2) {
            this.showError('Formato de código inválido. Debe ser: INV###-############');
            return;
        }

        const [folio, token] = parts;
        const guest = this.guests.find(g => g.folio === folio && g.token === token);

        if (!guest) {
            this.showError('Código de invitación no válido. Verifica que esté correcto.');
            return;
        }

        // Verificar si ya confirmó
        const existingConfirmation = this.confirmations.find(c => c.folio === folio);
        if (existingConfirmation) {
            this.showError(`Ya has confirmado tu asistencia el ${new Date(existingConfirmation.fecha).toLocaleDateString()}.`);
            return;
        }

        this.currentGuest = guest;
        this.setupConfirmationForm();
        this.showScreen('confirmation-screen');
        errorDiv.classList.add('hidden');
    }

    setupConfirmationForm() {
        document.getElementById('guest-name').textContent = this.currentGuest.nombre;
        document.getElementById('max-companions').textContent = this.currentGuest.max_acompanantes;
        
        // Configurar selector de acompañantes
        const companionsSelect = document.getElementById('companions-count');
        companionsSelect.innerHTML = '<option value="0">Solo yo</option>';
        
        for (let i = 1; i <= this.currentGuest.max_acompanantes; i++) {
            const option = document.createElement('option');
            option.value = i;
            option.textContent = i === 1 ? '1 acompañante' : `${i} acompañantes`;
            companionsSelect.appendChild(option);
        }

        // Ocultar sección de acompañantes si no puede traer ninguno
        if (this.currentGuest.max_acompanantes === 0) {
            document.getElementById('companions-section').style.display = 'none';
        } else {
            document.getElementById('companions-section').style.display = 'block';
        }
    }

    toggleCompanionsSection() {
        const attendance = document.querySelector('input[name="attendance"]:checked').value;
        const companionsSection = document.getElementById('companions-section');
        
        if (attendance === 'yes' && this.currentGuest.max_acompanantes > 0) {
            companionsSection.classList.remove('hidden');
            companionsSection.classList.add('slide-up');
        } else {
            companionsSection.classList.add('hidden');
        }
    }

    updateCompanionInputs() {
        const count = parseInt(document.getElementById('companions-count').value);
        const container = document.getElementById('companions-names');
        
        container.innerHTML = '';
        
        for (let i = 1; i <= count; i++) {
            const div = document.createElement('div');
            div.className = 'companion-input';
            div.innerHTML = `
                <label for="companion-${i}">Nombre del acompañante ${i}:</label>
                <input type="text" id="companion-${i}" name="companion-${i}" 
                       placeholder="Nombre completo" required>
            `;
            container.appendChild(div);
        }
    }

    submitRSVP() {
        const formData = new FormData(document.getElementById('rsvp-form'));
        const attendance = formData.get('attendance');
        
        if (!attendance) {
            this.showError('Por favor selecciona si asistirás o no.');
            return;
        }

        const companionsCount = parseInt(document.getElementById('companions-count').value) || 0;
        const companions = [];
        
        // Recopilar nombres de acompañantes si asiste
        if (attendance === 'yes' && companionsCount > 0) {
            for (let i = 1; i <= companionsCount; i++) {
                const companionName = document.getElementById(`companion-${i}`).value.trim();
                if (!companionName) {
                    this.showError(`Por favor ingresa el nombre del acompañante ${i}.`);
                    return;
                }
                companions.push(companionName);
            }
        }

        const confirmation = {
            folio: this.currentGuest.folio,
            nombre: this.currentGuest.nombre,
            email: this.currentGuest.email,
            asistencia: attendance,
            acompanantes: companions,
            restricciones_alimentarias: document.getElementById('dietary-restrictions').value.trim(),
            comentarios: document.getElementById('additional-comments').value.trim(),
            fecha: new Date().toISOString(),
            timestamp: Date.now()
        };

        this.confirmations.push(confirmation);
        this.saveData();
        
        this.showSuccessScreen(confirmation);
    }

    showSuccessScreen(confirmation) {
        const attendanceText = confirmation.asistencia === 'yes' ? 
            `¡Excelente! Hemos confirmado tu asistencia${confirmation.acompanantes.length > 0 ? ` junto con ${confirmation.acompanantes.length} acompañante(s)` : ''}.` :
            'Hemos registrado que no podrás asistir. ¡Esperamos verte en una próxima ocasión!';
        
        document.getElementById('success-message').innerHTML = `
            <p>${attendanceText}</p>
            ${confirmation.acompanantes.length > 0 ? 
                `<p><strong>Acompañantes:</strong> ${confirmation.acompanantes.join(', ')}</p>` : ''}
        `;
        
        document.getElementById('confirmation-folio').textContent = confirmation.folio;
        document.getElementById('confirmation-date').textContent = 
            new Date(confirmation.fecha).toLocaleString();
        
        this.showScreen('success-screen');
    }

    showScreen(screenId) {
        document.querySelectorAll('.screen').forEach(screen => {
            screen.classList.remove('active');
        });
        document.getElementById(screenId).classList.add('active');
    }

    showError(message) {
        const errorDiv = document.getElementById('error-message');
        errorDiv.textContent = message;
        errorDiv.classList.remove('hidden');
        errorDiv.classList.add('fade-in');
    }

    resetForm() {
        document.getElementById('invitation-code').value = '';
        document.getElementById('rsvp-form').reset();
        document.getElementById('companions-names').innerHTML = '';
        document.getElementById('companions-section').classList.add('hidden');
        document.getElementById('error-message').classList.add('hidden');
        this.currentGuest = null;
    }

    toggleAdminPanel() {
        const adminSection = document.getElementById('admin-section');
        adminSection.classList.toggle('hidden');
    }

    loadCSVFile(file) {
        if (!file) return;
        
        const reader = new FileReader();
        reader.onload = (e) => {
            try {
                const csv = e.target.result;
                const lines = csv.split('\n');
                const headers = lines[0].split(',');
                
                const newGuests = [];
                for (let i = 1; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (!line) continue;
                    
                    const values = line.split(',');
                    const guest = {};
                    headers.forEach((header, index) => {
                        guest[header.trim()] = values[index]?.trim() || '';
                    });
                    
                    if (guest.folio && guest.token) {
                        guest.max_acompanantes = parseInt(guest.max_acompanantes) || 0;
                        newGuests.push(guest);
                    }
                }
                
                this.guests = newGuests;
                this.saveData();
                alert(`Se cargaron ${newGuests.length} invitados correctamente.`);
            } catch (error) {
                alert('Error al cargar el archivo CSV. Verifica el formato.');
            }
        };
        reader.readAsText(file);
    }

    downloadConfirmations() {
        if (this.confirmations.length === 0) {
            alert('No hay confirmaciones para descargar.');
            return;
        }

        const headers = ['Folio', 'Nombre', 'Email', 'Asistencia', 'Acompañantes', 'Restricciones', 'Comentarios', 'Fecha'];
        const csvContent = [
            headers.join(','),
            ...this.confirmations.map(c => [
                c.folio,
                `"${c.nombre}"`,
                c.email,
                c.asistencia === 'yes' ? 'Sí' : 'No',
                `"${c.acompanantes.join('; ')}"`,
                `"${c.restricciones_alimentarias}"`,
                `"${c.comentarios}"`,
                new Date(c.fecha).toLocaleString()
            ].join(','))
        ].join('\n');

        const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement('a');
        link.href = URL.createObjectURL(blob);
        link.download = `confirmaciones_${new Date().toISOString().split('T')[0]}.csv`;
        link.click();
    }

    showStats() {
        const total = this.guests.length;
        const confirmed = this.confirmations.length;
        const attending = this.confirmations.filter(c => c.asistencia === 'yes').length;
        const notAttending = this.confirmations.filter(c => c.asistencia === 'no').length;
        const totalCompanions = this.confirmations.reduce((sum, c) => sum + c.acompanantes.length, 0);
        const pending = total - confirmed;

        const statsHtml = `
            <h4>📊 Estadísticas del Evento</h4>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-top: 1rem;">
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--primary-color); font-weight: bold;">${total}</div>
                    <div>Total Invitados</div>
                </div>
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--success-color); font-weight: bold;">${attending}</div>
                    <div>Confirman Asistencia</div>
                </div>
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--error-color); font-weight: bold;">${notAttending}</div>
                    <div>No Asisten</div>
                </div>
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--warning-color); font-weight: bold;">${pending}</div>
                    <div>Pendientes</div>
                </div>
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--secondary-color); font-weight: bold;">${totalCompanions}</div>
                    <div>Total Acompañantes</div>
                </div>
                <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                    <div style="font-size: 2rem; color: var(--primary-color); font-weight: bold;">${attending + totalCompanions}</div>
                    <div>Total Asistentes</div>
                </div>
            </div>
        `;

        const statsDisplay = document.getElementById('stats-display');
        statsDisplay.innerHTML = statsHtml;
        statsDisplay.classList.remove('hidden');
    }
}

// Inicializar el sistema cuando se carga la página
document.addEventListener('DOMContentLoaded', () => {
    new RSVPSystem();
});
