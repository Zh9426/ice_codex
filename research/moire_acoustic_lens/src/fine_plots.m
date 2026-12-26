function fine_plots(root,T)
% Draw equal-scale pressure sections. Plot geometry uses the last envelope as zero.
if nargin==0
 root=setup_lens;
 T=readtable(fullfile(root,'results','fine','summary.csv'),'TextType','string');
end
out=fullfile(root,'results','fine'); fig=fullfile(root,'figures');
ids=[2 3 4 5 8 11];
labels=["精确薄板" "摩尔薄板" "单片浮雕" "双片浮雕" "双片浮雕" "三片浮雕"];
f=canvas(1170,820); tl=tiledlayout(f,2,3,'TileSpacing','compact','Padding','compact');
lim=ceil(max(T.peakPa(ids))/1000);
for b=1:numel(ids)
 i=ids(b); r=T(i,:); tag=r.caseID;
 file=fullfile(out,tag+"_xz.csv");
 if nargin>0
  S=load(fullfile(root,'tmp','fine',tag,'field.mat'),'x','z','A');
  [~,iy]=min(abs(S.x-r.y)); XZ=squeeze(S.A(iy,:,:));
  writematrix([NaN S.z;S.x' round(double(XZ),1)],file)
 end
 cut=readmatrix(file,'NumHeaderLines',0);
 ax=nexttile; imagesc(ax,cut(1,2:end),cut(2:end,1),cut(2:end,2:end)/1000); axis xy; clim([0 lim]); hold on;
 plot(r.tz,r.tx,'wo','MarkerSize',9,'LineWidth',1.6);
 plot(r.z,r.x,'w+','MarkerSize',12,'LineWidth',2);
 xline(0,'k-','LineWidth',1.4); xline(-r.exitOffset,'--','Color',[.25 .4 .6],'LineWidth',1.4);
 if r.exitOffset>0
  patch([-r.exitOffset 0 0 -r.exitOffset],[-3 -3 3 3],[.5 .65 .78],'FaceAlpha',.2,'EdgeColor','none');
 end
 xlim([-4.6 23]);ylim([-4.1 4.1]);xlabel('出射面距离 Z / mm');ylabel('X / mm');
 title({sprintf('%s  ·  PPW %d',labels(b),r.ppw),sprintf('过峰 Y=%.2f mm，峰 %.2f kPa',r.y,r.peakPa/1000)},'FontSize',11);
end
cb=colorbar(ax); cb.Layout.Tile='east'; cb.Label.String='等效幅值 / kPa';
title(tl,{'6 mm 单阵元  |  4 MHz  |  三维全波计算的过峰截面','虚线为声源，Z=0 为出射面，浅蓝为装配区，○ 目标投影，+ 全域峰'},'FontSize',13);
exportgraphics(f,fullfile(fig,'fine_fields.png'),'Resolution',155);close(f)
f=canvas(1160,750); tl=tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
for b=1:4
 ax=nexttile; hold on
 switch b
  case 1
   ids=1:4; labels=["裸源" "精确薄板" "摩尔薄板" "单片浮雕"]; caption='轴线声压 · 同一源幅值';
  case 2
   ids=[5 9 10]; labels=["45°，0.222 mm" "45°，0.518 mm" "60°，0.222 mm"]; caption='双片转角和水隙 · PPW 5';
  case 3
   ids=5:8; labels="PPW "+string(T.ppw(ids)); caption='双片 45° · 出射面附近';
  case 4
   ids=5:8; labels="PPW "+string(T.ppw(ids)); caption='双片 45° · 深部';
 end
 for j=ids
  D=readtable(fullfile(out,T.caseID(j)+"_depth.csv"));
  if b==1, v=D.axisPa; else, v=D.planeMaxPa; end
  plot(D.exit_mm,v/1000,'LineWidth',1.5);
 end
 grid on; box on; xlabel('出射面距离 Z / mm');
 if b==1, ylabel('轴线幅值 / kPa'); else, ylabel('各深度平面最大幅值 / kPa'); end
 if b==3, xlim([0 1.8]); else
  xlim([0 22]);if b==4,xlim([5 22]);end
  xline(15,'k:','HandleVisibility','off');
  if b==2,xline(11.25,'k:','HandleVisibility','off');end
 end
 title(caption); legend(labels,'Location','best','FontSize',9)
end
title(tl,'6 mm  |  4 MHz  |  各曲线以末片出射面为零点，点线为名义目标深度','FontSize',14)
exportgraphics(f,fullfile(fig,'fine_profiles.png'),'Resolution',155);close(f)
end
function f=canvas(w,h)
f=figure('Visible','off','Color','w','Position',[20 20 w h],'DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei');
colormap(turbo)
end
