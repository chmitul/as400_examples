**FREE
// Assumed tables (adjust to your schema):
//   OPS.PROGRAM_LOG (program_name, program_lib, source_lib, source_file, source_mbr,
//                    job_name, job_user, job_nbr, cur_user, event_type, event_detail,
//                    parm_count, pgm_status, prev_status, stmt_nbr, routine_name,
//                    exc_id, exc_data, log_ts DEFAULT CURRENT TIMESTAMP)
//   OPS.BATCH_ITEM  (batch_id, status)   status: 'N' = pending, 'D' = done

Ctl-Opt Main(postBatch) DftActGrp(*No) ActGrp('APPBATCH')
        Option(*SrcStmt : *NoDebugIO);

Exec Sql Set Option Commit = *None;

Dcl-C EVT_START   'START';
Dcl-C EVT_END     'END';
Dcl-C EVT_INFO    'INFO';
Dcl-C EVT_ERROR   'ERROR';
Dcl-C MODE_NORMAL 'N';
Dcl-C MODE_TEST   'T';
Dcl-C CAT_FILE    'FILE';
Dcl-C CAT_PROGRAM 'PROGRAM';
Dcl-C CAT_SQL     'SQL';
Dcl-C CAT_OTHER   'OTHER';

// Program status data structure. Positions per ILE RPG Reference;
// verify against the reference for your release before relying on them.
Dcl-Ds psds PSDS Qualified;
  procName   *Proc;                  // module / main procedure name
  status     *Status;                // current status code
  prevStatus Zoned(5:0) Pos(16);     // previous status code
  stmtNbr    Char(8)    Pos(21);     // source statement number
  routine    *Routine;               // routine where error occurred
  parmCount  *Parms;                 // parameters passed to this program
  excId      Char(7)    Pos(40);     // exception type + number, e.g. CPF1234
  excType    Char(3)    Pos(40);
  excNbr     Char(4)    Pos(43);
  pgmLib     Char(10)   Pos(81);     // library holding the program
  excData    Char(80)   Pos(91);     // retrieved exception data
  jobName    Char(10)   Pos(244);
  jobUser    Char(10)   Pos(254);
  jobNbr     Char(6)    Pos(264);
  srcFile    Char(10)   Pos(304);
  srcLib     Char(10)   Pos(314);
  srcMbr     Char(10)   Pos(324);
  curUser    Char(10)   Pos(358);    // current user profile
End-Ds;

Dcl-Ds ApiErr_t Qualified Template;
  bytesProv  Int(10) Inz(0);         // 0 = errors are signaled as exceptions
  bytesAvail Int(10) Inz(0);
End-Ds;

Dcl-Pr sndPgmMsg ExtPgm('QMHSNDPM');
  msgId    Char(7)   Const;
  msgFile  Char(20)  Const;
  msgData  Char(256) Const;
  msgLen   Int(10)   Const;
  msgType  Char(10)  Const;
  stackEnt Char(10)  Const;
  stackCtr Int(10)   Const;
  msgKey   Char(4);
  errCode  LikeDs(ApiErr_t);
End-Pr;

Dcl-Proc postBatch;
  Dcl-Pi *N;
    batchId Packed(9:0) Const;
    runMode Char(1)     Const Options(*NoPass);
  End-Pi;

  Dcl-S mode    Char(1);
  Dcl-S startTs Timestamp;
  Dcl-S detail  Varchar(100);

  startTs = %Timestamp();

  mode = MODE_NORMAL;
  If %Parms >= 2;
    mode = runMode;
  EndIf;

  detail = 'Batch ' + %Char(batchId) + ' mode ' + mode
         + ' parms ' + %Char(psds.parmCount);
  logEvent(EVT_START : detail);

  If mode <> MODE_NORMAL and mode <> MODE_TEST;
    failStep(CAT_PROGRAM : 'Invalid run mode ' + mode);
    Return;
  EndIf;

  Monitor;
    applyBatch(batchId : mode);
  On-Error *File;
    failStep(CAT_FILE : 'File error in batch ' + %Char(batchId));
  On-Error *Program;
    failStep(CAT_PROGRAM : 'Program error in batch ' + %Char(batchId));
  On-Error *All;
    failStep(CAT_OTHER : 'Unexpected error in batch ' + %Char(batchId));
  EndMon;

  detail = 'Batch ' + %Char(batchId) + ' done in '
         + %Char(%Diff(%Timestamp() : startTs : *Seconds)) + ' sec';
  logEvent(EVT_END : detail);
End-Proc;

Dcl-Proc applyBatch;
  Dcl-Pi *N;
    batchId Packed(9:0) Const;
    mode    Char(1)     Const;
  End-Pi;

  If mode = MODE_TEST;
    logEvent(EVT_INFO : 'Test mode, no update performed');
    Return;
  EndIf;

  Exec Sql
    Update ops.batch_item
       Set status = 'D'
     Where batch_id = :batchId
       And status = 'N';

  Select;
    When sqlcode < 0;
      failStep(CAT_SQL : 'Update failed SQLSTATE ' + sqlstate);
    When sqlcode = 100;
      logEvent(EVT_INFO : 'No pending items for batch ' + %Char(batchId));
    Other;
      logEvent(EVT_INFO : 'Items updated ' + %Char(sqlerrd(3)));
  EndSl;
End-Proc;

Dcl-Proc logEvent;
  Dcl-Pi *N;
    evtType Char(5)      Const;
    detail  Varchar(200) Const;
  End-Pi;

  Dcl-S msg Char(52);

  Exec Sql
    Insert Into ops.program_log
      (program_name, program_lib, source_lib, source_file, source_mbr,
       job_name, job_user, job_nbr, cur_user, event_type, event_detail,
       parm_count, pgm_status, prev_status, stmt_nbr, routine_name,
       exc_id, exc_data)
    Values
      (:psds.procName, :psds.pgmLib, :psds.srcLib, :psds.srcFile, :psds.srcMbr,
       :psds.jobName, :psds.jobUser, :psds.jobNbr, :psds.curUser, :evtType, :detail,
       :psds.parmCount, :psds.status, :psds.prevStatus, :psds.stmtNbr, :psds.routine,
       :psds.excId, :psds.excData);

  // A failed log write must be visible but must not recurse into failStep
  If sqlcode <> 0;
    msg = 'LOG FAILED SQLSTATE ' + sqlstate;
    Dsply msg;
  EndIf;
End-Proc;

Dcl-Proc failStep;
  Dcl-Pi *N;
    category Char(8)      Const;
    detail   Varchar(100) Const;
  End-Pi;

  Dcl-Ds apiErr LikeDs(ApiErr_t) Inz;
  Dcl-S msgText Varchar(256);
  Dcl-S msgKey  Char(4);

  logEvent(EVT_ERROR : %Trim(category) + ': ' + detail);

  Dump(A);

  msgText = 'Failed ' + %Trim(psds.procName) + ' ' + %Trim(category)
          + ': ' + detail;
  If psds.excId <> *Blanks;
    msgText += ' [' + %Trim(psds.excId) + ' status '
            + %Char(psds.status) + ']';
  EndIf;

  // Escape message to the caller so schedulers and CL callers see the failure
  sndPgmMsg('CPF9898' : 'QCPFMSG   *LIBL' : msgText : %Len(msgText)
            : '*ESCAPE' : '*PGMBDY' : 1 : msgKey : apiErr);
End-Proc;
