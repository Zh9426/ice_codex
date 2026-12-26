function [P,H,M]=plates(c,kind,a,X,Y)
% Each column of a physical stack is evaluated in its own local coordinates.
k=2*pi*c.MHz*1000/c.water; dk=k*(c.water/c.cl-1);
switch kind
 case "axial", ids=[1 2];
 case "lateral", ids=[3 4];
 case "four", ids=[1 2 3 5];
 case "three", ids=[1 6 5];
 otherwise, ids=0;
end
P=zeros([size(X) numel(ids)]); H=P; M=P;
for j=1:numel(ids)
 b=a(j); x=X*cosd(b)+Y*sind(b); y=Y*cosd(b)-X*sind(b);
 if j==2, x=x-c.ecc; end
 M(:,:,j)=hypot(x,y)<=c.D/2+1e-10;
 if c.pitch>0, x=round(x/c.pitch)*c.pitch; y=round(y/c.pitch)*c.pitch; end
 r=hypot(x,y); n=round(r.^2*k/(2*pi*c.f0)); u=n.*atan2(y,x);
 g=k*c.m/2*y; h=-k*(hypot(r,c.F)-c.F);
 switch ids(j)
  case 1, p=-u;
  case 2, p=u;
  case 3, p=g;
  case 4, p=h-g;
  case 5, p=-g;
  case 6, p=u+g;
  case 0
   switch kind
    case "bare", p=0*r;
    case "sphere"
     R=c.F*(1-c.water/c.cl); assert(R>c.D/2,'Spherical surface too small');
     p=dk*(R-sqrt(max(0,R^2-r.^2)));
    case "ideal", p=-k*(sqrt((X-a(1)).^2+(Y-a(2)).^2+a(3)^2)-norm(a));
    case "fixed", p=h;
    otherwise, error('Unknown plate');
   end
 end
 if isfinite(c.levels), p=round(p*c.levels/(2*pi))*2*pi/c.levels; end
 t=min(c.cap,mod(-p,2*pi)/abs(dk));
 if c.step>0, t=round(t/c.step)*c.step; end
 if j==2, t=t+x*tand(c.tilt); end
 H(:,:,j)=c.base+t; P(:,:,j)=p;
end
end
