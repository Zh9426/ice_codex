"""Synthetic phase-only bound for the same 96 cells, not a physical ring array."""
import csv
import numpy as np
from layout_screen import C, OUT, sources


def transfer(q, y0, z, f):
    x,y,w = sources(12,8,q,True)
    r = np.sqrt(x*x+(y-y0)**2+z*z)
    return (w*np.exp(2j*np.pi*f*r/C)/r).reshape(8,q,12,q).sum((1,3)).ravel()


def compare(q):
    x,y,_ = sources(12,8,1,True)
    r = np.hypot(x,y)
    groups = {f"radial{n}":np.minimum((n*r/r.max()).astype(int),n-1)
              for n in (4,8)}
    groups["independent"] = np.arange(96)
    for f in (2.5,5):
        for z in (3,5,10,20):
            for y0 in (0,1):
                target = transfer(q,y0,z,f)
                mirror = transfer(q,-y0,z,f)
                ref = abs(target).sum()
                for label,ids in groups.items():
                    h = np.zeros(ids.max()+1,complex)
                    np.add.at(h,ids,target)
                    drive = np.exp(-1j*np.angle(h[ids]))
                    p,m = abs(target@drive)/ref,abs(mirror@drive)/ref
                    assert p <= 1+1e-12
                    if label.startswith("radial"):
                        assert abs(p-m)<1e-12
                    yield [q,f,z,y0,label,len(np.unique(ids)),round(p,6),round(m,6)]


if __name__ == "__main__":
    a,b = list(compare(4)),list(compare(8))
    print("max change",max(abs(x[i]-y[i]) for x,y in zip(a,b) for i in [-1,-2]))
    with (OUT/"radial_groups.csv").open("w",newline="",encoding="utf-8") as fp:
        writer=csv.writer(fp,lineterminator="\n")
        writer.writerow("q,MHz,z_mm,y_mm,mode,groups,target_rel,mirror_rel".split(","))
        writer.writerows(a+b)
