function T=run_axial_moire
setup_lens; c=defaults;
b=unique([22.5:2.5:135 180*c.f0./[8 12 15 20]]);
F=180*c.f0./b(:); n=numel(b);
T=study("axial",repmat(c,1,n),repmat("axial",1,n),arrayfun(@(v)[0 v],b,'UniformOutput',false),[zeros(n,2) F]);
end
