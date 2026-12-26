function run_all
% Rebuilds only the synthetic products in this module.
setup_lens; check_lens;
run_baseline; run_axial_moire; run_lateral_moire;
convergence; ring_check; run_3d_steering; run_workspace; run_miniaturization;
root=setup_lens;
writetable(run_custom_path([-1 0 9;0 0 9;1 0 9;0 0 28;0 0 0]),fullfile(root,'results','custom_example.csv'));
refine_cases; run_figures; run_movies;
run_kwave_validation; run_solid; run_summary; check_outputs;
end
