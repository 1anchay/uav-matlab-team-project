function app = run_v4_dashboard()
% Read-only presentation of archived simulation results; no live control.
report = run_v4_research(false,false);
team = v4_team_catalog();
f = uifigure('Name','UAV V4 Research Edition','Position',[80 80 1100 690], ...
    'Color',[0.95 0.96 0.98]);
if isprop(f,'Theme'), f.Theme = 'light'; end
f.Color = [0.95 0.96 0.98];
main = uigridlayout(f,[3 1],'RowHeight',{56,'1x',30},'Padding',[16 12 16 12], ...
    'BackgroundColor',[0.95 0.96 0.98]);
uilabel(main,'Text','UAV V4 | Учебный исследовательский комплекс', ...
    'FontSize',22,'FontWeight','bold','FontColor',[0.12 0.19 0.30]);
tabs = uitabgroup(main);
overview = uitab(tabs,'Title','Обзор');
people = uitab(tabs,'Title','Команда и подсистемы');
results = uitab(tabs,'Title','Архивные результаты');
method = uitab(tabs,'Title','Методика и ограничения');
uilabel(main,'Text','Архив от 23.11.2026 • Не новый полётный эксперимент', ...
    'FontColor',[0.30 0.36 0.43]);
g = uigridlayout(overview,[6 2],'RowHeight',{32,75,75,'1x',48,44}, ...
    'ColumnWidth',{'1x','1x'},'Padding',[18 18 18 18]);
intro = uilabel(g,'Text','Модельно-ориентированное проектирование в MATLAB / Simulink', ...
    'FontSize',16,'FontWeight','bold'); intro.Layout.Column=[1 2];
metric(g,'7 подсистем','Семь участников');
metric(g,sprintf('%d записей V2',report.v2Total),'Архив экспериментов');
metric(g,sprintf('%d / %d',sum(report.v2.successes),report.v2Total),'Наблюдаемые достижения цели V2');
metric(g,sprintf('%d / %d',report.v3Accepted,report.v3Total),'Совпадения ожидаемых исходов V3');
summary = uipanel(g,'Title','Что демонстрирует проект','FontWeight','bold');
summary.Layout.Column = [1 2];
sg = uigridlayout(summary,[4 2],'RowHeight',{26,26,26,'1x'}, ...
    'ColumnWidth',{95,'1x'},'Padding',[10 8 10 8]);
uilabel(sg,'Text','V2 | MATLAB','FontWeight','bold');
uilabel(sg,'Text','Архивная серия: 60 записей, 6 групп.');
uilabel(sg,'Text','V3 | Simulink','FontWeight','bold');
uilabel(sg,'Text','Семь персональных и две общие модели; 6 архивных проверок.');
uilabel(sg,'Text','V4 | Анализ','FontWeight','bold');
uilabel(sg,'Text','Сводные таблицы, графики и материалы для защиты.');
note = uilabel(sg,'Text','Учебная модель. Архивные показатели не являются новыми полётными испытаниями или гарантией безопасности.','WordWrap','on');
note.Layout.Column = [1 2];
uibutton(g,'Text','Семь подсистем','ButtonPushedFcn',@(~,~) selectTab(people));
uibutton(g,'Text','Таблицы результатов','ButtonPushedFcn',@(~,~) selectTab(results));
btn = uibutton(g,'Text','Открыть исследовательские графики','FontWeight','bold', ...
    'BackgroundColor',[0.15 0.34 0.56],'FontColor',[1 1 1], ...
    'ButtonPushedFcn',@(~,~) run_v4_research(true,false)); btn.Layout.Column=[1 2];
p = uigridlayout(people,[1 2],'ColumnWidth',{300,'1x'},'Padding',[12 12 12 12]);
items = compose('%02d | %s',team.ID,team.Name);
choice = uilistbox(p,'Items',cellstr(items),'Value',char(items(1)));
detail = uitextarea(p,'Editable','off','FontSize',15);
choice.ValueChangedFcn = @(src,~) showMember(src.Value);
showMember(choice.Value);
q = uigridlayout(results,[5 1],'RowHeight',{28,'1x',28,'1x',44},'Padding',[12 12 12 12]);
uilabel(q,'Text','V2 — групповые показатели архивных экспериментов','FontWeight','bold');
v2table = uitable(q,'Data',report.v2,'ColumnName',{'Сценарий','Пропуски','Прогоны','Успехи','Доля','RMSE, м','CPU, с'});
uilabel(q,'Text','V3 — ожидаемые и наблюдаемые коды','FontWeight','bold');
v3table = uitable(q,'Data',report.v3,'ColumnName',{'Испытание','Ожидание','Факт','Принято'});
uibutton(q,'Text','Экспорт архивных таблиц и графиков','ButtonPushedFcn',@exportReport);
m = uigridlayout(method,[1 1],'Padding',[12 12 12 12]);
uitextarea(m,'Editable','off','FontSize',14,'Value',{ ...
    'МЕТОДИКА';'V2: 2 фиксированные карты, 3 уровня пропуска измерений, 10 записей в группе.'; ...
    'Доля успеха = число наблюдаемых успехов / число прогонов.'; ...
    'RMSE — среднеквадратичная погрешность; в отчёте приведены медианы по группам.'; ...
    'CPU — время вычисления симуляции, а не время полёта.'; ...
    ''; 'V3: 6 испытаний с заранее заданными ожидаемыми кодами.'; ...
    '1 — цель достигнута; 2 — столкновение; 3 — низкий заряд; 4 — некорректное состояние.'; ...
    'Успешное распознавание ошибки не является успешным полётом.'; ...
    ''; 'ОГРАНИЧЕНИЯ'; 'Повторно использованные seed ограничивают статистическую независимость.'; ...
    'V2 и V3 — разные модели. Не объединять их результаты в одну выборку.'; ...
    'Двумерная учебная модель не подтверждает безопасность физического аппарата.'});
app = struct('Figure',f,'Tabs',tabs,'Team',team,'Report',report, ...
    'V2Table',v2table,'V3Table',v3table,'MemberList',choice,'MemberDetails',detail);
    function selectTab(target)
        tabs.SelectedTab = target;
    end
    function showMember(value)
        k = find(items == string(value),1);
        if isempty(k), return; end
        detail.Value = cellstr([team.Name(k);team.Module(k);"";"Назначение";team.Description(k); ...
            "";"Ограничение";team.Limitation(k);"";"Индивидуальный отчёт";team.ResearchTask(k)]);
    end
    function exportReport(~,~)
        try
            run_v4_research(true,true);
            uialert(f,'Экспорт завершён: results/v4_research','Готово','Icon','success');
        catch ME
            uialert(f,ME.message,'Ошибка экспорта');
        end
    end
end
function metric(parent,value,label)
g = uigridlayout(parent,[2 1],'RowHeight',{30,22},'Padding',[10 6 10 6], ...
    'BackgroundColor',[0.89 0.92 0.96]);
uilabel(g,'Text',value,'FontSize',19,'FontWeight','bold','FontColor',[0.12 0.28 0.46]);
uilabel(g,'Text',label,'FontColor',[0.18 0.23 0.30]);
end
