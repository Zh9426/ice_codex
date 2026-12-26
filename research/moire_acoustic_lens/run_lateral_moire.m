function T=run_lateral_moire
setup_lens; c=defaults;
th=[c.angles 15*ones(1,13)]; phi=[zeros(size(c.angles)) 0:30:360];
b=asind(sind(th)/c.m); n=numel(b);
a=arrayfun(@(p,h)[p-h p+h],phi,b,'UniformOutput',false);
t=c.F*[sind(th).*cosd(phi);sind(th).*sind(phi);cosd(th)]';
T=study("lateral",repmat(c,1,n),repmat("lateral",1,n),a,t);
end
