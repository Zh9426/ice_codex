function fine_report
root=setup_lens; out=fullfile(root,'results','fine');
tags=["bare5" "ideal5" "thin5" "single5" "ax5" "ax6" "ax8" "ax10" "gap5" "near5" "three5" "late5" "wide5"];
T=fine_metrics(tags);
assert(all(T.nt-T.first+1==6*T.stepsCycle & T.peakPa>=T.deepPa & T.deepPa>0))
assert(all(T.outsidePa<=T.peakPa & T.targetPa>0 & T.targetPa<=T.peakPa))
assert(max(abs(T.error-vecnorm([T.x-T.tx T.y-T.ty T.z-T.tz],2,2)))<1e-4)
% Compare the same discrete disks, without a per-field normalization.
c=defaults; diskCheck=table;
for i=1:3
 S=readcase(root,tags(i)); [X,Y]=meshgrid(S.x); k=2*pi/.37;
 [P,~,M]=plates(c,S.kind,S.a,X,Y); P=sum(P,3); M=logical(M(:,:,1));
 r=hypot(X(M),Y(M)); R=hypot(r,S.z);
 ray=c.rho*c.water*c.v*k*S.d^2/(2*pi)*abs(sum(exp(1i*(k*R+P(M)))./R,1));
 o=(numel(S.x)+1)/2; p=double(squeeze(S.A(o,o,:)))';
 I=S.z>=.74 & S.z<=22; rel=norm(p(I)-ray(I))/norm(ray(I));
 diskCheck=[diskCheck;table(tags(i),rel,max(abs(p(I)-ray(I))),'VariableNames',{'caseID','relL2','maxAbsPa'})]; %#ok<AGROW>
end
writetable(diskCheck,fullfile(out,'disk_check.csv')); disp(diskCheck)
% All comparisons use a common physical grid and unscaled pressure magnitudes.
pairs=[5 6;6 7;7 8;5 12;5 13];
V=table; q=-3.4:.1:3.4; u=.1:.1:22;
for j=1:height(pairs)
 i=pairs(j,1); h=pairs(j,2);
 A=sample(root,tags(i),q,u); B=sample(root,tags(h),q,u);
 D=A-B; deep=u>=5;
 v=[norm(D(:))/norm(B(:)),norm(reshape(D(:,:,deep),[],1))/norm(reshape(B(:,:,deep),[],1)),...
   100*(T.peakPa(i)/T.peakPa(h)-1),100*(T.targetPa(i)/T.targetPa(h)-1),...
   100*(T.deepPa(i)/T.deepPa(h)-1),T.deepZ(i)-T.deepZ(h),T.z(i)-T.z(h)];
 r=array2table(v,'VariableNames',split("relL2 relDeepL2 peakDiffPct targetDiffPct deepDiffPct deepZDiff zDiff"));
 r.test=tags(i); r.reference=tags(h); V=[V;r]; %#ok<AGROW>
end
disp(V);writetable(V,fullfile(out,'differences.csv'));
fine_plots(root,T)
end
function S=readcase(root,tag)
S=load(fullfile(root,'tmp','fine',tag,'field.mat'));
end
function A=sample(root,tag,q,u)
S=readcase(root,tag);
G=griddedInterpolant({S.x,S.x,S.z},S.A,'linear','none');
A=double(G({q,q,u})); assert(all(isfinite(A),'all'))
end
