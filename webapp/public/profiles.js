// ===================================================
// PROFILES.JS — Selección de Perfil
// ===================================================
const API_URL = 'http://localhost:8000/api';
const token = localStorage.getItem('qflix_token');

if (!token) {
    window.location.href = 'signin.html';
}

const rol = localStorage.getItem('qflix_rol') || '';
const isAdmin = ['ROL_ADMIN', 'ROL_ANALISTA', 'ROL_SOPORTE'].includes(rol);

// Si es admin y ya está aquí, mejor mandarlo de una vez al dashboard
if (isAdmin) {
    window.location.href = 'index.html';
}

function authHeaders() {
    return { 'Authorization': `Bearer ${token}` };
}

document.addEventListener('DOMContentLoaded', async () => {
    const grid = document.getElementById('profiles-grid');
    const modal = document.getElementById('modal-perfil');
    const btnShowModal = document.getElementById('btn-show-add-modal');
    const btnCloseModal = document.getElementById('btn-close-modal');
    const formCrear = document.getElementById('form-crear-perfil');
    const perfAlert = document.getElementById('perf-alert');

    // Cargar perfiles iniciales
    loadProfiles();

    // Eventos Modal
    if (btnShowModal) btnShowModal.onclick = () => modal.classList.remove('hidden');
    if (btnCloseModal) btnCloseModal.onclick = () => modal.classList.add('hidden');
    
    // Al hacer click fuera del modal
    window.onclick = (e) => { if (e.target == modal) modal.classList.add('hidden'); }

    if (formCrear) {
        formCrear.onsubmit = async (e) => {
            e.preventDefault();
            const nombre = document.getElementById('perf-nombre').value;
            const tipo = document.getElementById('perf-tipo').value;
            const btnSave = document.getElementById('btn-save-perfil');

            btnSave.disabled = true;
            btnSave.textContent = 'Creando Perfil...';
            perfAlert.className = 'alert hidden';

            try {
                const res = await fetch(`${API_URL}/perfiles/crear`, {
                    method: 'POST',
                    headers: { ...authHeaders(), 'Content-Type': 'application/json' },
                    body: JSON.stringify({ nombre, tipo, avatar: `avatar${Math.floor(Math.random()*5)+1}.png` })
                });

                const data = await res.json();
                if (data.status === 'success') {
                    perfAlert.textContent = data.mensaje;
                    perfAlert.className = 'alert alert-success';
                    setTimeout(() => {
                        modal.classList.add('hidden');
                        formCrear.reset();
                        loadProfiles();
                    }, 1500);
                } else {
                    perfAlert.textContent = data.mensaje;
                    perfAlert.className = 'alert alert-error';
                }
            } catch (err) {
                perfAlert.textContent = 'Error de conexión.';
                perfAlert.className = 'alert alert-error';
            } finally {
                btnSave.disabled = false;
                btnSave.textContent = 'Crear Perfil';
            }
        };
    }
    // Evento Logout
    const btnLogout = document.getElementById('btn-logout');
    if (btnLogout) {
        btnLogout.onclick = async () => {
            try {
                await fetch(`${API_URL}/logout`, { method: 'POST', headers: authHeaders() });
            } catch (_) {}
            localStorage.clear(); // Limpieza total
            window.location.href = 'signin.html';
        };
    }
});

async function loadProfiles() {
    const grid = document.getElementById('profiles-grid');
    try {
        const res = await fetch(`${API_URL}/session/perfiles`, { headers: authHeaders() });
        if (!res.ok) {
            localStorage.removeItem('qflix_token');
            window.location.href = 'signin.html';
            return;
        }

        const data = await res.json();
        if (data.status === 'success' && data.data.length > 0) {
            grid.innerHTML = '';
            // Si el perfil tiene ID 0 es el fallback de "sin perfiles"
            data.data.forEach(p => {
                if (p.ID_PERFIL === 0) return; 

                const card = document.createElement('div');
                card.className = 'profile-card';
                card.innerHTML = `
                    <div class="profile-avatar-wrapper">
                        <img src="https://api.dicebear.com/7.x/bottts/svg?seed=${p.NOMBRE}" alt="${p.NOMBRE}" class="profile-avatar">
                    </div>
                    <span class="profile-name">${p.NOMBRE}</span>
                    ${p.TIPO === 'INFANTIL' ? '<span class="profile-badge-kids">KIDS</span>' : ''}
                `;
                card.onclick = () => selectProfile(p);
                grid.appendChild(card);
            });
            
            if (grid.innerHTML === '') {
                grid.innerHTML = '<p class="text-center">No hay perfiles creados.</p>';
            }
        }
    } catch (err) {
        grid.innerHTML = '<p class="text-center" style="color:var(--error)">Error cargando perfiles.</p>';
    }
}

function selectProfile(perfil) {
    localStorage.setItem('qflix_perfil_id', perfil.ID_PERFIL);
    localStorage.setItem('qflix_perfil_nombre', perfil.NOMBRE);
    localStorage.setItem('qflix_perfil_tipo', perfil.TIPO);
    
    // Animación de entrada
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.5s ease';
    
    setTimeout(() => {
        window.location.href = 'index.html';
    }, 500);
}
