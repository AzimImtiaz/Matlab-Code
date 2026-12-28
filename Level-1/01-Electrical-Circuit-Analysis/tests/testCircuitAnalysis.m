function tests = testCircuitAnalysis
%TESTCIRCUITANALYSIS Checks for Project 01 against hand calculations.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, 'src')));
t.TestData.B = {'V1',1,0,12; 'V2',3,0,6; 'I1',0,2,1; 'R1',1,2,4; 'R2',3,2,3; 'RL',2,0,6};
end

function testOhmsLawEachUnknown(t)
[V,~,~] = ohmsLaw([], 2, 5);   verifyEqual(t, V, 10);
[~,I,~] = ohmsLaw(10, [], 5);  verifyEqual(t, I, 2);
[~,~,R] = ohmsLaw(10, 2, []);  verifyEqual(t, R, 5);
end

function testSeriesParallel(t)
verifyEqual(t, seriesResistance([10 20 30]), 60);
verifyEqual(t, parallelResistance([10 20 30]), 60/11, 'RelTol', 1e-12);
verifyEqual(t, parallelResistance([10 0]), 0);          % short circuit
verifyEqual(t, parallelResistance(47), 47, 'RelTol', 1e-12);
end

function testDividersObeyKirchhoff(t)
R = [10 20 30];
verifyEqual(t, voltageDivider(12, R), [2 4 6], 'AbsTol', 1e-12);
verifyEqual(t, currentDivider(11, R), [6 3 2], 'AbsTol', 1e-12);
end

function testMeshHandSolution(t)
s = solveMesh([10 1 0; 20 1 2; 5 2 0; 15 2 0], [50; 0]);
verifyEqual(t, s.meshCurrent, [2.5; 1.25], 'AbsTol', 1e-12);
verifyEqual(t, s.kvlResidual, [0; 0], 'AbsTol', 1e-12);
end

function testNodalHandSolution(t)
s = solveNodal(t.TestData.B);
verifyEqual(t, s.nodeVoltage, [12; 8; 6], 'AbsTol', 1e-12);
end

function testKclAndPowerBalance(t)
s = solveNodal(t.TestData.B);
verifyEqual(t, kclResidual(t.TestData.B, s), zeros(3,1), 'AbsTol', 1e-12);
verifyEqual(t, sum(s.elementVoltage .* s.elementCurrent), 0, 'AbsTol', 1e-10);
end

function testMeshEqualsNodal(t)
net = {'V1',1,0,50; 'R2',1,2,10; 'R3',2,0,20; 'R4',2,3,5; 'R5',3,0,15};
m = solveMesh([10 1 0; 20 1 2; 5 2 0; 15 2 0], [50; 0]);
n = solveNodal(net);
verifyEqual(t, m.resistorCurrent, n.elementCurrent(2:5), 'AbsTol', 1e-12);
end

function testSuperposition(t)
[parts, names, total] = superposition(t.TestData.B);
verifyEqual(t, names, {'V1','V2','I1'});
verifyEqual(t, parts(2,:), [4 8/3 4/3], 'AbsTol', 1e-12);
verifyEqual(t, total, [12; 8; 6], 'AbsTol', 1e-12);
end

function testTheveninNorton(t)
eq = theveninEquivalent(t.TestData.B(1:5,:), 2, 0);
verifyEqual(t, [eq.Vth eq.Rth eq.In], [72/7 12/7 6], 'RelTol', 1e-12);
verifyEqual(t, eq.checkError, 0, 'AbsTol', 1e-12);
end

function testMaximumPower(t)
P0 = loadPower(10, 5, 5);
verifyEqual(t, P0, 5, 'RelTol', 1e-12);
verifyLessThan(t, loadPower(10, 5, [4.9 5.1]), P0);
verifyEqual(t, loadPower(10, 5, 0), 0);
end

function testInvalidInputs(t)
verifyError(t, @() ohmsLaw(1,2,3), 'CircuitSolver:ohmsLawInputs');
verifyError(t, @() ohmsLaw(1,0,[]), 'CircuitSolver:zeroCurrent');
verifyError(t, @() seriesResistance([1 -2]), 'MATLAB:validators:mustBeNonnegative');
verifyError(t, @() solveNodal({'R1',1,0,-5}), 'CircuitSolver:badResistance');
verifyError(t, @() solveNodal({'X1',1,0,5}), 'CircuitSolver:badElement');
verifyError(t, @() solveNodal({'R1',1,2,5}), 'CircuitSolver:noGround');
verifyError(t, @() solveMesh([5 3 0], 10), 'CircuitSolver:badMesh');
verifyError(t, @() superposition({'R1',1,0,5}), 'CircuitSolver:noSource');
end

function testSingularCircuits(t)
floating = {'V1',1,0,10; 'R1',1,0,5; 'R2',2,3,5};
conflict = {'V1',1,0,10; 'V2',1,0,5};
verifyError(t, @() solveNodal(floating), 'CircuitSolver:singular');
verifyError(t, @() solveNodal(conflict), 'CircuitSolver:singular');
end
