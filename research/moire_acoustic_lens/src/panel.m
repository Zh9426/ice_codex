function panel(x,y,B,t,p,caption,lab,lim)
imagesc(x,y,B/1000); axis xy; clim([0 lim]); hold on
plot(t(1),t(2),'wo','MarkerSize',10,'LineWidth',1.4);
plot(p(1),p(2),'w+','MarkerSize',10,'LineWidth',1.5);
xlabel(lab(1)+" / mm"); ylabel(lab(2)+" / mm"); title(caption);
if lab(2)=="Z", ylim([0 max(y)]); end
end
