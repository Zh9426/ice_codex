function convergence
root=setup_lens; c=defaults;
cs=repmat(c,1,7); cs(2).pad=160; cs(3).W=16; cs(3).Z=40;
cs(4).dx=.075; cs(4).dz=.125; cs(5).dx=.05; cs(5).dz=.125;
cs(6).gap=.2; cs(7)=cs(6); cs(7).dx=.05; cs(7).dz=.125;
T=study("convergence",cs,repmat("axial",1,7),repmat({[0 45]},1,7),repmat([0 0 15],7,1));
assert(abs(T.peakPa(2)/T.peakPa(1)-1)<1e-5)
rows=[];
for d=[.1 .075 .05 .025 .0125]
 [X,Y]=meshgrid(-4.5:d:4.5); mask=hypot(X,Y)<2.99;
 a=37; p=plates(c,"axial",[0 0],X,Y); q=plates(c,"axial",[0 a],X,Y);
 v=interp2(X,Y,exp(1i*p(:,:,2)),X*cosd(a)+Y*sind(a),Y*cosd(a)-X*sind(a));
 q=q(:,:,2); delta=abs(v(mask)-exp(1i*q(mask))); rows=[rows;d sqrt(mean(delta.^2)) max(delta)]; %#ok<AGROW>
end
writetable(array2table(rows,'VariableNames',{'dx','rotationRMS','maximum'}),fullfile(root,'results','interp.csv'));
end
