% Verify archived data analysis without launching a Simulink model.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
r = run_v4_research(false);
assert(r.v2Total == 60,'Unexpected archived V2 sample count');
assert(sum(r.v2.runs) == r.v2Total);
assert(sum(r.v2.successes) == 60);
assert(height(r.v2) == 6);
assert(all(r.v2.successRate >= 0 & r.v2.successRate <= 1));
assert(r.v3Total == 6 && r.v3Accepted == 6);
assert(all(r.v3.expected == r.v3.observed));
fprintf('V4 archived-evidence analysis tests PASS\n');
