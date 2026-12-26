function T=run_custom_path(xyz)
% User XYZ polyline, mm. Returns one row per command, including rejected ones.
arguments
 xyz (:,3) double {mustBeReal,mustBeFinite,mustBeNonempty}
end
root=setup_lens; c=defaults; file=fullfile(root,'results','axial.csv');
if ~isfile(file), run_axial_moire; end
L=readtable(file); [zz,i]=unique(L.z);
R=vecnorm(xyz,2,2); g=hypot(xyz(:,1),xyz(:,2))./R;
delta=interp1(zz,L.a2(i),R);
valid=xyz(:,3)>0 & isfinite(delta) & g<=c.m;
T=array2table(xyz,'VariableNames',{'tx','ty','tz'});
T.status=repmat("outside_model",height(T),1);
fields=["a1" "a2" "a3" "modelX" "modelY" "modelZ" "x" "y" "z" "error" "peakPa" "wx" "wy" "wz" "outsidePa" "targetPa"];
for k=fields, T.(k)=nan(height(T),1); end
last=[];
for j=find(valid)'
 h=asind(g(j)/c.m); p=atan2d(xyz(j,2),xyz(j,1));
 if ~isempty(last) && g(j)==0, p=mean(last(2:3)); end
 % Equivalent signed tilts and complete turns avoid an unnecessary 180° flip.
 candidates=[p-h-delta(j),p-h,p+h;p+180+h-delta(j),p+180+h,p+180-h];
 if isempty(last), a=candidates(1,:);
 else
  candidates=candidates+360*round((last-candidates)/360);
  [~,l]=min(vecnorm(candidates-last,2,2)); a=candidates(l,:);
 end
 last=a; r=experiment(c,"three",a,xyz(j,:));
 T{j,cellstr(fields)}=[a xyz(j,:)*(180*c.f0/delta(j)/R(j)) r.x r.y r.z r.error r.peakPa r.wx r.wy r.wz r.outsidePa r.targetPa];
 T.status(j)="positioned";
 if r.error>c.tol, T.status(j)="miss"; end
 if r.clipped, T.status(j)="clipped"; end
end
end
