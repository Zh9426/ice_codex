function [T,A,x,z,P,H]=experiment(c,kind,a,t)
[A,x,z,~,pw,P,H]=field3(c,kind,a);
cc=c; cc.gap=c.gap*(size(P,3)-1);
v=measure(A,x,z,cc,t);
a(end+1:4)=NaN;
T=array2table([c.D c.MHz c.dx c.dz c.W c.Z c.F c.f0 c.gap c.levels c.solid c.pitch c.step c.ecc c.tilt a pw v],...
 'VariableNames',split("D MHz dx dz W Z F f0 gap levels solid pitch step ecc tilt a1 a2 a3 a4 Wrad tx ty tz x y z error peakPa axisZ axisPa localX localY localZ localPa wx wy wz volume6 clipped sideDB outsidePa fraction targetPa bareTarget idealTarget gain retention R theta phi fromSource peakOverIdeal"));
T.kind=string(kind);
end
