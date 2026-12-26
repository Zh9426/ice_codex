function run_summary
root=setup_lens; prev=pwd; cd(root); cleanup=onCleanup(@()cd(prev));
T=readtable('results/paths.csv'); W=readtable('results/workspace.csv');
P=readmatrix('results/sensitivity.csv'); J=P(2:4,:); disp(svd(J)); disp(rank(J));
fprintf('max step for 0.1 mm (linear bound): %.5f degrees\n',.2/sum(vecnorm(J)));
q=[];
for i=1:9
 if i<9, S=T(T.path==i,:); else, S=W; end
 ratio=S.outsidePa./S.targetPa;
 hit=S.error<=.5 & ~S.clipped;
 q=[q;i height(S) nnz(hit) mean(S.error) max(S.error) min(S.peakPa) max(S.peakPa) min(ratio) max(ratio) sum(hit & ratio<[.8 .9 .95 .99],1)]; %#ok<AGROW>
end
writetable(array2table(q,'VariableNames',split("id n hits meanError maxError minPa maxPa minRatio maxRatio iso80 iso90 iso95 iso99")),'results/path_summary.csv');
f=figure('Visible','off','Position',[20 20 1080 900],'Color','w','DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei');
tiledlayout(3,3,'TileSpacing','compact'); names=["沿 Z" "沿 X" "沿 Y" "定深圆" "定深方框" "螺旋" "立方体边框" "定距圆弧"];
for j=1:8
 S=T(T.path==j,:); nexttile
 plot3(S.tx,S.ty,S.tz,'--','Color',[.15 .16 .22],'LineWidth',1.4);hold on;
 plot3(S.x,S.y,S.z,'-','Color',[.2 .5 .65]);scatter3(S.x,S.y,S.z,24,S.peakPa/1000,'filled');clim([8 14]);
 grid on;view(38,24);title(names(j));xlabel('X / mm');ylabel('Y / mm');zlabel('Z / mm');
end
nexttile; scatter3(W.tx,W.ty,W.tz,32,W.outsidePa./W.targetPa,'filled');colorbar
xlabel('X / mm');ylabel('Y / mm');zlabel('Z / mm');title('区外最大值 / 目标声压');view(38,24)
sgtitle('虚线为目标，彩点为实算域峰（8–14 kPa）  |  声源与薄板 Z=0 mm')
exportgraphics(f,'figures/paths.png','Resolution',145); close(f)
f=figure('Visible','off','Position',[20 20 1100 660],'Color','w','DefaultAxesFontName','Microsoft YaHei','DefaultTextFontName','Microsoft YaHei');
tiledlayout(2,3,'TileSpacing','compact'); M=readtable('results/mini.csv');
for j=1:3
 nexttile; hold on
 for freq=[2 4 6 8]
  S=M(string(M.kind)=="axial"&M.MHz==freq,:); y=[S.z S.targetPa/1000 S.wz]; plot(S.D,y(:,j),'o-');
 end
 if j==1, legend('2 MHz','4 MHz','6 MHz','8 MHz','Location','southeast'); yline(15,'--','HandleVisibility','off'); end
 grid on; xlabel('直径 / mm'); labs=["峰深 / mm" "目标声压 / kPa" "轴向宽 / mm"];ylabel(labs(j))
end
for k=["fixed" "axial"]
 S=readtable("results/kw_"+k+".csv"); nexttile
 plot(S.z_mm,S.ASM_Pa/1000,'-','LineWidth',1.5);hold on;plot(S.z_mm(1:4:end),S.kWave_Pa(1:4:end)/1000,'o');xline(5,'--'); grid on;legend('ASM','k-Wave');xlabel('Z / mm');ylabel('轴线声压 / kPa');
 if k=="fixed",title('理想聚焦板');else,title('理想摩尔双片');end
end
nexttile; S=readtable('results/relief.csv'); plot(S.exit_mm,S.kwPa/1000);grid on;xline(5,'--');xlabel('出射面距离 / mm');ylabel('轴线声压 / kPa');title('双片浮雕 · 源在 −2.812 mm')
sgtitle('上排设计 15 mm，下排设计 5 mm  |  薄板与源重合，末片出射面为零点')
exportgraphics(f,'figures/scale.png','Resolution',145); close(f)
end
