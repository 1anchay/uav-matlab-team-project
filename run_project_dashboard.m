function app = run_project_dashboard()
% Presentation shell for a single teaching project, with read-only evidence.
data = project_defense_data();
report = data.Report;
team = project_team_catalog();
plan = project_plan();
navy=[0.10 0.20 0.34]; blue=[0.14 0.35 0.58]; bg=[0.95 0.97 0.99];
f = uifigure('Name','Комплекс моделирования системы БПЛА', ...
    'Position',[60 40 1200 740],'Color',bg);
if isprop(f,'Theme'), f.Theme='light'; end
f.Color=bg;
main=uigridlayout(f,[3 1],'RowHeight',{76,'1x',28}, ...
    'Padding',[16 12 16 12],'BackgroundColor',bg);
header=uigridlayout(main,[2 1],'RowHeight',{34,26}, ...
    'Padding',[14 6 14 6],'BackgroundColor',navy);
uilabel(header,'Text','СИСТЕМА МОДЕЛИРОВАНИЯ БПЛА','FontSize',23, ...
    'FontWeight','bold','FontColor','w');
uilabel(header,'Text','Командный учебный проект  |  MATLAB / Simulink', ...
    'FontSize',13,'FontColor',[0.80 0.87 0.95]);
tabs=uitabgroup(main);
about=uitab(tabs,'Title','О проекте');
structure=uitab(tabs,'Title','Структура системы');
people=uitab(tabs,'Title','Команда');
schedule=uitab(tabs,'Title','План проекта');
results=uitab(tabs,'Title','Результаты');
conclusion=uitab(tabs,'Title','Выводы');
uilabel(main,'Text','Учебная имитационная модель   •   Результаты испытаний от 23.11.2026', ...
    'FontColor',[0.30 0.36 0.43]);
% Home
g=uigridlayout(about,[5 2],'RowHeight',{56,76,76,'1x',42}, ...
    'Padding',[16 16 16 16],'ColumnWidth',{'1x','1x'});
x=uilabel(g,'Text','Цель: разработать единую учебную систему моделирования БПЛА и исследовать её работу на заданных сценариях.', ...
    'FontSize',17,'FontWeight','bold','WordWrap','on','FontColor',navy);
x.Layout.Column=[1 2];
metric(g,'7','Функциональных подсистем');
metric(g,'7','Участников команды');
metric(g,sprintf('%d / %d',sum(report.v2.successes),report.v2Total),'Достижение цели в серии MATLAB');
metric(g,sprintf('%d / %d',report.v3Accepted,report.v3Total),'Контрольных исходов Simulink');
p=uipanel(g,'Title','Содержание проекта','FontWeight','bold'); p.Layout.Column=[1 2];
pg=uigridlayout(p,[3 1],'RowHeight',{'1x','1x','1x'},'Padding',[12 6 12 6]);
uilabel(pg,'Text','01   Проектирование: распределение функций между семью подсистемами.','WordWrap','on','FontSize',14);
uilabel(pg,'Text','02   Моделирование: объединение компонентов и проверка учебных сценариев.','WordWrap','on','FontSize',14);
uilabel(pg,'Text','03   Исследование: оценка результатов, погрешностей и ограничений.','WordWrap','on','FontSize',14);
button(g,'Структура системы',@(~,~) selectTab(structure),blue);
button(g,'План проекта',@(~,~) selectTab(schedule),blue);
% Visual responsibility overview
a=uigridlayout(structure,[3 1],'RowHeight',{32,'1x',40},'Padding',[12 12 12 12]);
uilabel(a,'Text','Функциональные подсистемы и ответственные','FontSize',17,'FontWeight','bold');
project_structure_figure(a);
button(a,'Открыть схему отдельно',@(~,~) project_structure_figure(),blue);
% Team
p=uigridlayout(people,[1 2],'ColumnWidth',{285,'1x'},'Padding',[12 12 12 12]);
items=compose('%02d | %s',team.ID,team.Name);
choice=uilistbox(p,'Items',cellstr(items),'Value',char(items(1)),'FontSize',14);
detailPanel=uipanel(p,'Title','Карточка участника','FontWeight','bold');
detailGrid=uigridlayout(detailPanel,[6 1],'RowHeight',{36,32,25,'1x',25,'1x'},'Padding',[16 10 16 10]);
memberName=uilabel(detailGrid,'FontSize',22,'FontWeight','bold','FontColor',navy);
memberRole=uilabel(detailGrid,'FontSize',16,'FontColor',blue);
uilabel(detailGrid,'Text','Зона ответственности','FontWeight','bold');
detail=uitextarea(detailGrid,'Editable','off','FontSize',15);
uilabel(detailGrid,'Text','Материал для демонстрации','FontWeight','bold');
evidence=uitextarea(detailGrid,'Editable','off','FontSize',15);
choice.ValueChangedFcn=@(src,~) showMember(src.Value);
showMember(choice.Value);
% Project plan
z=uigridlayout(schedule,[3 1],'RowHeight',{35,'1x',40},'Padding',[14 14 14 14]);
uilabel(z,'Text','Общий план реализации — от постановки задачи до защиты','FontSize',17,'FontWeight','bold');
planTable=uitable(z,'Data',plan,'ColumnName',{'№','Этап','Результат этапа','Состояние'}, ...
    'ColumnWidth',{38,230,430,'auto'},'FontSize',13);
uilabel(z,'Text','Последний этап: проверка оболочки, подготовка презентации и командное ревью.', ...
    'WordWrap','on','FontColor',navy);
% Results
q=uigridlayout(results,[5 2],'RowHeight',{30,'1x',30,'1x',42}, ...
    'ColumnWidth',{'1x','1x'},'Padding',[12 12 12 12]);
x=uilabel(q,'Text','Серия MATLAB — 60 архивных прогонов на двух учебных картах','FontSize',15,'FontWeight','bold'); x.Layout.Column=[1 2];
t1=uitable(q,'Data',data.Main,'ColumnName',{'Карта','Пропуски, %','Прогоны','Успехи','Доля, %','RMSE, м','CPU, с'});
t1.Layout.Column=[1 2];
x=uilabel(q,'Text','Контрольные сценарии Simulink — ожидаемые и наблюдаемые исходы','FontSize',15,'FontWeight','bold'); x.Layout.Column=[1 2];
t2=uitable(q,'Data',data.Checks,'ColumnName',{'Испытание','Ожидание','Факт','Результат'}, ...
    'ColumnWidth',{220,190,190,'auto'}); t2.Layout.Column=[1 2];
button(q,'Открыть графики',@(~,~) run_v4_research(true,false),blue);
button(q,'Экспорт иллюстраций и таблиц',@exportReport,blue);
% Conclusions and experimental limits
c=uigridlayout(conclusion,[3 1],'RowHeight',{36,'1x','1x'},'Padding',[16 16 16 16]);
uilabel(c,'Text','Что показали результаты моделирования','FontSize',18,'FontWeight','bold');
p=uipanel(c,'Title','Полученные результаты','FontWeight','bold');
cg=uigridlayout(p,[3 1],'RowHeight',{'1x','1x','1x'});
uilabel(cg,'Text','В составе проекта представлены семь функциональных подсистем и общая имитационная модель.','WordWrap','on','FontSize',14);
uilabel(cg,'Text','В серии MATLAB все 60 архивных прогонов достигли цели; медианы RMSE по группам около 0,17 м.','WordWrap','on','FontSize',14);
uilabel(cg,'Text','В Simulink шесть контрольных исходов совпали с ожиданиями, включая распознавание ошибок.','WordWrap','on','FontSize',14);
p=uipanel(c,'Title','Ограничения и дальнейшая работа','FontWeight','bold');
cg=uigridlayout(p,[3 1],'RowHeight',{'1x','1x','1x'});
uilabel(cg,'Text','MATLAB и Simulink — разные наборы испытаний; результаты нельзя объединять в одну выборку.','WordWrap','on','FontSize',14);
uilabel(cg,'Text','Повторное использование seed и две фиксированные карты ограничивают обобщение результатов.','WordWrap','on','FontSize',14);
uilabel(cg,'Text','Учебная модель не является подтверждением безопасности физического аппарата.','WordWrap','on','FontSize',14);
app=struct('Figure',f,'Tabs',tabs,'Team',team,'Report',report, ...
    'V2Table',t1,'V3Table',t2,'PlanTable',planTable,'MemberList',choice, ...
    'MemberDetails',detail,'MemberName',memberName);
    function selectTab(target)
        tabs.SelectedTab=target;
    end
    function showMember(value)
        k=find(items==string(value),1);
        if isempty(k), return; end
        memberName.Text=char(team.Name(k));
        memberRole.Text=sprintf('%02d | %s',k,char(team.Module(k)));
        detail.Value=cellstr([team.Name(k);team.Responsibility(k);"";"Ограничение:";team.Limitation(k)]);
        evidence.Value=cellstr([team.Evidence(k);"";"Что объяснить:";team.ResearchTask(k)]);
    end
    function exportReport(~,~)
        try
            folder=export_project_materials();
            uialert(f,['Материалы сохранены: ' folder],'Экспорт завершён','Icon','success');
        catch ME
            uialert(f,ME.message,'Ошибка экспорта');
        end
    end
end
function metric(parent,value,label)
g=uigridlayout(parent,[2 1],'RowHeight',{34,22},'Padding',[12 6 12 6], ...
    'BackgroundColor',[0.87 0.92 0.98]);
uilabel(g,'Text',value,'FontSize',23,'FontWeight','bold','FontColor',[0.12 0.28 0.46]);
uilabel(g,'Text',label,'FontSize',12,'FontColor',[0.18 0.23 0.30]);
end
function button(parent,label,callback,color)
uibutton(parent,'Text',label,'ButtonPushedFcn',callback,'BackgroundColor',color, ...
    'FontColor','w','FontWeight','bold','FontSize',13);
end
