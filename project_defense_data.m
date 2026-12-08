function data = project_defense_data()
% Localized read-only presentation of two distinct archival experiments.
r = run_v4_research(false,false);
main = r.v2;
main.scenario(main.scenario=="unexpected") = "Карта 1";
main.scenario(main.scenario=="two_unknown") = "Карта 2";
data.Main = table(main.scenario,100*main.missRate,main.runs,main.successes, ...
    100*main.successRate,main.medianRMSE,main.medianCPU, ...
    'VariableNames',{'Scenario','MissPercent','Runs','Successes','SuccessPercent','RMSE','CPU'});
checks = r.v3;
names = ["Базовый сценарий";"Два объекта";"Столкновение при старте"; ...
    "Критический заряд";"Некорректные данные";"Цель при старте"];
keys = ["baseline";"two_unknown";"collision_at_start";"critical_battery";"invalid_state";"goal_at_start"];
[found,idx] = ismember(checks.name,keys);
assert(all(found),'Unknown archived case name');
states = ["Цель достигнута";"Столкновение";"Низкий заряд";"Ошибка данных"];
assert(all(ismember(checks.expected,1:4)) && all(ismember(checks.observed,1:4)));
status = repmat("Не принято",height(checks),1);
status(checks.accepted==1) = "Принято";
data.Checks = table(names(idx),states(checks.expected),states(checks.observed),status, ...
    'VariableNames',{'Scenario','Expected','Observed','Status'});
data.Report = r;
data.Date = "23.11.2026";
end
