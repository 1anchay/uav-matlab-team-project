% Run in a graphical MATLAB session; verifies UI creation and data wiring.
app = run_v4_dashboard();
cleanup = onCleanup(@() delete(app.Figure));
drawnow;
assert(isvalid(app.Figure));
assert(numel(app.Tabs.Children)==4);
assert(height(app.V2Table.Data)==6 && height(app.V3Table.Data)==6);
assert(numel(app.MemberList.Items)==7);
for k = 1:7
    app.MemberList.Value = app.MemberList.Items{k};
    app.MemberList.ValueChangedFcn(app.MemberList,[]);
    assert(any(contains(string(app.MemberDetails.Value),app.Team.Name(k))));
end
fprintf('V4 dashboard GUI smoke tests PASS\n');
clear cleanup
