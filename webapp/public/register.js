// ===================================================
// REGISTER.JS — Registro Premium de Usuarios
// ===================================================
const API_URL = 'http://localhost:8000/api/public';

document.addEventListener('DOMContentLoaded', async () => {
    await loadPlans();
    initInteractions();
    initForm();
});

async function loadPlans() {
    const grid = document.getElementById('plans-grid');
    try {
        const res = await fetch(`${API_URL}/planes`);
        const data = await res.json();
        
        if (data.status === 'success') {
            grid.innerHTML = '';
            data.data.forEach((plan, index) => {
                const card = document.createElement('div');
                
                // Clases especiales para diseño premium
                let extraClass = '';
                if (plan.NOMBRE.toUpperCase().includes('ESTÁNDAR')) extraClass = 'recommended';
                if (plan.NOMBRE.toUpperCase().includes('PREMIUM')) extraClass = 'vip';

                card.className = `plan-card ${extraClass}`;
                card.dataset.id = plan.ID_PLAN;
                
                card.innerHTML = `
                    <div class="plan-badge">${plan.NOMBRE}</div>
                    <div class="plan-price-large">$${plan.PRECIO_MENSUAL.toLocaleString()} <span style="font-size: 1rem; color: #888;">/mes</span></div>
                    <ul class="plan-features">
                        <li><strong>${plan.NUM_PANTALLAS}</strong> Pantallas simultáneas</li>
                        <li>Calidad <strong>${plan.CALIDAD_VIDEO}</strong></li>
                        <li>Hasta <strong>${plan.MAX_PERFILES}</strong> perfiles</li>
                    </ul>
                `;
                card.onclick = () => selectPlan(card, plan.ID_PLAN);
                grid.appendChild(card);
            });
            // Seleccionar el recomendado por defecto si existe, sino el 2do
            const recommended = grid.querySelector('.recommended') || grid.children[1] || grid.firstChild;
            if (recommended) recommended.click();
        }
    } catch (err) {
        grid.innerHTML = '<p class="error">Error al cargar los planes.</p>';
    }
}

function selectPlan(card, id) {
    document.querySelectorAll('.plan-card').forEach(c => c.classList.remove('selected'));
    card.classList.add('selected');
    document.getElementById('selected-plan-id').value = id;
    
    // Activar paso 2 en el stepper visual como feedback
    document.getElementById('step-2').classList.add('active');
}

function initInteractions() {
    // Detectar interacción con pagos para activar paso 3
    document.querySelectorAll('input[name="metodo"]').forEach(input => {
        input.addEventListener('change', () => {
            document.getElementById('step-3').classList.add('active');
        });
    });
}

function initForm() {
    const form = document.getElementById('form-register-public');
    const btn = document.getElementById('btn-submit-register');
    const alertBox = document.getElementById('alert-register');

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        
        btn.disabled = true;
        btn.textContent = 'Creando tu cuenta premium...';
        alertBox.className = 'alert hidden';

        const payload = {
            nombre: document.getElementById('reg-nombre').value,
            email: document.getElementById('reg-email').value,
            telefono: document.getElementById('reg-tel').value,
            id_plan: parseInt(document.getElementById('selected-plan-id').value),
            fecha_nac: document.getElementById('reg-fecha').value,
            ciudad: document.getElementById('reg-ciudad').value,
            metodo_pago: document.querySelector('input[name="metodo"]:checked').value,
            password: document.getElementById('reg-pass').value,
            id_referidor: document.getElementById('reg-referedor').value ? parseInt(document.getElementById('reg-referedor').value) : null
        };

        try {
            const res = await fetch(`${API_URL}/registro`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(payload)
            });
            const data = await res.json();

            if (data.status === 'success') {
                alertBox.textContent = '¡Bienvenido a QuindioFlix! Tu cuenta ha sido creada con éxito.';
                alertBox.className = 'alert alert-success';
                setTimeout(() => {
                    window.location.href = 'signin.html';
                }, 3000);
            } else {
                alertBox.textContent = data.mensaje || 'Hubo un inconveniente al procesar tu registro.';
                alertBox.className = 'alert alert-error';
                btn.disabled = false;
                btn.textContent = 'Comenzar ahora';
            }
        } catch (err) {
            alertBox.textContent = 'No logramos conectar con el servidor central.';
            alertBox.className = 'alert alert-error';
            btn.disabled = false;
            btn.textContent = 'Comenzar ahora';
        }
    });
}
