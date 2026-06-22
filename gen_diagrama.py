import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch

fig, ax = plt.subplots(figsize=(10, 7))
ax.set_xlim(0, 10)
ax.set_ylim(0, 8)
ax.axis('off')

def caja(x, y, w, h, texto, color="#3F51B5", textcolor="white", fontsize=10):
    box = FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.08",
                          linewidth=1.2, edgecolor="#222222", facecolor=color)
    ax.add_patch(box)
    ax.text(x + w/2, y + h/2, texto, ha='center', va='center',
            color=textcolor, fontsize=fontsize, weight='bold', wrap=True)

def flecha(x1, y1, x2, y2, texto=""):
    arrow = FancyArrowPatch((x1, y1), (x2, y2), arrowstyle='-|>',
                             mutation_scale=14, linewidth=1.4, color="#444444")
    ax.add_patch(arrow)
    if texto:
        ax.text((x1+x2)/2 + 0.15, (y1+y2)/2, texto, fontsize=8, color="#444444")

# Pantallas
caja(3.6, 6.6, 2.8, 0.8, "Login\n(Firebase Auth)", color="#5C6BC0")
caja(3.6, 5.2, 2.8, 0.8, "Home\n(bottom navigation)", color="#3949AB")

caja(0.3, 3.6, 2.6, 0.8, "Habitaciones\n(listado)", color="#43A047")
caja(0.3, 2.2, 2.6, 0.8, "Detalle de\nhabitacion", color="#66BB6A")

caja(3.6, 3.6, 2.6, 0.8, "Reportes de\nmantenimiento", color="#FB8C00")

caja(6.9, 3.6, 2.6, 0.8, "Perfil /\ncerrar sesion", color="#8E24AA")

caja(3.0, 0.4, 4.0, 0.9, "Firebase\n(Auth + Firestore)", color="#212121")

# Flechas de navegacion
flecha(5.0, 6.6, 5.0, 6.0)
flecha(4.6, 5.2, 1.6, 4.4, "ver")
flecha(4.9, 5.2, 4.9, 4.4, "ver")
flecha(5.6, 5.2, 8.2, 4.4, "ver")
flecha(1.6, 3.6, 1.6, 3.0, "tocar")
flecha(2.9, 2.6, 4.0, 3.0, "genera reporte")

# Flechas CRUD hacia Firebase
flecha(1.6, 2.2, 4.2, 1.0, "CRUD\nhabitaciones")
flecha(4.9, 3.6, 4.9, 1.3, "CRUD\nreportes")
flecha(8.2, 3.6, 6.2, 1.0, "login / logout")

ax.text(0.1, 7.7, "Diagrama de funcionalidad - Motel App Movil", fontsize=13, weight='bold')

plt.tight_layout()
plt.savefig("/home/claude/motel_app_movil/security/../diagrama_funcionalidad.png", dpi=200, bbox_inches='tight')
print("listo")
