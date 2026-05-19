// ===================================================
// LOGIN.JS — Autenticación contra Oracle
// ===================================================
const API_URL = 'http://localhost:8000/api';

document.addEventListener('DOMContentLoaded', () => {
    const form = document.querySelector('.form-stack');
    const btn = document.getElementById('btn-login');
    const alertBox = document.getElementById('alert-login');

    // Botones de Acceso Rápido
    document.querySelectorAll('.btn-role').forEach(btnRole => {
        btnRole.addEventListener('click', () => {
            document.getElementById('login-user').value = btnRole.dataset.user;
            document.getElementById('login-pass').value = btnRole.dataset.pass;
            // Remover 'active' de otros y poner en este
            document.querySelectorAll('.btn-role').forEach(b => b.classList.remove('active'));
            btnRole.classList.add('active');
        });
    });

    if (form) {
        form.addEventListener('submit', async (e) => {
            e.preventDefault();
            const usuario = document.getElementById('login-user').value;
            const password = document.getElementById('login-pass').value;

            btn.disabled = true;
            btn.textContent = 'Autenticando en Oracle...';
            alertBox.className = 'alert hidden';

            try {
                const response = await fetch(`${API_URL}/login`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ usuario, password })
                });

                const data = await response.json();

                if (response.ok) {
                    // Guardar datos en el cliente
                    localStorage.setItem('qflix_token', data.token);
                    localStorage.setItem('qflix_usuario', data.usuario);
                    localStorage.setItem('qflix_rol', data.rol);
                    localStorage.setItem('qflix_rol_label', data.rol_label);
                    localStorage.setItem('qflix_modulos', JSON.stringify(data.modulos));

                    alertBox.textContent = '¡Bienvenido! Entrando...';
                    alertBox.className = 'alert alert-success';

                    // REDIRECCIÓN DIFERENCIADA
                    const isAdmin = ['ROL_ADMIN', 'ROL_ANALISTA', 'ROL_SOPORTE'].includes(data.rol);
                    console.log("LOGIN SUCCESS. Role:", data.rol, "IsAdmin:", isAdmin);
                    
                    alertBox.textContent = isAdmin ? 'ACCESO ADMIN DETECTADO -> index.html' : '¡Bienvenido! Entrando...';
                    alertBox.className = 'alert alert-success';

                    setTimeout(() => {
                        if (isAdmin) {
                            console.log("Redirecting to index.html...");
                            window.location.href = 'index.html';
                        } else {
                            console.log("Redirecting to profiles.html...");
                            window.location.href = 'profiles.html';
                        }
                    }, 1000);
                } else {
                    alertBox.textContent = data.detail || 'Error de autenticación.';
                    alertBox.className = 'alert alert-error';
                }
            } catch (err) {
                alertBox.textContent = 'No se pudo conectar con el servidor backend.';
                alertBox.className = 'alert alert-error';
            } finally {
                btn.disabled = false;
                btn.textContent = 'Entrar a QuindioFlix';
            }
        });
    }
});
