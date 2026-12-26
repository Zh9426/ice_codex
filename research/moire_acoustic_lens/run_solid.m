function run_solid
% Synthetic fluid surrogate for two physical reliefs. No shear or absorption.
root=setup_lens;
if ~exist('kspaceFirstOrder3D','file')
 addpath(fullfile(root,'..','..','independent_simulation','dependencies','k-wave-1.4.1','k-Wave'));
end
c=defaults; c.D=3; c.F=5; c.f0=1.25;
n=80; nz=180; i=41; j=15; d=.074; f=c.MHz*1e6;
g=kWaveGrid(n,d/1000,n,d/1000,nz,d/1000);
g.setTime(960,1/(25*f)); t=2*pi*f*g.t_array;
[X,Y]=meshgrid(((1:n)-i)*d); [~,H,M]=plates(c,"axial",[0 45],X,Y);
s.p_mask=zeros(n,n,nz); s.p_mask(:,:,j)=M(:,:,1);
s.p=c.rho*c.water*c.v*cos(t).*sin(min(pi/2,t/12)).^2;
s.p_mode='additive';
m.sound_speed=c.water*ones(n,n,nz); m.density=c.rho*ones(n,n,nz);
for b=1:2
 for l=1:16
  mask=M(:,:,b)&round(H(:,:,b)/d)>=l;
  a=j+3+(b-1)*19+l;
  m.sound_speed(:,:,a)=c.water+(c.cl-c.water)*mask;
  m.density(:,:,a)=c.rho+(c.rl-c.rho)*mask;
 end
end
e=j+3+19+16; sensor.mask=zeros(n,n,nz);
sensor.mask(i,i,e+(1:100))=1; sensor.record_start_index=836;
p=kspaceFirstOrder3D(g,m,s,sensor,'PMLSize',10,'PlotSim',false,'DataCast','single','Smooth',false);
kw=2*abs(double(p)*exp(1i*t(end-124:end).'))/125;
z=(1:100)'*d;
writetable(table(z,z+(e-j)*d,kw,'VariableNames',{'exit_mm','source_mm','kwPa'}),fullfile(root,'results','relief.csv'));
end
