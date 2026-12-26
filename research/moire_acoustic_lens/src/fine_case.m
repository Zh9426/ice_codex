function fine_case(tag,ppw,kind,a,gap,extra)
% 6 mm, 4 MHz, explicit relief or equivalent source. Grid units mm.
if nargin<6, extra=0; end
root=setup_lens; dep=fullfile(root,'..','..','independent_simulation','dependencies');
addpath(fullfile(dep,'k-wave-1.4.1','k-Wave'));
exe=fullfile(dep,'kwave-cuda-unified-v1.4.2','kspaceFirstOrder-CUDA-windows.exe');
assert(isfile(exe)); assert(isvarname(tag))
folder=fullfile(root,'tmp','fine',tag); if ~isfolder(folder),mkdir(folder);end
out=fullfile(root,'results','fine'); if ~isfolder(out),mkdir(out);end
c=defaults; d=c.water/(1000*c.MHz*ppw); pml=10;
sizes=[5 128 400;6 144 480;8 192 640;10 216 720];
row=sizes(sizes(:,1)==ppw,:); n=row(2); nz=row(3);
if strcmp(tag,'wide5'), n=192; pml=16; end
o=n/2+1; j=pml+6;
q=((1:n)-o)*d; [X,Y]=meshgrid(q); mask=hypot(X,Y)<=c.D/2+1e-10;
solid=startsWith(kind,"body"); pattern=erase(kind,"body");
[P,H,M]=plates(c,pattern,a,X,Y); e=j; layers=0; heightCells=round(1.15/d);
m.sound_speed=c.water; m.density=c.rho;
if solid
 layers=size(P,3); m.sound_speed=ones(n,n,nz,'single')*c.water;
 m.density=ones(n,n,nz,'single')*c.rho;
 for b=1:layers
  if b==1, e=e+round(.22/d); else, e=e+round(gap/d); end
  for l=1:heightCells
   in=M(:,:,b)&round(H(:,:,b)/d)>=l;
   m.sound_speed(:,:,e+l)=c.water+(c.cl-c.water)*in;
   m.density(:,:,e+l)=c.rho+(c.rl-c.rho)*in;
  end
  e=e+heightCells;
 end
end
% Entire inner cross-section beyond the common last envelope, excluding PML.
ix=(pml+2):(n-pml); x=q(ix); z=(1:nz-pml-e)*d;
samp=ceil(ppw*(1+solid*(c.cl/c.water-1))/.32);
cycles=ceil(hypot((nz-pml-j)*d,sqrt(2)*max(x)+c.D/2)/(.37))+20+extra;
nt=cycles*samp; first=nt-6*samp+1;
grid=kWaveGrid(n,d/1000,n,d/1000,nz,d/1000);
grid.setTime(nt,1/(samp*c.MHz*1e6)); t=2*pi*(0:nt-1)/samp;
s.p_mask=false(n,n,nz); s.p_mask(:,:,j)=mask; s.p_mode='additive';
if solid || kind=="bare"
 s.p=single(c.rho*c.water*c.v*cos(t).*sin(min(pi/2,t/12)).^2);
else
 phase=sum(P,3);
 s.p=single(c.rho*c.water*c.v*cos(phase(mask)-t).*sin(min(pi/2,t/12)).^2);
end
sensor.mask=false(n,n,nz); sensor.mask(ix,ix,e+(1:numel(z)))=true;
sensor.record={'p_rms'}; sensor.record_start_index=first;
input=fullfile(folder,'in.h5'); output=fullfile(folder,'out.h5');
fprintf('%s: %d x %d x %d, %d steps, recording %d:%d\n',tag,n,n,nz,nt,first,nt);
kspaceFirstOrder3D(grid,m,s,sensor,'PMLSize',pml,'PlotSim',false,'DataCast','single',...
 'Smooth',false,'SaveToDisk',input,'SaveToDiskExit',true);
clear grid sensor m s
assert(h5read(input,'/p_source_mode')==2)
cmd=sprintf('"%s" -i "%s" -o "%s" -g 0 -s %d --p_rms -r 20 --verbose 1',exe,input,output,first);
start=tic; [rc,log]=system(cmd,'-echo'); elapsed=toc(start);
fid=fopen(fullfile(folder,'solver.log'),'w'); fprintf(fid,'%s',log);fclose(fid);
assert(rc==0,'CUDA failed')
A=reshape(h5read(output,'/p_rms'),numel(x),numel(x),numel(z))*sqrt(2);
assert(all(isfinite(A),'all') && max(A(:))>0)
save(fullfile(folder,'field.mat'),'A','x','z','tag','ppw','d','j','e','samp','nt','first','elapsed','kind','a','gap','layers','n','nz','pml','heightCells','extra')
fprintf('%s peak %.3f Pa in %.1f s\n',tag,max(A(:)),elapsed)
end
