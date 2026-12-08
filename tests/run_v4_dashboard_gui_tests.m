% Graphical smoke test for the unified presentation interface.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
run(fullfile(root,'tests','run_project_dashboard_tests.m'));
app=run_project_dashboard();
cleanup=onCleanup(@() delete(app.Figure));
drawnow;
assert(isvalid(app.Figure));
assert(numel(app.Tabs.Children)==6);
assert(height(app.V2Table.Data)==6 && height(app.V3Table.Data)==6);
assert(height(app.PlanTable.Data)==7 && numel(app.MemberList.Items)==7);
for k=1:7
    app.MemberList.Value=app.MemberList.Items{k};
    app.MemberList.ValueChangedFcn(app.MemberList,[]);
    assert(string(app.MemberName.Text)==app.Team.Name(k));
    assert(any(contains(string(app.MemberDetails.Value),app.Team.Name(k))));
end
for k=1:numel(app.Tabs.Children)
    app.Tabs.SelectedTab=app.Tabs.Children(k);
    drawnow;
end
fprintf('Project dashboard GUI smoke tests PASS\n');
clear cleanup
