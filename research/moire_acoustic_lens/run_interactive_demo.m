function run_interactive_demo
setup_lens; c=defaults;
f=figure('Name','三片复合相位板 · 离线 ASM','Color','w','Position',[50 50 1200 760]);
names=["第一片 / °","第二片 / °","第三片 / °","层间水隙 / mm","直径 / mm","频率 / MHz"];
v=[-45 0 0 0 6 4]; lo=[-180 -180 -180 0 2 2]; hi=[180 180 180 .6 10 8];
for j=1:6
 txt(j)=uicontrol(f,'Style','text','Position',[12 710-90*j 175 25],'BackgroundColor','w');
 slider(j)=uicontrol(f,'Style','slider','Position',[12 685-90*j 175 24],'Min',lo(j),'Max',hi(j),'Value',v(j),'Callback',@refresh);
end
for j=1:6
 ax(j)=axes(f,'Position',[.21+.26*mod(j-1,3) .58-.43*floor((j-1)/3) .205 .30]);
end
status=uicontrol(f,'Style','text','BackgroundColor','w','Position',[10 8 1180 65],'FontSize',11);
refresh
 function refresh(~,~)
  for b=1:6
   v(b)=slider(b).Value; txt(b).String=sprintf('%s  %.2f',names(b),v(b));
  end
  status.String='计算中…'; drawnow
  c.D=v(5); c.gap=v(4); c.MHz=v(6); c.dz=.4; c.dx=min(.1,.65/c.MHz);
  a=v(1:3); delta=mod(a(2)-a(1)+180,360)-180;
  F=180*c.f0/delta; g=c.m*sind((a(3)-a(2))/2); h=mean(a(2:3));
  t=F*[g*cosd(h) g*sind(h) sqrt(1-g^2)];
  if ~isfinite(F)||F<0, t=[NaN NaN NaN]; end
  [A,x,z,~,~,P]=field3(c,"three",a);
  [p,l]=max(A(:)); [iy,ix,iz]=ind2sub(size(A),l); r=[x(ix) x(iy) z(iz)];
  s=measure(A,x,z,c,[0 0 15]);
  for b=1:6, cla(ax(b),'reset'); colormap(ax(b),turbo); end
  for b=1:3
   imagesc(ax(b),x,x,angle(exp(1i*P(:,:,b))).*(hypot(x,x')<=c.D/2)); axis(ax(b),'xy'); clim(ax(b),[-pi pi]);
   title(ax(b),sprintf('第 %d 片 / rad',b)); xlabel(ax(b),'X / mm'); ylabel(ax(b),'Y / mm');
  end
  if ~isfield(f.UserData,'phase')
   f.UserData=struct('phase',axes(f,'Position',[.04 .13 .105 .15]));
  end
  imagesc(f.UserData.phase,x,x,angle(exp(1i*sum(P,3))).*(hypot(x,x')<=c.D/2)); axis(f.UserData.phase,'xy'); title(f.UserData.phase,'零隙合相 / rad');
  axes(ax(4)); panel(x,z,squeeze(A(iy,:,:))',t([1 3]),r([1 3]),'过峰 XZ',["X" "Z"],p/1000);
  axes(ax(5)); panel(x,z,squeeze(A(:,ix,:))',t(2:3),r(2:3),'过峰 YZ',["Y" "Z"],p/1000);
  axes(ax(6)); panel(x,x,A(:,:,iz),t(1:2),r(1:2),'过峰 XY',["X" "Y"],p/1000);
  status.String=sprintf('○ 近轴指令投影   + 域峰 (%.2f, %.2f, %.2f) mm    %.2f kPa   宽 XYZ %.2f / %.2f / %.2f mm\n零隙名义焦距 %.2f mm    实算 θ %.2f°   φ %.2f°    出射面 Z=0，声源 Z=%.2f mm',r,p/1000,s(15:17),F,s(29:30),-2*c.gap);
 end
end
