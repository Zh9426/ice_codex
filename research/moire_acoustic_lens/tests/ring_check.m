function ring_check
% Exact on-axis integral over each constant-phase annulus, no Cartesian sampling.
root=setup_lens; c=defaults; z=.005:.005:40;
L=readtable(fullfile(root,'results','axial.csv')); rows=[];
for f=c.freqs
 k=2*pi*f*1000/c.water; w=c.water/(1000*f);
 for D=c.diameters
  a=D/2; q=a^2/(w*c.f0); edges=[0 sqrt((.5:1:q)*w*c.f0) a];
  v=exp(1i*k*hypot(edges(:),z));
  angles=45; if f==4 && D==6, angles=L.a2'; end
  for b=angles
   p=c.rho*c.water*c.v*abs(exp(-1i*deg2rad(b)*(0:numel(edges)-2))*(-diff(v,1,1)));
   I=find(p(2:end-1)>p(1:end-2)&p(2:end-1)>=p(3:end))+1;
   [peak,i]=max(p); I(I==i)=[]; [p2,l]=max(p(I));
   if isempty(l), p2=NaN; z2=NaN; else, z2=z(I(l)); end
   rows=[rows;f D b z(i) peak z2 p2 max(p(z>=5 & z<=30))]; %#ok<AGROW>
  end
 end
end
writetable(array2table(rows,'VariableNames',split("MHz D a2 axisZ axisPa secondZ secondPa max5to30Pa")),...
 fullfile(root,'results','rings.csv'));
end
