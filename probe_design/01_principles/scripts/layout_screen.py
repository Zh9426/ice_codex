"""Synthetic aperture screen. Units mm, MHz, us. Python 3 + numpy + Pillow."""
from pathlib import Path
import csv
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
PITCH, WIDTH, C = .30, .25, 1.5
NAMES = ["1B", "2B", "1A", "2A", "2A_y2", "2B_flat", "2B_v8", "2B_v15",
         "2A_pair", "2A_pair_y2"]
# All cases use the same velocity-squared surface integral.
def sources(nx, ny, q, tiled):
    def axis(n):
        span = (n-1)*PITCH+WIDTH
        if tiled:
            return (((np.arange(n)-(n-1)/2)*PITCH)[:, None]
                    + WIDTH*((np.arange(q)+.5)/q-.5)).ravel()
        return span*((np.arange(n*q)+.5)/(n*q)-.5)
    x, y = (a.ravel() for a in np.meshgrid(axis(nx), axis(ny)))
    area = nx*ny*WIDTH**2 if tiled else ((nx-1)*PITCH+WIDTH)*((ny-1)*PITCH+WIDTH)
    return x, y, np.sqrt(area)/len(x)

def field(nx, ny, f, depth, q, xyz):
    k = 2*np.pi*f/C
    result = np.empty((len(xyz), len(NAMES)))
    for tiled, cols in [(False, [0, 2]), (True, [1, 3, 4, 5, 6, 7, 8, 9])]:
        x, y, w = sources(nx, ny, q, tiled)
        def phase(a,b,z):
            return k*(np.sqrt(a*a+b*b+z*z)-z)
        # Fixed lens designed at 15 mm. Virtual source 4 mm behind the matrix.
        if tiled:
            a, b, _ = sources(nx, ny, 1, True)
            def expand(v):
                return v.reshape(ny,nx).repeat(q,0).repeat(q,1).ravel()
            pair = expand(b.reshape(ny//2,2,nx).mean(1).repeat(2,0))
            a, b = expand(a), expand(b)
            ph = [phase(a,b,4), -phase(a,b,depth), -phase(a,b-2,depth),
                  np.zeros_like(x),phase(a,b,8),phase(a,b,15),
                  -phase(a,pair,depth),-phase(a,pair-2,depth)]
        else:
            ph = [np.zeros_like(x), -phase(x,y,15)]
        src = w*np.exp(1j*np.array(ph))
        for i in range(0,len(xyz),128):
            u,v,z = xyz[i:i+128].T[:,:,None]
            r = np.sqrt((x-u)**2+(y-v)**2+z*z)
            g = np.exp(1j*k*r)/r
            result[i:i+128,cols] = abs(np.einsum("ij,kj->ik",g,src))
    return result

def width(line, step):
    mid = len(line)//2
    a = line[mid:]/line[mid]
    threshold = 10**(-6/20)
    below = np.flatnonzero(a < threshold)
    if not len(below):
        return "truncated"
    i = below[0]
    return round(2*step*(i-1+(a[i-1]-threshold)/(a[i-1]-a[i])),3)

def run(nx,ny,f,d,q=4):
    grid = np.arange(-25,26)*.2
    x,y = np.meshgrid(grid,grid)
    axis = np.arange(10,251)*.1
    plane = np.c_[x.ravel(),y.ravel(),np.full(x.size,d)]
    ray = np.c_[axis*0,axis*0,axis]
    p = field(nx,ny,f,d,q,np.vstack([plane,ray]))
    maps = p[:x.size].reshape(51,51,-1)
    ref = maps[25,25,0]
    rows = []
    for j,name in enumerate(NAMES):
        m = maps[:,:,j]
        roi = m[15:36,15:36]
        zline = p[x.size:,j]
        off = name.endswith("_y2")
        iy,ix = np.unravel_index(m.argmax(),m.shape)
        rows.append([f"{nx}x{ny}",f,d,name,q,round(m[35 if off else 25,25]/ref,4),
                     round(100*roi.std()/roi.mean(),2),round(roi.min()/ref,4),
                     round(roi.max()/ref,4),round(grid[ix],2),round(grid[iy],2),
                     "" if off else width(m[25,:],.2),"" if off else width(m[:,25],.2),
                     "" if off else round(axis[zline.argmax()],2),
                     "" if off else round(m[25,25]/zline.max(),4)])
    return rows,maps/ref

def chart(maps):
    im=Image.new("RGB",(1280,470),"#f5f8fa")
    draw=ImageDraw.Draw(im)
    def label(x,y,t,size):
        draw.text((x,y),t,font=ImageFont.truetype("msyh.ttc",size),fill="#122f46")
    label(25,12,"四种振源方案  /  目标平面相对声压幅值",30)
    label(25,61,"synthetic    12×8 对照    2.5 MHz    窗前 15 mm    每图 10×10 mm    白框为中央 4×4 mm",20)
    lut=np.array([[14,26,59],[30,83,126],[23,156,159],[152,213,138],[255,210,74],[228,73,38]])
    def colors(a):
        return np.stack([np.interp(a,np.linspace(0,1.25,6),c) for c in lut.T],-1).astype("uint8")
    for i,title in enumerate(["①B  平面单元","②B  发散（虚源 8 mm）","①A  单元定焦","②A  矩阵聚焦"]):
        x=25+i*290
        label(x,99,title,22)
        col = [0,6,2,3][i]
        im.paste(Image.fromarray(colors(maps[::-1,:,col])).resize((255,255),Image.Resampling.NEAREST),(x,142))
        draw.rectangle((x+77,219,x+177,319),outline="white",width=2)
    im.paste(Image.fromarray(colors(np.linspace(1.25,0,255)[:,None])).resize((18,255)),(1174,142))
    for i in range(6):
        label(1200,130+51*i,f"{1.25-i*.25:.2f}",16)
    label(25,416,"横向为导管长轴 x，纵向为声窗短轴 y。共用色标，①B 中心为 1。图示为单个截面，不能判定轴向焦点。",19)
    im.save(ROOT/"figures/layout_screen.png")

if __name__ == "__main__":
    rows=[]
    for nx,ny in [(12,8),(16,6)]:
        for f,d in [(2.5,10),(2.5,15),(2.5,20),(5,15)]:
            data,maps=run(nx,ny,f,d)
            rows.extend(data)
            if (nx,f,d)==(12,2.5,15):
                chart(maps)
                fine,hi=run(nx,ny,f,d,8)
                print("Max absolute change in relative plane amplitudes",np.max(abs(maps-hi)))
                rows.extend(fine)
    with (OUT/"layout_screen.csv").open("w",newline="",encoding="utf-8") as fp:
        writer=csv.writer(fp,lineterminator="\n")
        writer.writerow("layout,MHz,depth_mm,case,q,target_rel,roi_CV_pct,roi_min_rel,roi_max_rel,peak_x_mm,peak_y_mm,width_x_mm,width_y_mm,axis_peak_z_mm,center_over_axis_peak".split(","))
        writer.writerows(rows)
