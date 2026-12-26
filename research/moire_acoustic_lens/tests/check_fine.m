function check_fine
% Re-run on a second machine from tracked CSVs, no GPU required.
root=setup_lens; out=fullfile(root,'results','fine');
T=readtable(fullfile(out,'summary.csv'),'TextType','string');
assert(height(T)==13 && numel(unique(T.caseID))==height(T))
assert(all(abs(T.dx_mm.*T.ppw-.37)<1e-9))
assert(all(T.nt-T.first+1==T.stepsCycle*6))
assert(all(abs(T.fromSource-sqrt(T.x.^2+T.y.^2+(T.z+T.exitOffset).^2))<1e-4))
for j=1:height(T)
 tag=T.caseID(j); D=readtable(fullfile(out,tag+"_depth.csv"));
 W=readtable(fullfile(out,tag+"_width.csv"));
 assert(max(abs(D.source_mm-D.exit_mm-T.exitOffset(j)))<1e-6)
 assert(all(D.planeMaxPa>=D.axisPa & D.axisPa>=0))
 assert(abs(max(D.planeMaxPa)-T.peakPa(j))<.01 && abs(max(D.axisPa)-T.axisPa(j))<.01)
 assert(abs(max(D.planeMaxPa(D.exit_mm>=5))-T.deepPa(j))<.01)
 assert(abs(max(W.peakLineX_Pa)-T.peakPa(j))<.01 && abs(max(W.peakLineY_Pa)-T.peakPa(j))<.01)
 if isfile(fullfile(out,tag+"_xz.csv"))
  cut=readmatrix(fullfile(out,tag+"_xz.csv"),'NumHeaderLines',0);
  assert(abs(max(cut(2:end,2:end),[],'all')-T.peakPa(j))<=.06)
 end
end
C=readtable(fullfile(out,'disk_check.csv')); assert(height(C)==3 && all(C.relL2<.01))
V=readtable(fullfile(out,'differences.csv'),'TextType','string');
assert(height(V)==5 && all(isfinite(V.relL2)) && V.relL2(V.reference=="late5")<.01)
assert(isequal(sort(T.ppw(startsWith(T.caseID,"ax")))',[5 6 8 10]))
disp('13 cases, profile maxima, geometry, matched disk and time-window checks passed.')
end
