function report = run_v4_research(makePlots)
% Analyze archived teaching-simulation evidence; no live flight control.
if nargin < 1, makePlots = true; end
root = fileparts(mfilename('fullpath'));
folder = fullfile(root,'docs','evidence','defense_20261123');
v2Names = {'scenario','missRate','seed','status','success','replans', ...
    'discovered','minClearance','goalDistance','duration','navRMSE','cpuSeconds','error'};
v2Types = {'string','double','double','string','double','double', ...
    'double','double','double','double','double','double','string'};
v3Names = {'name','expected','observed','replans','known','clearance', ...
    'duration','accepted','error'};
v3Types = {'string','double','double','double','double','double', ...
    'double','double','string'};
v2 = readEvidenceCsv(fullfile(folder,'v2','runs.csv'),v2Names,v2Types);
v3 = readEvidenceCsv(fullfile(folder,'v3','acceptance.csv'),v3Names,v3Types);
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
if ~exist(out,'dir'), mkdir(out); end
writetable(report.v2,fullfile(out,'v2_summary.csv'));
writetable(report.v3,fullfile(out,'v3_summary.csv'));
if makePlots
    f = figure('Name','UAV V4 | Archived research evidence','NumberTitle','off');
    tiledlayout(f,2,2);
    labels = scenario + " / " + string(100*missRate) + "%";
    nexttile; bar(successRate*100); ylim([0 105]); ylabel('Observed success (%)');
    title('V2: observed outcomes'); xticks(1:numel(labels)); xticklabels(labels); xtickangle(30);
    nexttile; bar(medianRMSE); ylabel('Median RMSE (m)'); title('V2: estimation error');
    xticks(1:numel(labels)); xticklabels(labels); xtickangle(30);
    nexttile; bar(medianCPU); ylabel('Median CPU time (s)'); title('V2: runtime');
    xticks(1:numel(labels)); xticklabels(labels); xtickangle(30);
    nexttile; bar([v3.expected v3.observed]); title('V3: expected vs observed status');
    xticks(1:height(v3)); xticklabels(v3.name); xtickangle(30); legend('Expected','Observed');
    exportgraphics(f,fullfile(out,'research_dashboard.png'),'Resolution',150);
end
fprintf('Archived evidence summaries saved to %s\n',out);
end

function data = readEvidenceCsv(filename,names,types)
% Specify the schema instead of relying on automatic CSV detection.
fid = fopen(filename,'rt','n','UTF-8');
if fid < 0
    error('UAV4:EvidenceMissing','Cannot open evidence file: %s',filename);
end
cleanup = onCleanup(@() fclose(fid));
header = fgetl(fid);
if ~ischar(header)
    error('UAV4:EvidenceEmpty','Evidence file is empty: %s',filename);
end
header = strtrim(erase(header,char(65279)));
actual = strtrim(strsplit(header,',','CollapseDelimiters',false));
if ~isequal(actual,names)
    error('UAV4:EvidenceHeader','Unexpected CSV header in %s. Found: %s. Expected: %s', ...
        filename,header,strjoin(names,','));
end
clear cleanup
opts = delimitedTextImportOptions('NumVariables',numel(names));
opts.Delimiter = ',';
opts.DataLines = [2 Inf];
opts.VariableNames = names;
opts.VariableTypes = types;
opts.ExtraColumnsRule = 'error';
opts.EmptyLineRule = 'skip';
opts.ConsecutiveDelimitersRule = 'split';
opts.LeadingDelimitersRule = 'keep';
opts.TrailingDelimitersRule = 'keep';
opts.ImportErrorRule = 'error';
data = readtable(filename,opts);
end
