% From module root after setup_lens.
c=defaults; c.gap=.2;
[T,A,x,z]=experiment(c,"axial",[0 45],[0 0 15]);
disp(T(:,["x","y","z","peakPa","targetPa","wz","clipped"]))
