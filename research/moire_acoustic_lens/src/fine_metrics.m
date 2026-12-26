function T=fine_metrics(tags)
root=setup_lens; out=fullfile(root,'results','fine');
T=table;
for tag=tags
 folder=fullfile(root,'tmp','fine',tag);
 S=load(fullfile(folder,'field.mat'));
 c=defaults; c.dx=S.d; c.dz=S.d; c.gap=(S.e-S.j)*S.d;
 target=[0 0 c.F];
 if tag=="three5", target=[2 0 9]; elseif tag=="near5", target=[0 0 11.25]; end
 v=measure(S.A,S.x,S.z,c,target);
 a=S.a; a(end+1:3)=NaN;
 if S.kind=="fixed" || S.kind=="bare", a(:)=NaN; end
 log=fileread(fullfile(folder,'solver.log'));
 gb=str2double(regexp(log,'(?<=Peak device memory in use:)\s*\d+','match','once'));
 assert(isfinite(gb))
 z=S.z'; o=(numel(S.x)+1)/2;
 axisPa=double(squeeze(S.A(o,o,:)));
 planeMaxPa=double(squeeze(max(S.A,[],[1 2])));
 assert(abs(max(planeMaxPa)-v(8))<.01);
 writetable(table(z,z+c.gap,axisPa,planeMaxPa,'VariableNames',{'exit_mm','source_mm','axisPa','planeMaxPa'}),fullfile(out,tag+"_depth.csv"));
 nominal=S.gap; realized=round(S.gap/S.d)*S.d;
 [~,it]=min(abs(z-target(3))); [~,ip]=min(abs(z-v(6)));
 [~,iy]=min(abs(S.x-v(5))); [~,ix]=min(abs(S.x-v(4)));
 X=S.x'; writetable(table(X,S.A(iy,:,ip)',S.A(:,ix,ip),S.A(o,:,it)',...
  'VariableNames',{'offset_mm','peakLineX_Pa','peakLineY_Pa','centralLineX_nearTargetZ_Pa'}),fullfile(out,tag+"_width.csv"));
 [~,l]=max(planeMaxPa(z>=5)); k=find(z>=5,1)+l-1;
 [~,ii]=max(S.A(:,:,k),[],'all','linear');
 [dy,dx]=ind2sub([numel(X),numel(X)],ii);
 data=[S.ppw S.d S.n S.nz S.pml S.samp S.nt S.first S.elapsed gb S.layers nominal realized a max(S.x) max(z) c.gap v(1:23) v(28:31) z(k) planeMaxPa(k) v(21)/v(23)];
 names=split("ppw dx_mm nxy nz pml stepsCycle nt first seconds deviceMB layers gapCmd gapGrid a1 a2 a3 halfWidth depth exitOffset tx ty tz x y z error peakPa axisZ axisPa localX localY localZ localPa wx wy wz volume6 clipped sideDB outsidePa fraction targetPa R theta phi fromSource deepZ deepPa outsideRatio");
 r=array2table(data,'VariableNames',names);
 r.deepX=S.x(dx); r.deepY=S.x(dy);
 r.deepError=norm([r.deepX r.deepY z(k)]-target);
 r.peakOnBoundary=ip==1 || ip==numel(z) || any([ix iy]==1) || any([ix iy]==numel(X));
 r.caseID=tag; r.type=string(S.kind); T=[T;r]; %#ok<AGROW>
 disp([char(tag) ' ' num2str([v(4:8) v(15:17) v(23)])]);
end
T=movevars(T,{'caseID','type'},'Before',1);
writetable(T,fullfile(out,'summary.csv'));
end
