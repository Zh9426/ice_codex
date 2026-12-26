function run_figures
root=setup_lens; prev=pwd; cd(root); cleanup=onCleanup(@()cd(prev));
B=readtable('results/baseline.csv'); A=readtable('results/axial.csv'); L=readtable('results/lateral.csv');
j=find(A.a2==45); S=getS("axial",j); x=S.x;
f=canvas(1100,690); tiledlayout(2,3,'Padding','compact','TileSpacing','compact')
M=hypot(x,x')<=3;
for i=1:4
 nexttile
 if i<=3
  q=cat(3,S.P,sum(S.P,3)); q=angle(exp(1i*q(:,:,i))); lim=[-pi pi];
  names=["板一相位 / rad" "板二相位 / rad" "零隙合相 / rad"]; titleText=names(i);
 else
  q=S.H(:,:,1); lim=[.2 1.15]; titleText="板一厚度 / mm";
 end
 imagesc(x,x,q,'AlphaData',double(M)); axis xy equal; xlim([-3.2 3.2]); ylim([-3.2 3.2]); clim(lim); colorbar
 title(titleText); xlabel('X / mm'); ylabel('Y / mm');
end
for n=[2 3]
 nexttile; hold on; t=linspace(0,2*pi);
 [X,Y,Z]=cylinder(3,120); surf(X,Y,Z*.5-.5,'EdgeColor','none','FaceColor',[.2 .45 .65]);
 fill3(3*cos(t),3*sin(t),0*t,[.3 .57 .78],'EdgeColor','none'); [X,Y]=meshgrid(x); c=defaults; [~,H]=plates(c,"three",[-45 0 0],X,Y);
 if n==2, H=S.H; end
 for i=1:n
  h=H(:,:,i); h(~M)=NaN; surf(X,Y,2*i+h,h,'EdgeColor','none');
 end
 plot3([0 0],[0 0],[-1 2*n+2],'k--'); plot3(3*cos(t),3*sin(t),2*n+1.4+0*t,'k');
 quiver3(3,0,2*n+1.4,0,1,0,'k','LineWidth',2,'MaxHeadSize',1);
 view(38,18); axis equal; xlabel('X / mm'); ylabel('Y / mm'); zlabel('Z / mm'); title(sprintf('圆活塞与 %d 片板 · 分解示意',n));
end
sgtitle('4 MHz  |  直径 6 mm  |  相对转角 45°  |  分解间距仅示意'); publishFig(f,'structure')
f=canvas(1190,980); tiledlayout(4,4,'TileSpacing','compact','Padding','compact')
names=["裸活塞" "球面" "精确相位" "摩尔双片"];
for i=1:4
 if i<4, S=getS("baseline",i); r=B(i,:); else, S=getS("axial",j); r=A(j,:); end
 p=[r.x r.y r.z]; t=[0 0 15]; z=S.z;
 nexttile; panel(x,z,S.xz,t([1 3]),p([1 3]),names(i)+" · XZ",["X" "Z"],10)
 nexttile; panel(x,z,S.yz,t(2:3),p(2:3),"YZ",["Y" "Z"],10)
 nexttile; panel(x,x,S.xy,t(1:2),p(1:2),"XY  Z="+r.z+" mm",["X" "Y"],10); colorbar
 nexttile; xx=x(1:2:end); v=isosurface(xx,xx,z,S.iso,5000);
 if ~isempty(v.vertices), patch(v,'FaceColor',[.08 .54 .63],'EdgeColor','none','FaceAlpha',.65); end
 hold on; plot3(0,0,15,'ko',0,0,r.z,'r+'); view(38,21); grid on; axis([-5 5 -5 5 0 32]); title('5 kPa 等压面'); xlabel('X / mm');ylabel('Y / mm');zlabel('Z / mm');
end
sgtitle('声压幅值 0–10 kPa   |   ○ 参考目标投影   + 域峰   |   源、薄板及出射面 Z=0 mm')
publishFig(f,'fields')
f=canvas(1080,790); tiledlayout(3,3,'TileSpacing','compact');
for i=1:2
 nexttile; hold on
 for h=1:4
  if h==4, S=getS("axial",j); else, S=getS("baseline",h); end
  if i==1, plot(S.z,S.axis/1000); xlabel('Z / mm'); else, plot(x,S.xy(121,:)/1000); xlabel('X / mm'); xlim([-4 4]); end
 end
 if i==1, xline(15,'--'); legend(names,'Location','best','FontSize',8); end
 ylabel('声压 / kPa'); if i==2,title('各自峰面横截线');else,title('轴线 · 虚线为设计位置');end;grid on
end
nexttile;plot(A.a2,[A.tz A.z]); legend('设计','域峰'); ylabel('Z / mm');xlabel('相对转角 / °');grid on
vals={A.peakPa/1000,A.wx,A.wz,A.sideDB}; labs=["峰压 / kPa" "X 宽 / mm" "Z 长 / mm" "次峰 / dB"];
for i=1:4, nexttile; plot(A.a2,vals{i}); ylabel(labs(i)); xlabel('相对转角 / °');grid on;end
nexttile;plot(atan2d(L.tx(1:7),L.tz(1:7)),[L.R(1:7) L.z(1:7)],'o-');legend('距离','深度');xlabel('指令偏转 / °');ylabel('位置 / mm'); grid on
nexttile;plot3(L.x(8:end),L.y(8:end),L.z(8:end),'o-'); grid on; xlabel('X / mm');ylabel('Y / mm');zlabel('Z / mm');title('整组共转 · 域峰')
sgtitle('6 mm  |  4 MHz  |  声源与薄板 Z=0 mm  |  超出窗口的宽度留空')
publishFig(f,'scans')
end
function S=getS(name,j)
d=load("tmp/"+name+j+".mat"); S=d.S;
end
function f=canvas(w,h)
f=figure('Visible','off','Color','w','Position',[20 20 w h],'DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei','DefaultLineLineWidth',1.45);colormap(turbo);
end
function publishFig(f,name)
exportgraphics(f,"figures/"+name+".png",'Resolution',145); close(f)
end
