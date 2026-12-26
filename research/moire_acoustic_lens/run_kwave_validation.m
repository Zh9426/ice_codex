function run_kwave_validation
root=setup_lens;
if ~exist('kspaceFirstOrder3D','file')
 addpath(fullfile(root,'..','..','independent_simulation','dependencies','k-wave-1.4.1','k-Wave'));
end
assert(exist('kspaceFirstOrder3D','file')>0,'Install k-Wave 1.4.1');
c=defaults; c.D=3; c.F=5; c.f0=1.25; c.dx=.074; c.dz=c.dx; c.W=2.22; c.Z=100*c.dx;
n=80; nz=144; i=41; j=19; d=c.dx*1e-3; f=c.MHz*1e6;
g=kWaveGrid(n,d,n,d,nz,d); g.setTime(640,1/(20*f));
m.sound_speed=c.water; m.density=c.rho;
sensor.mask=zeros(n,n,nz); sensor.mask(i,i,j+(1:100))=1; sensor.record_start_index=541;
for kind=["fixed" "axial"]
 [A,x,z,U]=field3(c,kind,[0 45]);
 s.p_mask=zeros(n,n,nz); I=i+round(x/c.dx);
 s.p_mask(I,I,j)=abs(U)>0;
 % Symmetric additive monopole sheet, compare forward half-space.
 t=2*pi*f*g.t_array;
 s.p=single(c.rho*c.water*real(U(abs(U)>0).*exp(-1i*t)).*sin(min(pi/2,t/12)).^2);
 s.p_mode='additive';
 p=kspaceFirstOrder3D(g,m,s,sensor,'PMLSize',10,'PlotSim',false,'DataCast','single');
 kw=2*abs(double(p)*exp(1i*t(end-99:end).'))/100;
 asm=double(squeeze(A(31,31,:)));
 writetable(table(z',asm,kw,'VariableNames',{'z_mm','ASM_Pa','kWave_Pa'}),fullfile(root,'results','kw_'+kind+'.csv'));
 valid=z>=.74; disp([norm(kw(valid)-asm(valid))/norm(asm(valid)),max(kw),max(asm)]);
end
end
