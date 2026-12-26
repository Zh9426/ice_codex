function run_miniaturization
setup_lens; c=defaults;
cs=[]; kinds=strings(1,0); angles={};
for f=c.freqs
 for D=c.diameters
  q=c; q.MHz=f; q.D=D; q.dx=min(.1,.6/f); q.W=max(6,D/2+2);
  for k=["axial" "fixed"]
   cs=[cs q]; kinds(end+1)=k; angles{end+1}=[0 45]; %#ok<AGROW>
  end
 end
end
T=study("mini",cs,kinds,angles,repmat([0 0 c.F],numel(cs),1));
cs=repmat(c,1,15);
for i=2:4, cs(i).gap=[.05 .2 .5]*[i==2;i==3;i==4]; end
for i=5:7, cs(i).levels=2^(i-4); end
cs(8).solid=true; cs(9:15)=cs(8);
cs(9).gap=.2; cs(10).step=.05; cs(11).pitch=.2; cs(12).ecc=.1;
cs(13).tilt=1; cs(14).cap=.5; cs(15).gap=1.35;
study("structure",cs,repmat("axial",1,numel(cs)),repmat({[0 45]},1,numel(cs)),repmat([0 0 c.F],numel(cs),1));
end
