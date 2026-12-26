function T=run_3d_steering
root=setup_lens; c=defaults;
f=fullfile(root,'results','axial.csv');
if ~isfile(f), run_axial_moire; end
L=readtable(f); [zz,i]=unique(L.z);
u=linspace(0,1,17)'; h=2*pi*u; s=0*u; v=2*u-1;
paths={ [s s 9+2*v], [2*v s s+9], [s 2*v s+9], [2*cos(h) 2*sin(h) s+9],...
 [interp1(0:4,[-1 1 1 -1 -1],4*u) interp1(0:4,[-1 -1 1 1 -1],4*u) s+9],...
 [1.5*cos(2*h) 1.5*sin(2*h) 7+4*u],...
 [-1 -1 8;1 -1 8;1 1 8;-1 1 8;-1 -1 8;-1 -1 10;1 -1 10;1 -1 8;1 -1 10;1 1 10;1 1 8;1 1 10;-1 1 10;-1 1 8;-1 1 10;-1 -1 10],...
 [9*sin(.3*v) s 9*cos(.3*v)]};
paths{7}=interp1(0:15,paths{7},(0:.5:15)');
xyz=vertcat(paths{:}); id=repelem((1:numel(paths))',cellfun(@height,paths)');
[T,ang]=track(xyz,c,zz,L.a2(i),id,root);
% Local sensitivity at a nonsingular steering setting.
a=ang{2*17-1}; da=3; J=zeros(3);
for j=1:3
 e=zeros(1,3); e(j)=da;
 for sign=[1 -1]
  [A,x,z]=field3(c,"three",a+sign*e);
  [~,idx]=max(A(:)); [y0,x0,z0]=ind2sub(size(A),idx);
  J(:,j)=J(:,j)+sign*[x(x0);x(y0);z(z0)]/(2*da);
 end
end
writematrix([a;J],fullfile(root,'results','sensitivity.csv'));
end
function [T,ang]=track(xyz,c,zz,delta,id,root)
R=vecnorm(xyz,2,2); g=hypot(xyz(:,1),xyz(:,2))./R;
assert(all(g<=c.m & R>=min(zz)&R<=max(zz)));
b=asind(g/c.m); p=atan2d(xyz(:,2),xyz(:,1));
for j=unique(id)'
 I=find(id==j);
 if j==2 || j==3 || j==8
  p(I)=90*(j==3); b(I)=b(I).*sign(sum(xyz(I,1:2),2));
 else
  p(I)=rad2deg(unwrap(deg2rad(p(I))));
 end
end
d=interp1(zz,delta,R); ang=num2cell([p-b-d p-b p+b],2);
T=study("paths",repmat(c,1,height(xyz)),repmat("three",1,height(xyz)),ang,xyz);
T.path=id; T.nominalR=180*c.f0./d;
t=xyz.*(T.nominalR./R); T.modelX=t(:,1); T.modelY=t(:,2); T.modelZ=t(:,3);
T.hit=T.error<=c.tol & ~T.clipped;
writetable(T,fullfile(root,'results','paths.csv'));
end
