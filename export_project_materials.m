function out = export_project_materials()
% Export presentation materials; original evidence remains unchanged.
root=fileparts(mfilename('fullpath'));
out=fullfile(root,'results','presentation');
if ~exist(out,'dir'), mkdir(out); end
data=project_defense_data();
writetable(data.Main,fullfile(out,'matlab_results.csv'));
writetable(data.Checks,fullfile(out,'simulink_checks.csv'));
writetable(project_plan(),fullfile(out,'project_plan.csv'));
writetable(project_team_catalog(),fullfile(out,'team.csv'));
f=project_structure_figure();
exportgraphics(f,fullfile(out,'project_structure.png'),'Resolution',180);
run_v4_research(true,true);
copyfile(fullfile(root,'results','v4_research','research_dashboard.png'), ...
    fullfile(out,'research_results.png'));
fprintf('Presentation materials: %s\n',out);
end
