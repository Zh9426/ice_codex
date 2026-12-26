function s=measure(A,x,z,c,t)
% Full sampled box, no target-window substitution.
n=numel(x); o=(n+1)/2; dz=c.dz; d=c.dx;
[p,l]=max(A(:)); p=double(p); [iy,ix,iz]=ind2sub(size(A),l);
g=[x(ix) x(iy) z(iz)]; [ax,ia]=max(A(o,o,:));
cut=p*10^(-6/20); B=A>=cut;
% Six-connected flood fill.
Q=zeros(nnz(B),1); Q(1)=l; B(l)=false; tail=1; head=1;
while head<=tail
 h=Q(head); head=head+1;
 a=mod(h-1,n); b=mod(floor((h-1)/n),n);
 js=[h-1 h+1 h-n h+n h-n*n h+n*n];
 js=js([a>0 a<n-1 b>0 b<n-1 h>n*n h<=numel(A)-n*n]);
 js=js(B(js)); B(js)=false; Q(tail+(1:numel(js)))=js; tail=tail+numel(js);
end
Q=Q(1:tail); [I,J,K]=ind2sub(size(A),Q);
clip=any(I==1|I==n|J==1|J==n|K==1|K==numel(z));
w=[width6(A(iy,:,iz),ix,d,cut),width6(A(:,ix,iz),iy,d,cut),width6(A(iy,ix,:),iz,dz,cut)];
% Peak outside main component among interior local maxima (26 neighbours).
B=false(size(A)); V=A(2:end-1,2:end-1,2:end-1);
B(2:end-1,2:end-1,2:end-1)=V>=A(1:end-2,2:end-1,2:end-1)&V>=A(3:end,2:end-1,2:end-1)&...
 V>=A(2:end-1,1:end-2,2:end-1)&V>=A(2:end-1,3:end,2:end-1)&V>=A(2:end-1,2:end-1,1:end-2)&V>=A(2:end-1,2:end-1,3:end);
j=find(B);
for u=-1:1
 for v=-1:1
  for h=-1:1
   j=j(A(j)>=A(j+u+v*n+h*n*n));
  end
 end
end
B(Q)=false; sl=max([0;double(A(j(B(j))))]);
[i1,i2,i3]=ind2sub(size(A),j);
dist=sqrt((x(i2)-t(1)).^2+(x(i1)-t(2)).^2+(z(i3)-t(3)).^2);
jj=j(dist<=2); local=nan(1,4);
if ~isempty(jj)
 [pl,r]=max(A(jj)); [a,b,h]=ind2sub(size(A),jj(r)); local=[x(b) x(a) z(h) double(pl)];
end
inside=((x-t(1)).^2+(x'-t(2)).^2+reshape((z-t(3)).^2,1,1,[]))<=c.tol^2;
out=double(max(A(~inside))); E=sum(A(inside).^2,'double')/sum(A(:).^2,'double');
% Direct evaluation of target reference on same source samples.
[X,Y]=meshgrid(x); R=sqrt((X-t(1)).^2+(Y-t(2)).^2+t(3)^2);
R=R(hypot(X,Y)<=c.D/2+1e-10); k=2*pi*c.MHz*1000/c.water;
scale=c.rho*c.water*c.v*k*d^2/(2*pi);
ideal=scale*sum(1./R); bare=scale*abs(sum(exp(1i*k*R)./R));
pt=interpn(x,x,z,A,t(2),t(1),t(3),'linear',NaN);
s=[t g norm(g-t) p z(ia) double(ax) local w tail*d^2*dz clip 20*log10(sl/p) out E ...
 double(pt) bare ideal double(pt)/bare double(pt)/ideal norm(g) atan2d(norm(g(1:2)),g(3)) ...
 mod(atan2d(g(2),g(1)),360) norm(g+[0 0 c.gap]) p/ideal];
end
function w=width6(a,i,d,h)
a=double(a(:)); l=find(a(1:i)<h,1,'last'); r=i+find(a(i+1:end)<h,1);
w=NaN;
if ~isempty(l)&&~isempty(r)
 w=d*(r-l-(h-a(l))/(a(l+1)-a(l))-(h-a(r))/(a(r-1)-a(r)));
end
end
