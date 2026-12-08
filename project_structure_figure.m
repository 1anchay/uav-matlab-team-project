function f = project_structure_figure(parent)
% Responsibility overview, NOT a wiring or signal-flow diagram.
% No physical flight algorithms are included in this diagram.
if nargin==0
    f = figure('Name','Структура командного проекта','Color','w', ...
        'NumberTitle','off','Position',[80 80 1200 700]);
    ax = axes(f);
else
    f = [];
    ax = uiaxes(parent);
end
cla(ax); hold(ax,'on');
xlim(ax,[0 12]); ylim(ax,[0 8]); axis(ax,'off');
ax.Color = 'w';
team = project_team_catalog();
centers = [2 5.55;6 5.55;10 5.55;2 3.45;6 3.45;10 3.45;6 1.35];
block(3.25,7.0,5.5,0.8,"ЕДИНАЯ УЧЕБНАЯ МОДЕЛЬ", ...
    "MATLAB / Simulink",[0.12 0.27 0.44],true);
for k=1:height(team)
    x=centers(k,1)-1.75; y=centers(k,2)-0.65;
    block(x,y,3.5,1.30,sprintf('%02d  %s',k,char(team.Module(k))), ...
        team.Name(k),[0.90 0.94 0.98],false);
end
text(ax,6,0.32,'Общие компоненты: модель динамики и завершение сценария', ...
    'HorizontalAlignment','center','FontSize',11,'Color',[0.30 0.36 0.43]);
hold(ax,'off');
    function block(x,y,w,h,heading,sub,c,dark)
        rectangle(ax,'Position',[x y w h],'Curvature',0.12, ...
            'FaceColor',c,'EdgeColor',[0.55 0.64 0.74],'LineWidth',1);
        fg=[0.12 0.19 0.30];
        if dark, fg=[1 1 1]; end
        text(ax,x+w/2,y+h*0.65,heading,'HorizontalAlignment','center', ...
            'FontSize',11,'FontWeight','bold','Interpreter','none','Color',fg);
        text(ax,x+w/2,y+h*0.26,sub,'HorizontalAlignment','center', ...
            'FontSize',10,'Interpreter','none','Color',fg);
    end
end
