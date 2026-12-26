function check_outputs
root=setup_lens; prev=pwd; cd(root); cleanup=onCleanup(@()cd(prev));
for name=["baseline","axial","lateral","paths","workspace","mini","structure","refined","convergence","stacks"]
 T=readtable("results/"+name+".csv");
 assert(all(T.peakPa>=T.outsidePa & T.Wrad>0 & T.fraction>=0 & T.fraction<=1))
 assert(max(abs(T.error-vecnorm([T.x-T.tx T.y-T.ty T.z-T.tz],2,2)))<1e-4);
end
for name=["fixed","axial"]
 K=readtable("results/kw_"+name+".csv"); i=K.z_mm>=.74;
 assert(norm(K.kWave_Pa(i)-K.ASM_Pa(i))/norm(K.ASM_Pa(i))<.001)
end
S=readtable('results/stacks.csv'); assert(abs(S.peakPa(2)-S.peakPa(3))<.01)
B=readtable('results/baseline.csv');assert(abs(B.peakPa(3)-B.peakPa(4))<.01);
for name=["depth","tilt","azimuth","helix","diameter"]
 assert(numel(imfinfo("animations/"+name+".gif"))>=7)
end
disp('CSV, k-Wave, stack equivalence and animation checks passed')
end
