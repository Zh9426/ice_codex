function tests = test_ice_dump_post_run
% Offline snapshots. No vendor installation or hardware is required.
tests = functiontests(localfunctions);
end

function setupOnce(t)
root = fileparts(fileparts(mfilename('fullpath')));
t.applyFixture(matlab.unittest.fixtures.PathFixture( ...
    fullfile(root,'verasonics','curing_mode','diagnostics')));
t.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root,'scripts')));
end

function s = completedSnapshot()
s.icePresetState = struct('presetId','synthetic','endReached',true, ...
    'batchCount',5,'freezeObserved',false,'simModeChanged',false,'maxHvObserved',1.6);
s.P = struct('numBatches',5);
s.TPC = struct('hv',1.6,'highVoltageLimit',35,'maxHighVoltage',35);
s.isHwInFaultState = false;
s.vsExit = true;
s.isNone = 1;
s.numFaults = 0;
end

function testMissingVoltageLimit(t)
s = completedSnapshot();
s.TPC = rmfield(s.TPC,'highVoltageLimit');
log = evalc('r = ice_dump_post_run(s);');
verifySubstring(t,log,'hv=1.60/NaN (max 35.0 V)');
verifySubstring(t,log,'[RESULT] status=COMPLETED');
verifyEqual(t,r.status,'COMPLETED');
end

function testPartialWorkspace(t)
for tpc = {[], struct(), struct('hv',[],'highVoltageLimit',[]), struct('hv',[1 2])}
    s = struct('TPC',tpc{1},'icePresetState',struct('batchCount',1)); %#ok<NASGU> used by evalc
    log = evalc('r = ice_dump_post_run(s);');
    verifySubstring(t,log,'hv=NaN/NaN (max NaN V)');
    verifyEqual(t,r.status,'UNKNOWN');
end
end

function testContradictoryFaultFlags(t)
s = completedSnapshot();
s.isNone = 0;
s.numFaults = 1;
s.TPC = rmfield(s.TPC,'highVoltageLimit');
log = evalc('r = ice_dump_post_run(s);');
verifySubstring(t,log,'[RESULT] status=FAULT | hwFault=0 | isNone=0 | numFaults=1');
verifyEqual(t,r.status,'FAULT');
verifyFalse(t,r.observations.isHwInFaultState);
end

function testEachFaultSourceOverridesEndMarker(t)
for key = ["isHwInFaultState","isNone","numFaults","hasFaults","numCurrent","errOccurred","numErr"]
    s = completedSnapshot();
    s.(key) = double(key ~= "isNone");
    r = ice_dump_post_run(s);
    verifyEqual(t,r.status,'FAULT',char(key));
end
end

function testIncompleteAndUnknownStates(t)
s = completedSnapshot();
s.vsExit = false;
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'UNKNOWN');
s = completedSnapshot();
s.icePresetState.endReached = false;
s.icePresetState.freezeObserved = true;
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'INCOMPLETE');
s = completedSnapshot();
s.icePresetState.batchCount = 4;
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'INCOMPLETE');
s = completedSnapshot();
s.numCached = 1;
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'UNKNOWN');
s = rmfield(completedSnapshot(),{'isNone','numFaults'});
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'UNKNOWN');
s = completedSnapshot();
s.icePresetState.simModeChanged = true;
r = ice_dump_post_run(s);
verifyEqual(t,r.status,'UNKNOWN');
end

function testReplayBenchArchive(t)
runs = replay_ice_tpc_logs();
verifyEqual(t,height(runs),126);
verifyEqual(t,nnz(runs.HasPost),33);
verifyEqual(t,nnz(runs.Status=="FAULT"),18);
verifyEqual(t,nnz(runs.Status=="FAULT" & runs.HwFault==0),16);
verifyEqual(t,nnz(runs.Status=="INCOMPLETE"),11);
verifyEqual(t,nnz(runs.Status=="UNKNOWN"),2);
verifyEqual(t,nnz(runs.Status=="COMPLETED"),2);
verifyEqual(t,nnz(runs.Status=="END_ONLY"),93);
tpc = runs(runs.BusWord=="0x013E2000" & runs.FirstId=="tpc",:);
verifyEqual(t,tpc.Status,["FAULT";"FAULT"]);
verifyEqual(t,tpc.HwFault,[0;1]);
verifyEqual(t,tpc.SetV,[25;9]);
verifyEqual(t,tpc.PriUs,[590;55]);
verifyEqual(t,tpc.Batches,[1;0]);
verifyEqual(t,tpc.FilteredBusV,[1.48;1.50]);
verifyEqual(t,nnz(runs.TimingWarning & runs.HasEnd),53);
verifyEqual(t,nnz(runs.TimingWarning & ~runs.HasEnd),16);
end
