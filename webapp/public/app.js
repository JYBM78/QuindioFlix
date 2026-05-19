// ===================================================
// APP.JS — Dashboard QuindioFlix (Protegido por Sesión)
// ===================================================
const API_URL = window.location.origin + '/api';

// ========== SESIÓN: VERIFICACIÓN AL CARGAR ==========
const token = localStorage.getItem('qflix_token');
const perfilId = localStorage.getItem('qflix_perfil_id');

const rol = localStorage.getItem('qflix_rol') || '';
const isAdmin = ['ROL_ADMIN', 'ROL_ANALISTA', 'ROL_SOPORTE'].includes(rol);

if (!token) {
    window.location.href = 'login.html';
}
if (!perfilId && !isAdmin) {
    window.location.href = 'profiles.html';
}

function authHeaders(extra = {}) {
    return { 'Authorization': `Bearer ${token}`, ...extra };
}

// ========== INIT ==========
document.addEventListener('DOMContentLoaded', async () => {
    try {
        const res = await fetch(`${API_URL}/session`, { headers: authHeaders() });
        if (!res.ok) { clearSession(); return; }
        const data = await res.json();
        
        // Pintar navbar
        const perfilNombre = localStorage.getItem('qflix_perfil_nombre') || (isAdmin ? 'Admin Console' : 'Invitado');
        const perfilTipo = localStorage.getItem('qflix_perfil_tipo') || 'ADULTO';
        
        const perfilAvatar = localStorage.getItem('qflix_perfil_nombre') || 'Guest';
        
        document.getElementById('nav-user').innerHTML = `
            <div class="nav-profile-pill">
                <img src="https://api.dicebear.com/7.x/bottts/svg?seed=${perfilAvatar}" class="nav-avatar">
                <div class="nav-user-details">
                    <span class="user-name">${data.usuario}</span>
                    <span class="active-profile">${perfilNombre}${perfilTipo === 'INFANTIL' ? ' (KIDS)' : ''}</span>
                </div>
                ${isAdmin ? '<a href="profiles.html" class="btn-change-profile" title="Ver como usuario">📺</a>' : ''}
            </div>
        `;
        
        const rolBadge = document.getElementById('nav-role-badge');
        rolBadge.textContent = data.rol_label;
        rolBadge.className = 'nav-role-badge role-' + data.rol.replace('ROL_', '').toLowerCase();

        // Filtrar módulos visibles según ROL
        filterModulesByRole(data.modulos);

    } catch (err) {
        clearSession();
        return;
    }

    const inits = [
        checkSystemStatus, initFormRegistro, initBtnRenovar, 
        initBtnReporte, initBtnLogout, initModuloCambiarPlan, 
        initModuloCatalogo, initDashboardTabs, initModuloAnalisis
    ];
    inits.forEach(fn => {
        try { fn(); } catch (e) { console.error(`Error inicializando ${fn.name}:`, e); }
    });
});

// ========== NAVEGACIÓN POR PESTAÑAS (MAIN TABS) ==========
function initDashboardTabs() {
    const tabs = document.querySelectorAll('.dashboard-tabs .btn-tab');
    const panes = document.querySelectorAll('.main-tab-pane');

    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            const targetId = tab.dataset.mainTab;
            
            // UI Update
            tabs.forEach(t => t.classList.remove('active'));
            panes.forEach(p => p.classList.remove('active'));
            
            tab.classList.add('active');
            const targetPane = document.getElementById(targetId);
            if (targetPane) targetPane.classList.add('active');
            
            // Si la pestaña es catálogo o reportes, podríamos querer disparar un auto-refresh
            // Pero por ahora lo dejamos así para que el usuario controle la carga.
        });
    });
}


// ========== FILTRAR MÓDULOS POR ROL ==========
function filterModulesByRole(modulos) {
    console.log("Filtering modules for:", modulos);
    const allModules = document.querySelectorAll('[data-modulo]');
    let visibleCount = 0;

    allModules.forEach(mod => {
        const moduleName = mod.getAttribute('data-modulo');
        if (modulos.includes(moduleName)) {
            mod.style.display = '';
            visibleCount++;
        } else {
            mod.style.display = 'none';
        }
    });

    console.log("Visible modules count:", visibleCount);
    const emptyState = document.getElementById('modulo-sin-acceso');
    if (emptyState) {
        // Solo mostramos el mensaje de "Sin Acceso" si NO hay NINGÚN módulo visible
        // Importante: ROL_ANALISTA tiene 1 módulo (reportes), por lo que visibleCount debería ser 1.
        emptyState.style.display = visibleCount > 0 ? 'none' : '';
    }

    // Gestionar visibilidad de las Pestañas (Tabs) según los módulos que contienen
    updateTabVisibility(modulos);
}

function updateTabVisibility(userModulos) {
    const tabGroups = {
        'tab-btn-usuarios': ['registro', 'cambiar-plan'],
        'tab-btn-operaciones': ['renovacion'],
        'tab-btn-catalogo': ['catalogo'],
        'tab-btn-analisis': ['reportes']
    };

    for (const [tabId, requiredModules] of Object.entries(tabGroups)) {
        const tabBtn = document.getElementById(tabId);
        if (!tabBtn) continue;

        // Si el usuario tiene AL MENOS UNO de los módulos de este tab, lo mostramos
        const hasAccess = requiredModules.some(m => userModulos.includes(m));
        tabBtn.style.display = hasAccess ? '' : 'none';
    }
}


// ========== LOGOUT ==========
function initBtnLogout() {
    const btnLogout = document.getElementById('btn-logout');
    if (!btnLogout) return;
    btnLogout.addEventListener('click', async () => {
        try {
            await fetch(`${API_URL}/logout`, { method: 'POST', headers: authHeaders() });
        } catch (_) {}
        clearSession();
    });
}

function clearSession() {
    localStorage.removeItem('qflix_token');
    localStorage.removeItem('qflix_usuario');
    localStorage.removeItem('qflix_perfil_id');
    localStorage.removeItem('qflix_perfil_nombre');
    localStorage.removeItem('qflix_perfil_tipo');
    window.location.href = 'signin.html';
}


// ========== STATUS DB ==========
async function checkSystemStatus() {
    const statusBadge = document.getElementById('db-status');
    try {
        const response = await fetch(`${API_URL}/status-db`);
        const data = await response.json();
        if (data.status === 'success') {
            statusBadge.textContent = '🟢 Motor Oracle Detectado (' + data.version_db + ')';
            statusBadge.className = 'status-badge online';
        } else {
            statusBadge.textContent = '🔴 Fallo de conexión DB';
            statusBadge.className = 'status-badge offline';
        }
    } catch (err) {
        statusBadge.textContent = '🔴 Servidor Backend/API Interrumpido';
        statusBadge.className = 'status-badge offline';
    }
}


// ============================================================
// MÓDULO: REGISTRO DE USUARIOS
// ============================================================
function initFormRegistro() {
    const formRegistro = document.getElementById('form-registro');
    if (!formRegistro) return;

    formRegistro.addEventListener('submit', async (e) => {
        e.preventDefault();
        const btn = document.getElementById('btn-registrar');
        const alertBox = document.getElementById('alert-registro');
        
        btn.disabled = true;
        btn.textContent = 'Procesando...';
        alertBox.className = 'alert hidden';

        const payload = {
            nombre: document.getElementById('reg-nombre').value,
            email: document.getElementById('reg-email').value,
            telefono: '3000000000', // Default para demo
            id_plan: parseInt(document.getElementById('reg-plan').value),
            fecha_nac: '1995-01-01', // Default para demo
            ciudad: 'Armenia', // Default para demo
            monto_pago_inicial: parseFloat(document.getElementById('reg-monto').value),
            metodo_pago: 'Tarjeta de Crédito'
        };

        try {
            const res = await fetch(`${API_URL}/transacciones/registro`, {
                method: 'POST',
                headers: authHeaders({ 'Content-Type': 'application/json' }),
                body: JSON.stringify(payload)
            });
            if (res.status === 401) { clearSession(); return; }
            const data = await res.json();
            alertBox.textContent = data.mensaje;
            alertBox.className = data.status === 'success' ? 'alert alert-success' : 'alert alert-error';
            if (data.status === 'success') formRegistro.reset();
        } catch (err) {
            alertBox.textContent = 'Error de Red.';
            alertBox.className = 'alert alert-error';
        } finally {
            btn.disabled = false;
            btn.textContent = 'Ejecutar Transacción SQL';
        }
    });
}


// ============================================================
// MÓDULO: CATÁLOGO DE CONTENIDO (CON FILTRO INFANTIL)
// ============================================================
function initModuloCatalogo() {
    // Tabs del Catálogo (Sub-tabs)
    document.querySelectorAll('.catalogo-tabs .btn-tab').forEach(btn => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.btn-tab').forEach(b => b.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            btn.classList.add('active');
            const target = document.getElementById(btn.dataset.tab);
            if (target) target.classList.add('active');
        });
    });

    // Cargar catálogo (Pasando el Perfil ID para el filtro de niños)
    const btnCatalogo = document.getElementById('btn-cargar-catalogo');
    if (btnCatalogo) {
        btnCatalogo.addEventListener('click', async () => {
            const tbody = document.getElementById('tabla-catalogo-body');
            const currentPerfilId = localStorage.getItem('qflix_perfil_id');
            const url = `${API_URL}/catalogo/contenido?id_perfil=${currentPerfilId}`;
            
            btnCatalogo.disabled = true;
            btnCatalogo.textContent = 'Consultando BD...';
            tbody.innerHTML = '<tr><td colspan="8" class="text-center">Cargando catálogo...</td></tr>';

            try {
                const res = await fetch(url, { headers: authHeaders() });
                const data = await res.json();

                if (data.status === 'success' && data.data.length > 0) {
                    tbody.innerHTML = '';
                    data.data.forEach(c => {
                        const tr = document.createElement('tr');
                        tr.innerHTML = `
                            <td>${c.ID_CONTENIDO}</td>
                            <td><strong>${c.TITULO}</strong></td>
                            <td>${c.ANIO_LANZAMIENTO || '—'}</td>
                            <td>${c.DURACION || '—'}</td>
                            <td><span class="edad-badge">${c.CLASIFICACION_EDAD}</span></td>
                            <td>${c.ES_ORIGINAL === 'Y' ? '⭐ Original' : '—'}</td>
                            <td>${c.POPULARIDAD || 0}</td>
                            <td>${c.CATEGORIA}</td>
                        `;
                        tbody.appendChild(tr);
                    });
                } else if (data.status === 'success') {
                    tbody.innerHTML = '<tr><td colspan="8" class="text-center">No hay contenido disponible para tu perfil.</td></tr>';
                }
            } catch (err) {
                tbody.innerHTML = '<tr><td colspan="8" class="text-center">Error de red.</td></tr>';
            } finally {
                btnCatalogo.disabled = false;
                btnCatalogo.textContent = 'Cargar Catálogo desde BD';
            }
        });
    }

    // Estadísticas
    const btnStats = document.getElementById('btn-cargar-stats');
    if (btnStats) {
        btnStats.addEventListener('click', async () => {
            const tbody = document.getElementById('tabla-stats-body');
            btnStats.disabled = true;
            try {
                const res = await fetch(`${API_URL}/catalogo/estadisticas`, { headers: authHeaders() });
                const data = await res.json();
                if (data.status === 'success') {
                    tbody.innerHTML = '';
                    data.data.forEach(c => {
                        const tr = document.createElement('tr');
                        tr.innerHTML = `<td>${c.TITULO}</td><td>${c.TOTAL_REPRODUCCIONES}</td><td>${c.PROMEDIO_ESTRELLAS || '—'}</td>`;
                        tbody.appendChild(tr);
                    });
                }
            } catch (_) {}
            finally { btnStats.disabled = false; }
        });
    }
}

// ============================================================
// MÓDULO: ANÁLISIS Y REPORTES (ADMIN, ANALISTA)
// ============================================================
let currentChart = null;

function initModuloAnalisis() {
    const subTabs = document.querySelectorAll('.sub-tabs-container .btn-sub-tab');
    const subPanes = document.querySelectorAll('.analysis-controls .sub-tab-pane');

    if (subTabs.length === 0) return;

    subTabs.forEach(tab => {
        tab.addEventListener('click', () => {
            const target = tab.dataset.subTab;
            subTabs.forEach(t => t.classList.remove('active'));
            subPanes.forEach(p => p.classList.remove('active'));
            tab.classList.add('active');
            const pane = document.getElementById(target);
            if (pane) pane.classList.add('active');
        });
    });

    // Listeners para botones de generación
    document.getElementById('btn-run-top10')?.addEventListener('click', runReportTop10);
    document.getElementById('btn-run-consumo')?.addEventListener('click', runReportConsumo);
    document.getElementById('btn-run-finanzas')?.addEventListener('click', runReportFinanzas);
    document.getElementById('btn-run-calif')?.addEventListener('click', runReportCalif);
    document.getElementById('btn-run-rendimiento')?.addEventListener('click', runReportRendimiento);
    document.getElementById('btn-run-vencidos')?.addEventListener('click', runReportVencidos);

    // Cargar listas dinámicas
    populateGeneroDropdown();
}

async function populateGeneroDropdown() {
    const select = document.getElementById('an-genero');
    if (!select) return;

    try {
        const res = await fetch(`${API_URL}/reportes/listado-generos?_=${Date.now()}`, { headers: authHeaders() });
        if (!res.ok) {
            const errData = await res.json().catch(() => ({}));
            select.innerHTML = `<option value="" disabled>Error: ${errData.detail || res.status}</option>`;
            return;
        }
        const data = await res.json();
        if (data.status === 'success') {
            select.innerHTML = '<option value="" disabled selected>Selecciona un Género...</option>';
            data.data.forEach(g => {
                const opt = document.createElement('option');
                opt.value = g.nombre;
                opt.textContent = g.nombre;
                select.appendChild(opt);
            });
        } else {
            select.innerHTML = `<option value="" disabled>${data.mensaje || 'Error desconocido'}</option>`;
        }
    } catch (err) {
        console.error("Error populating genres:", err);
        select.innerHTML = '<option value="" disabled>Error de red o servidor</option>';
    }
}

async function renderAnalysisChart(label, labels, values, type = 'bar') {
    const canvas = document.getElementById('chart-analisis');
    const tableContainer = document.getElementById('analysis-table-container');
    const emptyState = document.getElementById('chart-empty');
    if (!canvas) return;

    if (emptyState) emptyState.classList.add('hidden');
    
    // Alternar visibilidad: Mostrar Canvas, Ocultar Tabla
    canvas.classList.remove('hidden');
    if (tableContainer) tableContainer.classList.add('hidden');

    if (labels.length === 0) {
        alert("Atención: No se encontraron datos para los parámetros seleccionados.");
        return;
    }

    if (typeof Chart === 'undefined') {
        alert("Error: La librería Chart.js no se ha cargado correctamente.");
        return;
    }

    if (currentChart) currentChart.destroy();

    // Paleta de colores vibrantes y variados (basado en la referencia del usuario)
    const colorfulPalette = [
        'rgba(52, 152, 219, 0.8)',  // Azul
        'rgba(46, 204, 113, 0.8)',  // Verde menta
        'rgba(26, 188, 156, 0.8)',  // Turquesa
        'rgba(169, 223, 191, 0.8)', // Verde claro
        'rgba(244, 208, 63, 0.8)',  // Amarillo
        'rgba(40, 116, 166, 0.8)',  // Azul oscuro
        'rgba(125, 102, 182, 0.8)', // Púrpura suave
        'rgba(133, 193, 233, 0.8)', // Celeste
        'rgba(236, 112, 99, 0.8)',  // Rosa/Rojo suave
        'rgba(211, 84, 0, 0.8)',    // Naranja tierra
        'rgba(149, 165, 166, 0.8)'  // Gris
    ];

    // Para barras, si hay pocos datos, usamos colores distintos para cada barra
    const bgColors = labels.map((_, i) => colorfulPalette[i % colorfulPalette.length]);

    currentChart = new Chart(canvas, {
        type: type,
        data: {
            labels: labels,
            datasets: [{
                label: label,
                data: values,
                backgroundColor: bgColors,
                borderColor: 'rgba(0, 0, 0, 0.4)',
                borderWidth: 1,
                borderRadius: 4, 
                barPercentage: 0.2, // Barras ultra-delgadas como pidió el usuario
                categoryPercentage: 0.4,
                hoverBackgroundColor: 'rgba(229, 9, 20, 0.9)', // Resalte al pasar el cursor
                hoverBorderColor: '#000',
                hoverBorderWidth: 2
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            layout: {
                padding: {
                    top: 20,
                    bottom: 10,
                    left: 20,
                    right: 20
                }
            },
            animation: { duration: 800 },
            plugins: {
                legend: { 
                    display: type === 'pie',
                    position: 'bottom',
                    labels: { color: '#333', font: { family: 'Outfit', size: 10 } }
                },
                tooltip: { 
                    enabled: true,
                    backgroundColor: 'rgba(0,0,0,0.8)',
                    titleFont: { family: 'Outfit', size: 12 },
                    bodyFont: { family: 'Outfit', size: 10 },
                    padding: 6,
                    cornerRadius: 6,
                    displayColors: true
                },
                title: {
                    display: true,
                    text: label.toUpperCase(),
                    color: '#333',
                    font: { size: 12, weight: 'bold', family: 'Outfit' }
                }
            },
            scales: type === 'pie' ? {} : {
                y: { 
                    beginAtZero: true, 
                    grid: { color: 'rgba(0,0,0,0.05)' }, 
                    ticks: { color: '#555', font: { family: 'Outfit', size: 9 } } 
                },
                x: { 
                    grid: { display: false }, 
                    ticks: { color: '#555', font: { family: 'Outfit', size: 9 } } 
                }
            }
        }
    });
}

async function runReportTop10() {
    const btn = document.getElementById('btn-run-top10');
    try {
        const ciudad = document.getElementById('an-ciudad').value || 'Armenia';
        if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }
        
        console.log("Ejecutando Top 10 para:", ciudad);
        const res = await fetch(`${API_URL}/reportes/top10-ciudad?ciudad=${ciudad}`, { headers: authHeaders() });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        
        const data = await res.json();
        if (data.status === 'success') {
            renderAnalysisChart(`Top 10 Contenido en ${ciudad}`, data.data.map(d => d.TITULO), data.data.map(d => d.NUM_REPRODUCCIONES));
        } else {
            alert("Error en reporte: " + data.mensaje);
        }
    } catch (err) {
        console.error(err);
        alert("No se pudo cargar el reporte. Verifica la conexión.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Generar Top 10'; }
    }
}

async function runReportConsumo() {
    const btn = document.getElementById('btn-run-consumo');
    try {
        const tipo = document.getElementById('an-consumo-tipo').value;
        const fi = document.getElementById('fecha-inicio').value;
        const ff = document.getElementById('fecha-fin').value;
        if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }

        const url = `${API_URL}/reportes/consumo?tipo=${tipo}&fecha_inicio=${fi}&fecha_fin=${ff}`;
        const res = await fetch(url, { headers: authHeaders() });
        const data = await res.json();
        if (data.status === 'success') {
            const labels = data.data.map(d => d.ETIQUETA);
            const values = data.data.map(d => d.VALOR);
            renderAnalysisChart(`Consumo por ${tipo.toUpperCase()}`, labels, values, (tipo === 'dispositivo' || tipo === 'plan' ? 'pie' : 'bar'));
        }
    } catch (err) {
        console.error(err);
        alert("Error al cargar reporte de consumo.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Generar Reporte'; }
    }
}

async function runReportFinanzas() {
    const btn = document.getElementById('btn-run-finanzas');
    try {
        const tipo = document.getElementById('an-finanzas-tipo').value;
        const fi = document.getElementById('an-fin-inicio').value;
        const ff = document.getElementById('an-fin-fin').value;
        if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }

        const url = `${API_URL}/reportes/finanzas?tipo=${tipo}&fecha_inicio=${fi}&fecha_fin=${ff}`;
        const res = await fetch(url, { headers: authHeaders() });
        const data = await res.json();
        if (data.status === 'success') {
            renderAnalysisChart(`Ingresos por ${tipo.toUpperCase()} (S/.)`, data.data.map(d => d.ETIQUETA), data.data.map(d => d.VALOR), 'bar');
        }
    } catch (err) {
        console.error(err);
        alert("Error al cargar reporte financiero.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Generar Reporte'; }
    }
}

async function runReportCalif() {
    const btn = document.getElementById('btn-run-calif');
    try {
        const genero = document.getElementById('an-genero').value || 'Acción';
        if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }

        const res = await fetch(`${API_URL}/reportes/calificacion-genero?genero=${genero}`, { headers: authHeaders() });
        const data = await res.json();
        if (data.status === 'success') {
            renderAnalysisChart(`Promedio Estrellas: ${genero}`, data.data.map(d => d.CATEGORIA), data.data.map(d => d.PROMEDIO));
        }
    } catch (err) {
        console.error(err);
        alert("Error al cargar calificaciones.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Ver Promedios'; }
    }
}

async function runReportRendimiento() {
    const btn = document.getElementById('btn-run-rendimiento');
    try {
        const tipo = document.getElementById('an-rendimiento-tipo').value;
        if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }

        const res = await fetch(`${API_URL}/reportes/rendimiento-equipo?tipo=${tipo}`, { headers: authHeaders() });
        const data = await res.json();
        if (data.status === 'success') {
            const label = tipo === 'publicaciones' ? 'Contenidos Publicados' : 'Reportes Resueltos';
            renderAnalysisChart(label, data.data.map(d => d.ETIQUETA), data.data.map(d => d.VALOR), 'bar');
        }
    } catch (err) {
        console.error(err);
        alert("Error al cargar rendimiento.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Ver Rendimiento'; }
    }
}

async function runReportVencidos() {
    const btn = document.getElementById('btn-run-vencidos');
    const container = document.getElementById('analysis-table-container');
    const head = document.getElementById('analysis-table-head');
    const body = document.getElementById('analysis-table-body');
    const canvas = document.getElementById('chart-analisis');
    const emptyState = document.getElementById('chart-empty');

    if (btn) { btn.disabled = true; btn.textContent = 'Procesando...'; }

    try {
        const res = await fetch(`${API_URL}/reportes/usuarios-vencidos`, { headers: authHeaders() });
        const data = await res.json();
        console.log("Reporte Vencidos - Respuesta API:", data);

        if (data.status === 'success') {
            console.log("Cargando", data.data.length, "registros en la tabla...");
            if (emptyState) emptyState.classList.add('hidden');
            if (canvas) canvas.classList.add('hidden');
            if (container) container.classList.remove('hidden');

            // Renderizar tabla
            head.innerHTML = `
                <tr>
                    <th>Nombre</th>
                    <th>Email</th>
                    <th>Plan</th>
                    <th>Días Mora</th>
                    <th>Monto Adeudado</th>
                </tr>
            `;

            if (data.data.length === 0) {
                body.innerHTML = '<tr><td colspan="5" class="text-center">No hay usuarios con suscripción vencida.</td></tr>';
            } else {
                body.innerHTML = '';
                data.data.forEach(d => {
                    const tr = document.createElement('tr');
                    tr.innerHTML = `
                        <td>${d.NOMBRE}</td>
                        <td>${d.EMAIL}</td>
                        <td><span class="plan-badge">${d.PLAN}</span></td>
                        <td><span class="mora-badge">${d.DIAS_MORA} días</span></td>
                        <td class="debt-value">S/. ${d.MONTO_ADEUDADO}</td>
                    `;
                    body.appendChild(tr);
                });
            }
        } else {
            alert("Error: " + data.mensaje);
        }
    } catch (err) {
        console.error(err);
        alert("Error al cargar reporte de vencidos.");
    } finally {
        if (btn) { btn.disabled = false; btn.textContent = 'Generar Reporte Integral'; }
    }
}


// ============================================================
// MÓDULOS DE ADMINISTRACIÓN (RENOVACIÓN, SOPORTE, ETC.)
// ============================================================

function initBtnRenovar() {
    const btn = document.getElementById('btn-renovar');
    if (!btn) return;
    btn.addEventListener('click', async () => {
        const alertBox = document.getElementById('alert-renovacion');
        btn.disabled = true;
        btn.textContent = 'Procesando...';
        alertBox.classList.add('hidden');

        try {
            const res = await fetch(`${API_URL}/transacciones/renovacion`, { 
                method: 'POST', 
                headers: authHeaders() 
            });
            const data = await res.json();
            alertBox.textContent = data.mensaje;
            alertBox.className = `alert ${data.status === 'success' ? 'alert-success' : 'alert-error'}`;
            alertBox.classList.remove('hidden');
        } catch (err) {
            alertBox.textContent = 'Error de red al procesar renovación.';
            alertBox.className = 'alert alert-error';
            alertBox.classList.remove('hidden');
        } finally {
            btn.disabled = false;
            btn.textContent = 'Disparar Worker de Renovación en BD';
        }
    });
}

function initModuloCambiarPlan() {
    const btnBuscar = document.getElementById('btn-buscar-usuario');
    if (!btnBuscar) return;

    btnBuscar.addEventListener('click', async () => {
        const email = document.getElementById('soporte-email').value;
        const res = await fetch(`${API_URL}/soporte/usuario?email=${email}`, { headers: authHeaders() });
        const data = await res.json();
        const formCambio = document.getElementById('soporte-cambio');
        
        if (data.status === 'success') {
            document.getElementById('soporte-sel-nombre').textContent = data.data.NOMBRE;
            document.getElementById('soporte-sel-plan').textContent = data.data.PLAN_ACTUAL;
            document.getElementById('soporte-sel-id').value = data.data.ID_USUARIO;
            
            // Cargar planes
            const resPlanes = await fetch(`${API_URL}/public/planes`);
            const planes = await resPlanes.json();
            const select = document.getElementById('soporte-nuevo-plan');
            select.innerHTML = '<option value="" disabled selected>Seleccionar nuevo plan...</option>';
            planes.forEach(p => {
                select.innerHTML += `<option value="${p.id_plan}">${p.nombre} (S/. ${p.precio})</option>`;
            });

            formCambio.classList.remove('hidden');
        } else {
            alert("Usuario no encontrado.");
        }
    });

    document.getElementById('btn-cambiar-plan')?.addEventListener('click', async () => {
        const idUsuario = document.getElementById('soporte-sel-id').value;
        const idPlan = document.getElementById('soporte-nuevo-plan').value;
        const res = await fetch(`${API_URL}/transacciones/cambiar-plan`, {
            method: 'POST',
            headers: authHeaders({ 'Content-Type': 'application/json' }),
            body: JSON.stringify({ id_usuario: parseInt(idUsuario), id_plan: parseInt(idPlan) })
        });
        const data = await res.json();
        alert(data.mensaje);
    });
}

function initBtnReporte() {
    // Definición básica para evitar errores si se llama
}
