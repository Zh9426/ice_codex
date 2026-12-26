function check_lens
root=setup_lens; c=defaults; [X,Y]=meshgrid(-3:.05:3);
[P,H,M]=plates(c,"axial",[0 45],X,Y);
k=2*pi*c.MHz*1000/c.water; dk=k*(c.water/c.cl-1);
assert(max(abs(exp(1i*P)-exp(1i*dk*(H-c.base))),[],'all')<1e-10)
for kind=["axial","lateral","three"]
 p=plates(c,kind,[0 45 90],X,Y);
 q=plates(c,kind,[360 405 450],X,Y);
 assert(max(abs(exp(1i*p)-exp(1i*q)),[],'all')<1e-9)
 q=plates(c,kind,[90 135 180],X,Y);
 assert(max(abs(exp(1i*rot90(p,-1))-exp(1i*q)),[],'all')<1e-9)
end
m=round((X.^2+Y.^2)*k/(2*pi*c.f0));
assert(max(abs(exp(1i*sum(P,3))-exp(-1i*m*pi/4)),[],'all')<1e-9)
[A,x,z]=field3(c,"bare",0);
ref=2*c.v*c.rho*c.water*abs(sin(k*(hypot(z,c.D/2)-z)/2));
a=double(squeeze(A(121,121,:)))';
assert(norm(a-ref)/norm(ref)<.04)
[A,~,~]=field3(c,"fixed",0);
assert(A(121,121,60)>4*c.v*c.rho*c.water)
[A,~,~]=field3(c,"lateral",[-15 15]);
[~,i]=max(A(:)); [~,ix,~]=ind2sub(size(A),i); assert(x(ix)>1);
disp('periodicity, rigid rotation, sign, thickness, piston and steering OK');
end
