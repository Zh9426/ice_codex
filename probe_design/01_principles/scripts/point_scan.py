"""Synthetic on-axis localization check. Each single-element F is a separate lens."""
import csv
import numpy as np
from layout_screen import C, OUT, sources


def profile(f, focus, tiled, q):
    k = 2*np.pi*f/C
    x,y,w = sources(12,8,q,tiled)
    a,b,_ = sources(12,8,1 if tiled else q,tiled)
    shift = np.sqrt(a*a+b*b+focus**2)-focus
    if tiled:
        shift = shift.reshape(8,12).repeat(q,0).repeat(q,1).ravel()
    src = w*np.exp(-1j*k*shift)
    def pressure(u,v,z):
        u,v,z = np.broadcast_arrays(u,v,z)
        out = []
        for i in range(0,len(z),64):
            xx,yy,zz = (t[i:i+64,None] for t in (u,v,z))
            r = np.sqrt((x-xx)**2+(y-yy)**2+zz**2)
            out.extend(abs((src*np.exp(1j*k*r)/r).sum(axis=1)))
        return np.array(out)
    def span(t,p,index):
        low = p < p[index]*10**(-6/20)
        left = np.flatnonzero(low[:index])
        right = np.flatnonzero(low[index+1:])
        if not len(left) or not len(right):
            return "truncated"
        i,j = left[-1],index+1+right[0]
        def crossing(a,b):
            return t[a]+(t[b]-t[a])*(p[index]*10**(-6/20)-p[a])/(p[b]-p[a])
        return round(crossing(j,j-1)-crossing(i,i+1),3)
    z = np.arange(40,1001)/40
    p = pressure(0,0,z)
    i = p.argmax()
    t = np.arange(-250,251)/50
    px,py = pressure(t,0,z[i]),pressure(0,t,z[i])
    return [f,focus,"2A" if tiled else "1A",q,z[i],round(p[np.argmin(abs(z-focus))]/p[i],4),
            span(t,px,250),span(t,py,250),span(z,p,i),
            round(pressure(0,0,np.array([focus-.5]))[0]/p[np.argmin(abs(z-focus))],4)]


if __name__ == "__main__":
    with (OUT/"point_scan.csv").open("w",newline="",encoding="utf-8") as fp:
        writer=csv.writer(fp,lineterminator="\n")
        writer.writerow("MHz,design_mm,case,q,axis_peak_mm,target_over_peak,width_x_mm,width_y_mm,width_z_mm,proximal_0.5_over_target".split(","))
        for f in [2.5,5]:
            for d in [3,5,10,15]:
                for tiled in [False,True]:
                    for q in [4,8]:
                        writer.writerow(profile(f,d,tiled,q))
