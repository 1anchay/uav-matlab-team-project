% Test catalog and optional visual smoke test.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
team = v4_team_catalog();
assert(height(team)==7);
assert(isequal(team.ID,(1:7)'));
assert(team.Name(3)=="Богдан Демченко");
assert(all(strlength(team.Limitation)>0));
r = run_v4_research(false,false);
assert(r.v2Total==60 && r.v3Total==6);
fprintf('V4 dashboard data tests PASS\n');
% GUI smoke (requires MATLAB graphical session): app = run_v4_dashboard();
