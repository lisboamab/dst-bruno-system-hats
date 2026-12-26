"""Gera anim/bruno_chapeu_esqueleto.zip: um elemento "swap_hat" por pose do esqueleto.
As matrizes idle1-4 e idle6 são as do crânio (headbase_skel) na animação do jogo;
idle5 (sem cabeça: vai no pé) e idle7-8 (criatura) foram ajustadas à mão.
Uso: gerar_anim.py <pasta do mod>"""
import sys, struct, zipfile, math
BANCO = "bruno_chapeu_esqueleto"
def gira(graus, s, tx, ty):
    r = math.radians(graus); c, n = math.cos(r)*s, math.sin(r)*s
    return (c, n, -n, c, tx, ty)            # graus > 0: sentido horário na tela
POSES = {                                    # (quadro do chapéu, matriz a b c d tx ty)
    "idle1": (0, (-0.7071, -0.7071, 0.7071, -0.7071, -39.65, -62.95)),
    "idle2": (0, (0.94, -0.42, 0.36, 0.69, 61.3, 26.75)),
    "idle3": (1, (0.61, -0.79, 0.79, 0.61, 61.45, -90.1)),
    "idle4": (0, (0.70, -0.71, 0.71, 0.70, 45.1, -8.6)),
    "idle5": (0, gira(8, 0.55, 14, -118)),
    "idle6": (0, (0.62, -0.77, 0.77, 0.62, 32.55, -119.85)),
    "idle7": (0, gira(0, 1.05, -20, -88)),
    "idle8": (0, gira(-24, 0.95, 60, 10)),
}
def hash_klei(s):
    h = 0
    for ch in s.lower(): h = (ord(ch) + (h << 6) + (h << 16) - h) & 0xFFFFFFFF
    return h
def texto(s): b = s.encode(); return struct.pack("<i", len(b)) + b
def anim_bin():
    nomes = {hash_klei(n): n for n in (BANCO, "swap_hat", "chapeu")}
    corpo = b""
    for pose, (quadro, m) in POSES.items():
        corpo += texto(pose) + struct.pack("<BIfi", 255, hash_klei(BANCO), 30.0, 1)
        corpo += struct.pack("<4f", m[4], m[5] - 110, 520, 520)            # caixa de seleção
        corpo += struct.pack("<ii", 0, 1)                                   # eventos, elementos
        corpo += struct.pack("<IiI7f", hash_klei("swap_hat"), quadro, hash_klei("chapeu"), *m, -5.0)
    tab = struct.pack("<i", len(nomes)) + b"".join(struct.pack("<I", h) + texto(n) for h, n in nomes.items())
    n = len(POSES)
    return b"ANIM" + struct.pack("<5i", 4, n, n, 0, n) + corpo + tab
if __name__ == "__main__":
    with zipfile.ZipFile(sys.argv[1] + "/anim/" + BANCO + ".zip", "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("anim.bin", anim_bin())
