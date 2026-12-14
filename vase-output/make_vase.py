"""Textured vase generator: 170 x 170 x 250 mm, carved stroke texture in overlapping helical patches."""
import numpy as np, sys, time
from scipy.interpolate import PchipInterpolator

SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 7
rng = np.random.default_rng(SEED)
H = 250.0
NT, NZ = 1024, 501
th = np.linspace(0, 2*np.pi, NT, endpoint=False)
z = np.linspace(0, H, NZ)
dth, dz = 2*np.pi/NT, H/(NZ-1)

prof = PchipInterpolator([0, 8, 35, 85, 130, 175, 210, 232, 244, 250],
                         [58, 66, 78, 85, 82, 68, 50, 38, 34.5, 34])

def sstep(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)

def rform(TH, Z):
    zn = Z/H
    form = (0.035*np.cos(2*(TH-0.6-0.9*zn))
            + 0.03*np.cos(TH-2.0+1.5*zn)*np.sin(np.pi*zn)
            + 0.015*np.cos(3*TH+1.0+2.2*zn)
            + 0.010*np.cos(5*TH+0.3-3.0*zn))
    fade = 1 - 0.7*sstep(205, 245, Z)
    return prof(Z)*(1+form*fade)

TH, Z = np.meshgrid(th, z)          # (NZ, NT)
RF = rform(TH, Z)
zn = Z/H

# ---------- helical patches (bands) ----------
PITCH, M = 300.0, 3
BANDH = PITCH/M
def wcoord(TH, Z):
    zn = Z/H
    wn = (11*np.sin(2*TH+1.3+3*zn) + 5*np.sin(3*TH-0.7+5*zn) + 3*np.sin(5*TH+2.0-4*zn)
          + 6*np.sin(TH+0.4+7*zn))
    return Z + TH/(2*np.pi)*PITCH + wn
W = wcoord(TH, Z)
BAND = np.floor(W/BANDH).astype(int)
T = W/BANDH - BAND                 # 0 = lower seam, 1 = upper seam
BID = BAND % M

# overlapping "sheet" lip at each seam
A_band = np.array([3.0, 2.4, 3.4, 2.7])
amod = 0.65 + 0.35*np.sin(3*TH + 2*np.pi*zn*1.5 + BID)
lip = A_band[BID]*amod*sstep(0, 0.02, T)*(1-T)**0.8
puff = (1.5+1.2*np.sin(2*TH+BID*1.7+4*zn))*np.sin(np.pi*T)**1.2
lip = lip + puff
lip -= 0.8*np.exp(-((1-T)/0.015)**2)            # small shadow groove under the lip

# ---------- carved strokes ----------
# style per band: (name, L range, width range, depth range, angle offset deg, angle jitter deg, fan deg)
STYLES = [
    ("long",    (35, 85), (1.3, 2.8), (0.9, 1.9),  12,  6, 18),
    ("long",    (30, 75), (1.3, 2.6), (0.9, 1.8), -18,  7, 10),
    ("mixed",   (5, 22),  (1.4, 3.0), (1.0, 2.0),  30, 22,  0),
    ("long",    (25, 65), (1.3, 2.8), (0.9, 1.8),   0,  8, 25),
]
DENS = [1.0, 1.0, 2.6, 1.1]
carve = np.zeros((NZ, NT))
area = 2*np.pi*np.trapezoid(prof(z), z)
ncand = int(area/(42*1.5)*3.2*max(DENS))
zw = prof(z); zw = zw/zw.sum()
flow = lambda t_, z_: np.radians(10*np.sin(2*t_+3*z_/H) + 6*np.sin(3*t_-5*z_/H+1))
t0 = time.time(); n_used = 0
for _ in range(ncand):
    jz = rng.choice(NZ, p=zw); iz = rng.integers(NT)
    b = BID[jz, iz]
    if rng.random() > DENS[b]/max(DENS):
        continue
    name, Lr, wr, Dr, aoff, ajit, fan = STYLES[b]
    L = rng.uniform(*Lr); wd = rng.uniform(*wr); D = rng.uniform(*Dr)
    if name == "mixed" and rng.random() < 0.35:          # some longer strokes inside stippled patch
        L = rng.uniform(25, 50); wd = rng.uniform(0.9, 1.6)
    tc, zc = th[iz], z[jz]; rc = RF[jz, iz]
    d = np.array([rc, -PITCH/(2*np.pi)]); d /= np.linalg.norm(d)
    ang = np.radians(aoff + rng.normal(0, ajit) + fan*(T[jz, iz]-0.5)) + flow(tc, zc)
    ca, sa = np.cos(ang), np.sin(ang)
    d = np.array([ca*d[0]-sa*d[1], sa*d[0]+ca*d[1]])
    kappa = rng.normal(0, 0.006)
    half = L/2 + 3
    hz = int(abs(d[1])*half/dz)+4; ht = int((abs(d[0])*half+3)/(rc*dth))+4
    js = np.arange(max(jz-hz, 0), min(jz+hz+1, NZ))
    ii = np.arange(iz-ht, iz+ht+1)
    iw = ii % NT; k = np.floor_divide(ii, NT)
    sub_r = RF[np.ix_(js, iw)]
    dx = (ii*dth - tc)[None, :]*sub_r
    dy = (z[js]-zc)[:, None]
    u = dx*d[0] + dy*d[1]; v = -dx*d[1] + dy*d[0]
    v = v - kappa*u*u
    along = np.clip(1-(2*u/L)**2, 0, 1)**0.6
    wv = np.where(v < 0, wd*0.6, wd*1.1)*(0.4+0.6*along)
    across = np.clip(1-(v/wv)**2, 0, 1)**1.3
    dep = D*along*across
    same = (BAND[np.ix_(js, iw)] + M*k[None, :]) == BAND[jz, iz]
    dep = np.where(same, dep, 0)
    blk = carve[np.ix_(js, iw)]
    np.maximum(blk, dep, out=blk)
    carve[np.ix_(js, iw)] = blk
    n_used += 1
print("strokes", n_used, "time", round(time.time()-t0, 1))

edge = sstep(1.5, 6, Z)*(1-sstep(H-6, H-1.5, Z))
disp = (lip - carve)*edge
R_out = RF + disp

# ---------- mesh ----------
X = R_out*np.cos(TH); Y = R_out*np.sin(TH)
sx = 170/(X.max()-X.min()); sy = 170/(Y.max()-Y.min())
cx = (X.max()+X.min())/2; cy = (Y.max()+Y.min())/2
outer = np.stack([(X-cx)*sx, (Y-cy)*sy, Z], -1).reshape(-1, 3)

ZB, NZI = 3.0, 170
zi = np.linspace(ZB, H, NZI)
THi, Zi = np.meshgrid(th, zi)
Ri = rform(THi, Zi) - 4.6
inner = np.stack([(Ri*np.cos(THi)-cx)*sx, (Ri*np.sin(THi)-cy)*sy, Zi], -1).reshape(-1, 3)

def grid_faces(nrow, off, flip=False):
    j, i = np.meshgrid(np.arange(nrow-1), np.arange(NT), indexing="ij")
    a = off + j*NT + i; b = off + j*NT + (i+1) % NT
    c = off + (j+1)*NT + (i+1) % NT; d = off + (j+1)*NT + i
    f = np.concatenate([np.stack([a, b, c], -1).reshape(-1, 3), np.stack([a, c, d], -1).reshape(-1, 3)])
    return f[:, ::-1] if flip else f

i = np.arange(NT); ip = (i+1) % NT
no, ni = len(outer), len(inner)
# hollow
cb, cf = no+ni, no+ni+1
ctr = np.array([[(0-cx)*sx, (0-cy)*sy, 0], [(0-cx)*sx, (0-cy)*sy, ZB]])
ot = (NZ-1)*NT; it = no+(NZI-1)*NT
F_h = np.concatenate([
    grid_faces(NZ, 0),
    grid_faces(NZI, no, flip=True),
    np.stack([np.full(NT, cb), ip, i], -1),                         # outer bottom
    np.stack([np.full(NT, cf), no+i, no+ip], -1),                   # inner floor
    np.stack([ot+i, ot+ip, it+ip], -1), np.stack([ot+i, it+ip, it+i], -1),  # rim
])
V_h = np.concatenate([outer, inner, ctr])
# solid (for spiral vase mode)
ctr2 = np.array([[(0-cx)*sx, (0-cy)*sy, 0], [(0-cx)*sx, (0-cy)*sy, H]])
F_s = np.concatenate([grid_faces(NZ, 0),
                      np.stack([np.full(NT, no), ip, i], -1),
                      np.stack([np.full(NT, no+1), ot+i, ot+ip], -1)])
V_s = np.concatenate([outer, ctr2])
np.savez_compressed(sys.argv[2] if len(sys.argv) > 2 else "vase.npz",
                    V_h=V_h, F_h=F_h, V_s=V_s, F_s=F_s, disp=disp)
print("extent", outer.min(0), outer.max(0))
