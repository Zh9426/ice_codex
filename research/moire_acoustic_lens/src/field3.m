function [A,x,z,U,power,P,H]=field3(c,kind,a)
% Spatially sampled Weyl propagator. U is equivalent normal velocity.
persistent cache key
d=c.dx; L=round(c.W/d); N=32*ceil((2*(L+ceil((c.D/2+abs(c.ecc))/d)+2)+c.pad)/32);
ix=N/2+1+(-L:L); x=(-L:L)*d; z=c.dz:c.dz:c.Z;
q=(-N/2:N/2-1)*d; [X,Y]=meshgrid(q); r2=X.^2+Y.^2;
k=2*pi*c.MHz*1000/c.water; Z=c.water*c.rho;
[P,H,M]=plates(c,kind,a,X,Y);
U=c.v*double(r2<=(c.D/2)^2+1e-10);
for j=1:size(P,3)
 if j>1 && c.gap>0
  kt2=ifftshift(r2)*(2*pi/(N*d*d))^2;
  U=ifft2(fft2(U).*exp(1i*c.gap*sqrt(complex(k^2-kt2))));
 end
 T=exp(1i*P(:,:,j));
 if c.solid
  Zl=c.cl*c.rl; t=H(:,:,j);
  T=4*Z*Zl/(Z+Zl)^2*10.^(-c.atten*c.MHz*t/200).*exp(1i*k*(c.water/c.cl-1)*t);
 end
 U=U.*M(:,:,j).*T;
end
% Integral of Re(p v*)/2 at z=0. Real part of -i exp(ikr)/r is regular.
B=fft2(single(U)); s=sqrt(r2); G=sin(k*s)./s; G(s==0)=k;
pr=ifft2(B.*fft2(ifftshift(G)))*(Z*k*d^2/(2*pi));
power=.5*d^2*1e-6*real(sum(conj(U).*pr,'all'));
id=[N d k Z c.dz c.Z];
keep=N^2*numel(z)<7e7;
if ~isequal(id,key)
 cache=[]; key=[];
 if keep, cache=complex(zeros(N,N,numel(z),'single')); end
end
A=zeros(numel(x),numel(x),numel(z),'single');
for l=1:numel(z)
 if isempty(key)
  R=sqrt(r2+z(l)^2);
  K=fft2(single(ifftshift((-1i*Z*k*d^2/(2*pi))*exp(1i*k*R)./R)));
  if keep, cache(:,:,l)=K; end
 else
  K=cache(:,:,l);
 end
 v=ifft2(B.*K); A(:,:,l)=abs(v(ix,ix));
end
if keep, key=id; end
U=U(ix,ix); P=P(ix,ix,:); H=H(ix,ix,:);
end
