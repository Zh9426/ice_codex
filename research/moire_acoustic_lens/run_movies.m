function run_movies
root=setup_lens; prev=pwd; cd(root); cleanup=onCleanup(@()cd(prev));
names=["axial" "lateral" "lateral" "paths" "mini"];
titles=["双片相对旋转" "对转偏转" "整体共转" "三片复合板 · 螺旋" "孔径对比"];
files=["depth" "tilt" "azimuth" "helix" "diameter"];
for h=1:5
 T=readtable("results/"+names(h)+".csv");
 switch h
  case 1, ids=1:3:height(T);
  case 2, ids=1:7;
  case 3, ids=8:20;
  case 4, ids=find(T.path==6)';
  case 5, ids=find(T.MHz==4 & string(T.kind)=="axial")';
 end
 lim=ceil(max(T.peakPa(ids))/1000);
 f=figure('Visible','off','Color','w','Position',[50 50 860 440],'DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei');colormap(turbo)
 file="animations/"+files(h)+".gif";
 for j=ids
  clf(f); d=load("tmp/"+names(h)+j+".mat"); S=d.S; r=T(j,:); x=S.x; z=S.z; t=[r.tx r.ty r.tz]; p=[r.x r.y r.z];
  subplot(1,2,1)
  if h==4
   plot3(T.tx(ids),T.ty(ids),T.tz(ids),'--','Color',[.35 .4 .5]);hold on
   v=ids(ids<=j); plot3(T.x(v),T.y(v),T.z(v),'o-','Color',[0 .4 .55]);plot3(p(1),p(2),p(3),'r+','MarkerSize',12);
   axis([-2 2 -2 2 6 12]); view(40,23);grid on; xlabel('X / mm');ylabel('Y / mm');zlabel('Z / mm');title('虚线目标 · 实线域峰');
  else
   panel(x,z,S.xz,t([1 3]),p([1 3]),'过峰 XZ · kPa',["X" "Z"],lim); colorbar
  end
  subplot(1,2,2); panel(x,x,S.xy,t(1:2),p(1:2),"峰面 Z = "+r.z+" mm",["X" "Y"],lim);colorbar;axis equal
  sgtitle(sprintf('%s   |   %.0f mm   |   板角 %.1f° / %.1f°   |   峰压 %.2f kPa\n4 MHz   源与薄板 Z=0 mm   ○ 目标投影   + 域峰',titles(h),r.D,r.a1,r.a2,r.peakPa/1000),'FontSize',13)
  im=print(f,'-RGBImage','-r95');
  [R,G,B]=ndgrid((0:5)/5,(0:6)/6,(0:5)/5); map=[R(:) G(:) B(:)];
  im=double(im)/255; ind=uint8(round(im(:,:,1)*5)+6*round(im(:,:,2)*6)+42*round(im(:,:,3)*5));
  if j==ids(1), imwrite(ind,map,file,'gif','LoopCount',Inf,'DelayTime',.4);
  else, imwrite(ind,map,file,'gif','WriteMode','append','DelayTime',.4); end
 end
 close(f); disp(file)
end
end
