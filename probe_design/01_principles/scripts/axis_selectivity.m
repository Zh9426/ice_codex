function out = axis_selectivity()
% Synthetic axial pressure ratios, using the 2A aperture in point_scan.py.
% Frequency MHz, speed mm/us, lengths mm. No drive or reaction model.
root = fileparts(fileparts(mfilename('fullpath')));
base = readtable(fullfile(root,'results','point_scan.csv'), ...
    'VariableNamingRule','preserve','TextType','string');
base = base(base.("case")=="2A" & base.q==8,:);
assert(height(base)==8);
rows = zeros(4*height(base),11);
k = 0;
for j = 1:height(base)
    f = base.MHz(j);
    d = base.design_mm(j);
    [z0,p0,i0] = axisField(f,d,8,40);
    assert(abs(z0(i0)-base.axis_peak_mm(j))<1e-8);
    assert(abs(p0(z0==d)-base.target_over_peak(j))<5.01e-5);
    [z,p,ip] = axisField(f,d,16,80);
    if f==5 && d==5
        drawExample(z,p,ip,d,root);
    end
    for shift = 0:1
        center = d + shift*(z(ip)-d);
        center0 = d + shift*(z0(i0)-d);
        for h = [0.5 1]
            [r,zWorst] = ratio(z,p,center,h);
            r0 = ratio(z0,p0,center0,h);
            k = k+1;
            rows(k,:) = [f,d,z(ip),shift,center,h,zWorst,r, ...
                -20*log10(r),abs(r-r0),abs(z(ip)-z0(i0))];
        end
    end
end
out = array2table(rows,'VariableNames',{'MHz','design_mm','peak_mm', ...
    'peak_centered','center_mm','half_width_mm','outside_peak_mm', ...
    'outside_over_center','contrast_dB','ratio_change','peak_change_mm'});
assert(all(isfinite(rows),'all') && all(rows(rows(:,4)==1,8)<=1+1e-12));
assert(all(abs(rows(:,7)-rows(:,5))>=rows(:,6)-1e-9));
writetable(out,fullfile(root,'results','axis_selectivity.csv'));
fprintf('Max ratio change %.6g, peak change %.6g mm\n',max(rows(:,10:11)));
disp(out(out.half_width_mm==0.5,[1 2 3 4 7 8 9]));
end

function [z,p,i] = axisField(f,d,q,samplesPerMm)
% Mirror symmetry on axis permits integration over one quadrant.
offset = (((1:q)-0.5)/q-0.5)*0.25;
x = (0.5:5.5)'*0.30;
y = (0.5:3.5)'*0.30;
[X,Y] = ndgrid(x+offset,y+offset);
[A,B] = ndgrid(repmat(x,1,q),repmat(y,1,q));
r2 = X(:)'.^2+Y(:)'.^2;
phasePath = sqrt(A(:)'.^2+B(:)'.^2+d^2)-d;
z = (samplesPerMm:25*samplesPerMm)'/samplesPerMm;
p = zeros(size(z));
for first = 1:64:numel(z)
    ix = first:min(first+63,numel(z));
    r = sqrt(z(ix).^2+r2);
    p(ix) = abs(sum(exp(2i*pi*f/1.5*(r-phasePath))./r,2));
end
[peak,i] = max(p);
assert(i>1 && i<numel(z));
p = p/peak;
end

function [r,worst] = ratio(z,p,center,h)
[dist,ic] = min(abs(z-center));
assert(dist<1e-9 && center-h>=min(z) && center+h<=max(z));
outside = find(abs(z-center)>=h-1e-9);
[value,ii] = max(p(outside));
r = value/p(ic);
worst = z(outside(ii));
end

function drawExample(z,p,ip,d,root)
fig = figure('Visible','off','Color','white','Position',[50 50 940 400]);
cleanup = onCleanup(@() close(fig));
tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
for j=1:2
    centers = [d,z(ip)];
    c = centers(j);
    [ratioOut,w] = ratio(z,p,c,0.5);
    nexttile;
    hold on;
    fill(c+[-.5 .5 .5 -.5],[0 0 1.1 1.1],[.87 .95 .94],'EdgeColor','none');
    plot(z,p,'Color',[.05 .22 .36],'LineWidth',2);
    plot(c,p(z==c),'o','MarkerFaceColor',[.0 .48 .39],'MarkerEdgeColor','w','MarkerSize',9);
    plot(w,p(z==w),'d','MarkerFaceColor',[.85 .29 .1],'MarkerEdgeColor','w','MarkerSize',9);
    xlim([1 9]); ylim([0 1.12]); grid on;
    xlabel('z (mm)'); ylabel('Pressure / axial peak');
    title(sprintf('Center %.3f mm   |   ratio %.3f',c,ratioOut));
end
sgtitle('Synthetic 2A   /   5 MHz   /   5 mm focus   /   axial margin +/- 0.5 mm');
exportgraphics(fig,fullfile(root,'figures','axis_selectivity.png'),'Resolution',150);
end
