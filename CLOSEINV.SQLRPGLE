**FREE
// Assumptions (adjust to your environment):
//   - Physical file INVMST, record format INVREC, keyed on INVNO Packed(9:0),
//     with a one-character STATUS field ('O' = open, 'P' = posted).
//   - Error log table OPS.FILE_ERROR_LOG with columns: context, key_value,
//     file_name, open_file, open_lib, open_member, file_status, op_code,
//     routine_name, stmt_nbr, rec_format, msg_id, rel_rec_nbr, open_ind,
//     eof_ind, log_ts DEFAULT CURRENT TIMESTAMP.
//   - Call from CL with: invNo *DEC (9 0), rc *INT 4. Return codes below.
//   - Record wait time is controlled outside the program (WAITRCD on the file or OVRDBF).

Ctl-Opt Main(closeInv) DftActGrp(*No) ActGrp('APPBATCH')
        Option(*SrcStmt : *NoDebugIO);

Exec Sql Set Option Commit = *None;

Dcl-F invMst Usage(*Update) Keyed Qualified UsrOpn InfDs(invInfo);

Dcl-Ds invRow LikeRec(invMst.invRec : *All);

// File information data structure. Positions per ILE RPG Reference;
// verify them for your release before relying on them.
Dcl-Ds invInfo Qualified;
  fileName *File;                    // 1-8   file name
  openInd  Char(1)   Pos(9);         // '1' = file open
  eofInd   Char(1)   Pos(10);        // '1' = end of file
  status   *Status;                  // 11-15 file status code
  opCode   *OpCode;                  // 16-21 last operation
  routine  *Routine;                 // 22-29 routine
  stmtNbr  Char(8)   Pos(30);        // 30-37 source statement
  recName  *Record;                  // 38-45 record format
  msgId    Char(7)   Pos(46);        // 46-52 message ID
  openFile Char(10)  Pos(83);        // open feedback: file
  openLib  Char(10)  Pos(93);        // open feedback: library
  openMbr  Char(10)  Pos(103);       // open feedback: member
  rrn      Int(10)   Pos(397);       // relative record number
End-Ds;

Dcl-C RC_OK        0;
Dcl-C RC_NOT_FOUND 4;
Dcl-C RC_LOCKED    8;
Dcl-C RC_DATA      12;
Dcl-C RC_FATAL     16;

Dcl-C MAX_TRIES 3;

// File status codes: verify against the ILE RPG file status code table.
Dcl-C ST_DUP_KEY        1021;
Dcl-C ST_REF_CONSTRAINT 1022;
Dcl-C ST_TRIGGER_BEFORE 1023;
Dcl-C ST_TRIGGER_AFTER  1024;
Dcl-C ST_RECORD_LOCKED  1218;

Dcl-Proc closeInv;
  Dcl-Pi *N;
    invNo Packed(9:0) Const;
    rc    Int(10);
  End-Pi;

  Dcl-S msg Char(52);

  rc = RC_OK;

  Monitor;
    processInvoice(invNo : rc);
  On-Error *File;
    logFileError('Unexpected file error' : invNo);
    rc = RC_FATAL;
  On-Error *All;
    logFileError('Unexpected program error' : invNo);
    rc = RC_FATAL;
  EndMon;

  If %Open(invMst);
    Close(E) invMst;
    If %Error;
      logFileError('Close failed' : invNo);
      If rc = RC_OK;
        rc = RC_FATAL;
      EndIf;
    EndIf;
  EndIf;

  msg = 'Invoice ' + %Char(invNo) + ' rc ' + %Char(rc);
  Dsply msg;
End-Proc;

Dcl-Proc processInvoice;
  Dcl-Pi *N;
    invNo Packed(9:0) Const;
    rc    Int(10);
  End-Pi;

  Dcl-S tries  Int(10) Inz(0);
  Dcl-S gotRec Ind     Inz(*Off);

  // Open outside (E): an open failure raises a file error for the caller's monitor
  Open invMst;

  Dow not gotRec and tries < MAX_TRIES;
    tries += 1;
    Chain(E) invNo invMst invRow;

    Select;
      When %Error;
        If invInfo.status = ST_RECORD_LOCKED;
          logFileError('Record locked, attempt ' + %Char(tries) : invNo);
        Else;
          logFileError('Chain failed' : invNo);
          rc = RC_FATAL;
          Return;
        EndIf;
      When not %Found(invMst);
        rc = RC_NOT_FOUND;
        Return;
      Other;
        gotRec = *On;
    EndSl;
  EndDo;

  If not gotRec;
    rc = RC_LOCKED;
    Return;
  EndIf;

  If invRow.status = 'P';
    Unlock(E) invMst;
    rc = RC_DATA;
    Return;
  EndIf;

  invRow.status = 'P';
  Update(E) invMst.invRec invRow;

  If %Error;
    logFileError('Update failed' : invNo);
    If invInfo.status = ST_DUP_KEY
       or invInfo.status = ST_REF_CONSTRAINT
       or invInfo.status = ST_TRIGGER_BEFORE
       or invInfo.status = ST_TRIGGER_AFTER;
      rc = RC_DATA;
    Else;
      rc = RC_FATAL;
    EndIf;
  EndIf;
End-Proc;

Dcl-Proc logFileError;
  Dcl-Pi *N;
    context Varchar(60) Const;
    keyVal  Packed(9:0) Const;
  End-Pi;

  Dcl-S msg Char(52);

  Exec Sql
    Insert Into ops.file_error_log
      (context, key_value, file_name, open_file, open_lib, open_member,
       file_status, op_code, routine_name, stmt_nbr, rec_format,
       msg_id, rel_rec_nbr, open_ind, eof_ind)
    Values
      (:context, :keyVal, :invInfo.fileName, :invInfo.openFile, :invInfo.openLib,
       :invInfo.openMbr, :invInfo.status, :invInfo.opCode, :invInfo.routine,
       :invInfo.stmtNbr, :invInfo.recName, :invInfo.msgId, :invInfo.rrn,
       :invInfo.openInd, :invInfo.eofInd);

  // A failed log write must be visible, and must not recurse
  If sqlcode <> 0;
    msg = 'LOG FAILED SQLSTATE ' + sqlstate;
    Dsply msg;
  EndIf;
End-Proc;
