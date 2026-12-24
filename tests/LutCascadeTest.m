classdef LutCascadeTest < matlab.unittest.TestCase

    methods (TestClassSetup)
        function setupPaths(~)
            add_project_paths();
        end
    end

    methods (Test)
        function tableMatchesFisAtBreakpoints(tc)
            for file = ["linear_angle.fis" "linear_position.fis"]
                fis = readfis(file);
                t = build_fis_table(fis, 9);
                [i, j] = ndgrid(1:9, 1:9);
                expected = reshape(evalfis(fis, [t.bp1(i(:))' t.bp2(j(:))']), 9, 9);
                tc.verifyEqual(t.table, expected, 'AbsTol', 1e-12);
            end
        end

        function tableFollowsFisChanges(tc)
            fis = readfis("linear_angle.fis");
            a = build_fis_table(fis, 9);
            fis.Outputs(1).MembershipFunctions(5).Parameters = [0 20 30];
            b = build_fis_table(fis, 9);
            [i, j] = ndgrid(1:9, 1:9);
            expected = reshape(evalfis(fis, [b.bp1(i(:))' b.bp2(j(:))']), 9, 9);
            tc.verifyEqual(b.table, expected, 'AbsTol', 1e-12);
            tc.verifyNotEqual(b.table, a.table);
            tc.verifySize(build_fis_table(fis, 5).table, [5 5]);
        end

        function tooFewGridPointsRejected(tc)
            tc.verifyError(@() build_fis_table(readfis("linear_angle.fis"), 1), ...
                'MATLAB:validators:mustBeGreaterThanOrEqual');
        end

        function tracksFuzzyCascade(tc)
            cfg = sim_config("linear");
            f = run_simulation(cfg);
            cfg.controller.name = "lut_cascade";
            l = run_simulation(cfg);
            [tl, k] = unique(l.t);
            tc.verifyLessThanOrEqual(max(abs(interp1(tl, l.pos(k), f.t) - f.pos)), 0.01);
        end

        function meetsStepTargets(tc)
            r = run_simulation(lut_cfg());
            m = step_metrics(r.t, r.pos, r.pos_ref, r.fallen);
            tc.verifyFalse(m.unstable);
            tc.verifyLessThanOrEqual(m.overshoot, 10);
            tc.verifyLessThanOrEqual(m.settling_time, 7);
            tc.verifyLessThanOrEqual(m.ess, 0.01);
            tc.verifyLessThanOrEqual(max(abs(r.u_cmd)), 20);
            tc.verifyLessThanOrEqual(max(abs(r.angle)), 0.35);
        end

        function negativeStepMirrors(tc)
            cfg = lut_cfg();
            a = run_simulation(cfg);
            cfg.reference.amplitude = -1;
            b = run_simulation(cfg);
            [tb, ib] = unique(b.t);
            tc.verifyEqual(interp1(tb, b.pos(ib), a.t), -a.pos, 'AbsTol', 1e-3);
        end

        function resolutionStudyWritesTable(tc)
            folder = tc.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            T = lut_resolution_study(folder, [5 33]);
            tc.verifyEqual(height(T), 2);
            tc.verifyLessThan(T.MaxPosDiff_m(2), T.MaxPosDiff_m(1));
            tc.verifyTrue(isfile(fullfile(folder, 'lut_resolution.csv')));
            tc.verifyTrue(isfile(fullfile(folder, 'lut_resolution.png')));
        end
    end
end

function cfg = lut_cfg()
cfg = sim_config("linear");
cfg.controller.name = "lut_cascade";
end
