function T=run_baseline
setup_lens; c=defaults; t=[0 0 c.F];
T=study("baseline",repmat(c,1,4),["bare","sphere","fixed","ideal"],{0,0,0,t},repmat(t,4,1));
end
