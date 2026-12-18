function result = ice_dump_post_run(s)
% Log raw VSX/HAL observations and a separate sequence verdict.
% With no arguments read the base workspace and HAL. A scalar struct replays
% an offline snapshot without touching the base workspace or vendor APIs.
    live = nargin == 0;
    if live
        s = struct();
        for name = {'icePresetState','P','TPC','isHwInFaultState','vsExit'}
            key = name{1};
            if evalin('base', sprintf('exist(''%s'',''var'')', key))
                s.(key) = evalin('base', key);
            end
        end
    else
        validateattributes(s, {'struct'}, {'scalar'});
        fprintf('[REPLAY] offline snapshot\n');
    end

    st = localField(s, 'icePresetState', struct());
    tpc = localField(s, 'TPC', struct());
    pid = localField(st, 'presetId', 'N/A');
    if ~(ischar(pid) && isrow(pid)) && ~(isstring(pid) && isscalar(pid))
        pid = 'N/A';
    end
    endR = localNumber(st, 'endReached', -1);
    bCnt = localNumber(st, 'batchCount', -1);
    frzObs = localNumber(st, 'freezeObserved', -1);
    maxHv = localNumber(st, 'maxHvObserved', NaN);
    simChg = localNumber(st, 'simModeChanged', -1);
    hwFault = localNumber(s, 'isHwInFaultState', -1);
    vExit = localNumber(s, 'vsExit', -1);
    hvNow = localNumber(tpc, 'hv', NaN);
    hvLim = localNumber(tpc, 'highVoltageLimit', NaN);
    hvMax = localNumber(tpc, 'maxHighVoltage', NaN);
    expected = localNumber(localField(s, 'P', struct()), 'numBatches', -1);

    fprintf('[POST] id=%s | hwFault=%d | vsExit=%d | endReached=%d | batches=%d | freezeObs=%d | simChg=%d | hv=%.2f/%.2f (max %.1f V) | maxHvObs=%.2f V\n', ...
        pid, hwFault, vExit, endR, bCnt, frzObs, simChg, hvNow, hvLim, hvMax, maxHv);

    if live
        [s, vf] = localReadFaults(s);
    end
    % isHwInFaultState reflects the runAcq catch path only. A nonempty
    % historical cache alone cannot establish a fault in this run.
    isNone = localNumber(s, 'isNone', -1);
    count = localNumber(s, 'numFaults', -1);
    cached = localNumber(s, 'numCached', -1);
    current = localNumber(s, 'numCurrent', -1);
    hasFaults = localNumber(s, 'hasFaults', -1);
    errOccurred = localNumber(s, 'errOccurred', -1);
    numErr = localNumber(s, 'numErr', -1);
    if hwFault > 0 || isNone == 0 || count > 0 || hasFaults > 0 || ...
            current > 0 || errOccurred > 0 || numErr > 0
        status = 'FAULT';
    elseif endR == 0 || (expected > 0 && bCnt >= 0 && bCnt ~= expected)
        status = 'INCOMPLETE';
    elseif endR == 1 && vExit == 1 && expected > 0 && bCnt == expected && ...
            simChg == 0 && hwFault == 0 && isNone == 1 && count == 0 && cached <= 0
        status = 'COMPLETED';
    else
        status = 'UNKNOWN';
    end
    fprintf(['[RESULT] status=%s | hwFault=%d | isNone=%d | numFaults=%d | ' ...
        'hasFaults=%d | numCurrent=%d | numCached=%d | errOccurred=%d | numErr=%d | ' ...
        'endReached=%d | batches=%d/%d | simChg=%d\n'], status, hwFault, isNone, ...
        count, hasFaults, current, cached, errOccurred, numErr, endR, bCnt, expected, simChg);
    % Keep the verdict even when a native fault-detail query fails.
    if live
        localReadDetails(s, vf);
    end
    if nargout > 0
        result = struct('status',status,'observations',s);
    end
end

function value = localField(s, name, fallback)
    if isstruct(s) && ~isempty(s) && isfield(s,name) && ~isempty(s(1).(name))
        value = s(1).(name);
    else
        value = fallback;
    end
end

function value = localNumber(s, name, fallback)
    value = localField(s, name, fallback);
    if (isnumeric(value) || islogical(value)) && isscalar(value) && isreal(value) && isfinite(value)
        value = double(value);
    else
        value = fallback;
    end
end

function [s, vf] = localReadFaults(s)
    vf = [];
    try
        fc = com.verasonics.hal.hardware.Hardware.getFaultCondition();
        fcStr = localToChar(fc);
        isNone = double(fc == com.verasonics.hal.hardware.FaultConditionResult.none);
        s.isNone = isNone;
        fprintf('[FAULT_COND] faultCondition=%s | isNone=%d\n', fcStr, isNone);
    catch ME
        fprintf('[FAULT_COND] unavailable (%s)\n', localToChar(ME.message));
    end

    try
        nf = double(com.verasonics.hal.faults.Faults.getNumberOfFaults());
        s.numFaults = nf;
        fprintf('[FAULT] numFaults=%d\n', nf);
    catch ME
        fprintf('[FAULT] query failed (%s)\n', localToChar(ME.message));
    end

    try
        vObj = com.verasonics.hal.hardware.Hardware.getVantageObject();
        if ~isempty(vObj)
            jv = vObj.getJVantage();
            vf = jv.faults();
            hasF = double(vf.hasFaults());
            s.hasFaults = hasF;
            numF = double(vf.getNumFaults());
            s.numCurrent = numF;
            numCached = double(vf.getNumCachedFaults());
            s.numCached = numCached;
            fprintf('[FAULT_VF] hasFaults=%d | numFaults=%d | numCached=%d\n', hasF, numF, numCached);
        else
            fprintf('[FAULT_VF] getVantageObject returned empty\n');
        end
    catch ME
        fprintf('[FAULT_VF] unavailable (%s)\n', localToChar(ME.message));
    end

    try
        if evalin('base', 'exist(''hwEventHandler'',''var'')')
            h = evalin('base', 'hwEventHandler');
            errOcc = double(h.didErrorEventOccur());
            s.errOccurred = errOcc;
            nErr = double(h.getNumErrorEvents());
            s.numErr = nErr;
            warnOcc = double(h.didWarnEventOccur());
            nWarn = double(h.getNumWarnEvents());
            fprintf('[HW_EVT] errOccurred=%d | numErr=%d | warnOccurred=%d | numWarn=%d\n', ...
                errOcc, nErr, warnOcc, nWarn);
            if nErr > 0
                for k = 1:nErr
                    try
                        ev = h.getErrorEventAtIndex(k - 1);
                        fprintf('[HW_EVT_ERR] #%d: %s\n', k, localToChar(ev));
                    catch ME_ev
                        fprintf('[HW_EVT_ERR] #%d unavailable (%s)\n', k, localToChar(ME_ev.message));
                    end
                end
            end
        else
            fprintf('[HW_EVT] hwEventHandler not present in base workspace\n');
        end
    catch ME
        fprintf('[HW_EVT] query failed (%s)\n', localToChar(ME.message));
    end
end

function localReadDetails(s, vf)
    if localNumber(s, 'numFaults', 0) > 0
        try
            localDumpFaultObj('FAULT_FIRST', com.verasonics.hal.faults.Faults.getFirstFault());
        catch ME
            fprintf('[FAULT_FIRST] unavailable (%s)\n', localToChar(ME.message));
        end
    end
    numCurrent = localNumber(s, 'numCurrent', 0);
    if ~isempty(vf) && numCurrent > 0
        try
            localDumpFaultObj('FAULT_LAST', vf.getLastFault());
        catch ME
            fprintf('[FAULT_LAST] unavailable (%s)\n', localToChar(ME.message));
        end
        for idx = 0:min(numCurrent, 10)-1
            try
                localDumpFaultObj(sprintf('FAULT_IDX_%d', idx), vf.getFaultAtIndex(idx));
            catch ME
                fprintf('[FAULT_IDX_%d] unavailable (%s)\n', idx, localToChar(ME.message));
            end
        end
    end

    try
        vObj = com.verasonics.hal.hardware.Hardware.getVantageObject();
        if ~isempty(vObj)
            jv = vObj.getJVantage();
            pc = jv.boards().tpcBoard().powerController();
            vOff = double(pc.isVoltageOff());
            busV = double(pc.filteredBusVoltageValue(false));
            fprintf('[TPC_BUS] isVoltageOff=%d | filteredBusV=%.2f V\n', vOff, busV);
        end
    catch ME
        fprintf('[TPC_BUS] unavailable (%s)\n', localToChar(ME.message));
    end

    try
        [c, selected, pid] = vsv.vsx.getConnectorInfo();
        for k = 1:numel(pid)
            fprintf('[POST_PROBE] conn%d connected=%d | selected=%d | probeId=%d (0x%X)\n', ...
                k, c(k), selected(k), pid(k), pid(k));
        end
    catch ME
        fprintf('[POST_PROBE] unavailable (%s)\n', localToChar(ME.message));
    end
end

function str = localToChar(val)
% localToChar  Safely convert MATLAB enums, strings, Java objects, or multi-line text to a single-line char vector.
    if isempty(val)
        str = '<empty>';
        return;
    end
    try
        str = char(val);
    catch
        try
            str = char(string(val));
        catch
            try
                str = char(val.toString());
            catch
                try
                    str = strtrim(evalc('disp(val)'));
                catch
                    str = class(val);
                end
            end
        end
    end
    if size(str, 1) > 1
        rows = cellstr(str);
        str = char(strjoin(rows, ' | '));
    end
    str = strtrim(regexprep(str, '[\r\n]+', ' | '));
end

function localDumpFaultObj(tag, fObj)
% localDumpFaultObj  Extract FaultId and report text from com.vsv.hal.Fault safely.
    if isempty(fObj)
        fprintf('[%s] <empty>\n', tag);
        return;
    end
    idStr = '<no-id>';
    try
        idStr = localToChar(fObj.id());
    catch
    end
    repStr = '';
    try
        repStr = localToChar(fObj.getReports());
    catch
        try
            if isprop(fObj, 'faultReport') || isfield(fObj, 'faultReport')
                repStr = localToChar(fObj.faultReport);
            end
        catch
        end
    end
    if isempty(repStr)
        repStr = localToChar(fObj);
    end
    fprintf('[%s] id=%s | reports=%s\n', tag, idStr, repStr);
end
