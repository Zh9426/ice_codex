function refine_cases
root=setup_lens; c=defaults; c.dx=.05; c.dz=.1;
cs=repmat(c,1,6); cs(1).D=2; cs(2).D=3; cs(3).D=4;
for j=1:3, cs(j).W=6; end
L=readtable(fullfile(root,'results','lateral.csv')); T=readtable(fullfile(root,'results','paths.csv'));
a={[0 45],[0 45],[0 45],[L.a1(7) L.a2(7)],[T.a1(34) T.a2(34) T.a3(34)],[0 45]};
cs(6).gap=.2; cs(6).pad=160;
t=[repmat([0 0 15],3,1); L.tx(7) 0 L.tz(7);2 0 9;0 0 15];
study("refined",cs,["axial" "axial" "axial" "lateral" "three" "axial"],a,t);
end
