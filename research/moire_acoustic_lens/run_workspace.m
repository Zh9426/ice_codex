function run_workspace
root=setup_lens; c=defaults;
L=readtable(fullfile(root,'results','axial.csv')); [zz,i]=unique(L.z);
[X,Y,Z]=ndgrid(-2:2,-2:2,7:11); t=[X(:) Y(:) Z(:)];
R=vecnorm(t,2,2); p=atan2d(t(:,2),t(:,1)); b=asind(hypot(t(:,1),t(:,2))./R/c.m);
d=interp1(zz,L.a2(i),R); a=num2cell([p-b-d p-b p+b],2);
n=height(t); T=study("workspace",repmat(c,1,n),repmat("three",1,n),a,t);
hit=T.error<=c.tol & ~T.clipped;
for th=[.8 .9 .95 .99]
 fprintf('threshold %.2f, positioned %d, isolated %d\n',th,nnz(hit),nnz(hit&T.outsidePa<th*T.targetPa));
end
% Same algebraic settings, different mechanical stacks.
k=["lateral" "four" "three" "four" "three"]; cs=repmat(c,1,5); cs(4).gap=.2;cs(5).gap=.2;
ang={[-15 15],[0 60 -15 15],[-75 -15 15],[0 60 -15 15],[-75 -15 15]};
g=c.m*sind(15); t=[15;repmat(11.25,4,1)]*[g 0 sqrt(1-g^2)];
study("stacks",cs,k,ang,t);
end
