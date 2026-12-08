function report = run_v4_research(makePlots,exportFiles)
% Analyze archived teaching-simulation evidence; no live flight control.
if nargin < 1, makePlots = true; end
if nargin < 2, exportFiles = makePlots; end
root = fileparts(mfilename('fullpath'));
[v2,v3] = archivedEvidence();
assert(all(ismember(v2.success,[0 1])) && all(ismember(v3.accepted,[0 1])), ...
    'V4: invalid success/accepted flags in evidence CSV.');
assert(all(~ismissing(v2.scenario)) && all(isfinite(v2.missRate)), ...
    'V4: missing scenario or missRate in V2 evidence.');
[g,scenario,missRate] = findgroups(v2.scenario,v2.missRate);
runs = splitapply(@numel,v2.success,g);
successes = splitapply(@sum,v2.success,g);
successRate = successes./runs;
medianRMSE = splitapply(@(x) median(x,'omitnan'),v2.navRMSE,g);
medianCPU = splitapply(@(x) median(x,'omitnan'),v2.cpuSeconds,g);
report.v2 = table(scenario,missRate,runs,successes,successRate,medianRMSE,medianCPU);
report.v3 = v3(:,{'name','expected','observed','accepted'});
report.v2Total = height(v2);
report.v3Total = height(v3);
report.v3Accepted = sum(v3.accepted);
report.source = 'Archived simulation evidence, 2026-11-23; not a fresh run';
disp(report.source);
disp(report.v2);
disp(report.v3);
out = fullfile(root,'results','v4_research');
if exportFiles
    if ~exist(out,'dir'), mkdir(out); end
    writetable(report.v2,fullfile(out,'v2_summary.csv'));
    writetable(report.v3,fullfile(out,'v3_summary.csv'));
end
if makePlots
    f = figure('Name','БПЛА — результаты моделирования', ...
        'NumberTitle','off','Color','w','Position',[100 100 1200 760]);
    layout = tiledlayout(f,2,2,'TileSpacing','compact','Padding','compact');
    title(layout,'Результаты учебного моделирования • 23.11.2026', ...
        'FontSize',15,'FontWeight','bold','Color',[0.15 0.15 0.15]);
    shortNames = scenario;
    shortNames(scenario=="unexpected") = "Карта 1";
    shortNames(scenario=="two_unknown") = "Карта 2";
    labels = shortNames + " / " + string(100*missRate) + "%";
    ax = nexttile(layout);
    barh(ax,successRate*100,'FaceColor',[0.20 0.50 0.75]);
    xlim(ax,[0 110]); xlabel(ax,'Доля достигнутых целей, %');
    title(ax,'MATLAB — достижение цели');
    formatAxis(ax,labels);
    ax = nexttile(layout);
    barh(ax,medianRMSE,'FaceColor',[0.20 0.50 0.75]);
    xlabel(ax,'Медиана RMSE, м'); title(ax,'MATLAB — погрешность оценки');
    formatAxis(ax,labels);
    ax = nexttile(layout);
    barh(ax,medianCPU,'FaceColor',[0.20 0.50 0.75]);
    xlabel(ax,'Медианное время, с'); title(ax,'MATLAB — время вычисления');
    formatAxis(ax,labels);
    ax = nexttile(layout);
    b = barh(ax,[v3.expected v3.observed],'grouped');
    b(1).FaceColor = [0.20 0.50 0.75];
    b(2).FaceColor = [0.88 0.53 0.19];
    xlabel(ax,'Код итогового состояния'); title(ax,'Simulink — проверка исходов');
    xticks(ax,0:4); xlim(ax,[0 4.5]);
    caseLabels = ["Базовый";"Два объекта";"Столкновение"; ...
        "Крит. заряд";"Ошибка данных";"Цель при старте"];
    formatAxis(ax,caseLabels);
    legend(ax,{'Ожидание','Факт'},'Location','southoutside', ...
        'Orientation','horizontal','Color','w','TextColor',[0.15 0.15 0.15]);
    if exportFiles
        exportgraphics(f,fullfile(out,'research_dashboard.png'),'Resolution',180);
    end
end
if exportFiles
    fprintf('Archived evidence summaries saved to %s\n',out);
else
    fprintf('Archived evidence analyzed; disk export disabled.\n');
end
end


function formatAxis(ax,labels)
ax.YTick = 1:numel(labels);
ax.YTickLabel = labels;
ax.YDir = 'reverse';
ax.TickLabelInterpreter = 'none';
ax.FontSize = 11;
ax.Color = 'w';
ax.XColor = [0.15 0.15 0.15];
ax.YColor = [0.15 0.15 0.15];
ax.Title.Color = [0.15 0.15 0.15];
ax.XLabel.Color = [0.15 0.15 0.15];
grid(ax,'on');
ax.YGrid = 'off';
box(ax,'off');
end


function [v2,v3] = archivedEvidence()
% Read-only projection of the original GitHub CSV records, embedded verbatim.
% V2 source blob: ffb229565bf6109d44cf7ee2d5aac358727f77a9
% V3 source blob: ea1ac6da4cf45cffc163100b8fb1ecd944250a74
% Numeric literals retain the original recorded decimal representation.
% No CSV or MATLAB Drive file access is required for this analysis.
scenario = [
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "unexpected";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
    "two_unknown";
];
v2Data = [
    0 1 0.169497361992452 0.481023;
    0 1 0.175858974475377 0.449256;
    0 1 0.168126309479426 0.42026;
    0 1 0.166296934149007 0.449871;
    0 1 0.16410048366025 0.424329;
    0 1 0.168656025558034 0.428988;
    0 1 0.16330897054009 0.442352;
    0 1 0.169536136069638 0.445596;
    0 1 0.173907996389814 0.448024;
    0 1 0.168907229901874 0.434687;
    0.15 1 0.169497361992452 0.429174;
    0.15 1 0.175858974475377 0.456487;
    0.15 1 0.168126309479426 0.445726;
    0.15 1 0.166296934149007 0.46367;
    0.15 1 0.16410048366025 0.417326;
    0.15 1 0.168656025558034 0.435239;
    0.15 1 0.16330897054009 0.423417;
    0.15 1 0.169536136069638 0.431789;
    0.15 1 0.174081900392643 0.430484;
    0.15 1 0.168907229901874 0.448614;
    0.35 1 0.169497361992452 0.439606;
    0.35 1 0.175858974475377 0.431182;
    0.35 1 0.168126309479426 0.434284;
    0.35 1 0.166404151497339 0.438407;
    0.35 1 0.16410048366025 0.419102;
    0.35 1 0.168656025558034 0.423378;
    0.35 1 0.16330897054009 0.449781;
    0.35 1 0.169556618807188 0.436846;
    0.35 1 0.174081900392643 0.426996;
    0.35 1 0.168907229901874 0.450811;
    0 1 0.167981905723612 0.46241;
    0 1 0.17884956988142 0.438233;
    0 1 0.166612087500261 0.459083;
    0 1 0.169536861653694 0.43991;
    0 1 0.173606592970616 0.452384;
    0 1 0.175657980415318 0.446561;
    0 1 0.160944213803869 0.444845;
    0 1 0.165355771178824 0.440257;
    0 1 0.168724808947285 0.461841;
    0 1 0.161192439777945 0.457087;
    0.15 1 0.167981905723612 0.446763;
    0.15 1 0.17884956988142 0.443373;
    0.15 1 0.166612087500261 0.462547;
    0.15 1 0.169536861653694 0.453285;
    0.15 1 0.173606592970616 0.438519;
    0.15 1 0.175693181921574 0.430398;
    0.15 1 0.160944213803869 0.426891;
    0.15 1 0.165305283340407 0.448402;
    0.15 1 0.168724808947285 0.440736;
    0.15 1 0.161192439777945 0.435657;
    0.35 1 0.167981905723612 0.448907;
    0.35 1 0.17884956988142 0.430934;
    0.35 1 0.166612087500261 0.443106;
    0.35 1 0.169536861653694 0.460325;
    0.35 1 0.175397986680672 0.449418;
    0.35 1 0.1754911628474 0.444805;
    0.35 1 0.160944213803869 0.438719;
    0.35 1 0.164738722595946 0.443444;
    0.35 1 0.169655780646216 0.453682;
    0.35 1 0.161192439777945 0.451671;
];
v2 = table(scenario,v2Data(:,1),v2Data(:,2),v2Data(:,3),v2Data(:,4), ...
    'VariableNames',{'scenario','missRate','success','navRMSE','cpuSeconds'});
names = [
    "baseline";
    "two_unknown";
    "collision_at_start";
    "critical_battery";
    "invalid_state";
    "goal_at_start";
];
v3Data = [
    1 1 1;
    1 1 1;
    2 2 1;
    3 3 1;
    4 4 1;
    1 1 1;
];
v3 = table(names,v3Data(:,1),v3Data(:,2),v3Data(:,3), ...
    'VariableNames',{'name','expected','observed','accepted'});
end
