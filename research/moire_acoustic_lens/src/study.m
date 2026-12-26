function T=study(name,cs,kinds,angles,targets)
root=fileparts(fileparts(mfilename('fullpath')));
folder=fullfile(root,'tmp'); if ~isfolder(folder), mkdir(folder); end
T=table;
for j=1:numel(cs)
 c=cs(j); t=targets(j,:);
 [r,A,x,z,P,H]=experiment(c,kinds(j),angles{j},t);
 T=[T;r]; %#ok<AGROW>
 [~,i]=min(abs(x-r.x)); [~,h]=min(abs(x-r.y)); [~,l]=min(abs(z-r.z));
 o=(numel(x)+1)/2;
 S=struct('x',x,'z',z,'xz',squeeze(A(h,:,:))','yz',squeeze(A(:,i,:))',...
  'xy',A(:,:,l),'axis',squeeze(A(o,o,:)),'P',single(P),'H',single(H));
 if name=="baseline" || (name=="axial" && abs(r.a2-45)<1e-6)
  S.iso=A(1:2:end,1:2:end,:);
 end
 save(fullfile(folder,name+j+".mat"),'S');
end
T.equalPowerPa=T.peakPa.*sqrt(T.Wrad(1)./T.Wrad);
writetable(T,fullfile(root,'results',name+".csv"));
disp(name+" completed "+height(T))
end
