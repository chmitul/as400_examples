**FREE

Ctl-Opt Main(JSONEX08G) option(*nodebugio:*srcstmt) dftactgrp(*No);
ctl-opt BndDir('CASBNDDIR':'QC2LE');

//------- Global Variables
Dcl-S wjsonOutput Varchar(32766);
Dcl-S wmsg Varchar(52);
Dcl-S wid1 Packed(3:0);
Dcl-S wname1 Varchar(50);
Dcl-S wid2 Packed(3:0);
Dcl-S wname2 Varchar(50);
Dcl-S wid3 Packed(3:0);
Dcl-S wname3 Varchar(50);
Dcl-S tCCSID Zoned(10);
Dcl-S rc Int(10);
Dcl-S VarLen Int(10);

//------- Constants
Dcl-C JSON_BUF_SIZE 32766;

//------- Include Copybooks
/include cascopybk,yajl_h

//------- Main Procedure
Dcl-Proc JSONEX08G;
  Dcl-Pi *N;
  End-Pi;

  wmsg = 'Step 10.3: YAJL Array JSON';
  dsply wmsg;

  buildArrayJsonYajl();

  exit();
End-Proc;

//------- Build Array JSON using YAJL
Dcl-Proc buildArrayJsonYajl;
  // Hardcoded values for 3 students
  wid1 = 101;
  wname1 = 'John Smith';

  wid2 = 102;
  wname2 = 'Jane Doe';

  wid3 = 103;
  wname3 = 'Bob Johnson';

  wmsg = 'Building array JSON with YAJL...';
  dsply wmsg;

  // Initialize YAJL generator (*off = no pretty print)
  yajl_genOpen(*off);

  // Begin main object
  yajl_beginObj();

  // Begin students array
  yajl_beginArray('students');

    // First student object
    yajl_beginObj();
      yajl_addChar('id' : %char(wid1));
      yajl_addChar('name' : wname1);
    yajl_endObj();

    // Second student object
    yajl_beginObj();
      yajl_addChar('id' : %char(wid2));
      yajl_addChar('name' : wname2);
    yajl_endObj();

    // Third student object
    yajl_beginObj();
      yajl_addChar('id' : %char(wid3));
      yajl_addChar('name' : wname3);
    yajl_endObj();

  // End students array
  yajl_endArray();

  // End main object
  yajl_endObj();

  // Copy JSON to buffer
  %Len(wjsonOutput) = JSON_BUF_SIZE;

  tCCSID = 37;
  rc = yajl_copyBuf(tCCSID
                   :%Addr(wjsonOutput: *data)
                   :JSON_BUF_SIZE
                   :VarLen);

  if rc <> YAJL_STATUS_OK;
    wmsg = 'Error copying JSON buffer';
    dsply wmsg;
    return;
  endif;

  // Set actual length
  %Len(wjsonOutput) = VarLen;

  // Close generator
  yajl_genClose();

  wmsg = 'Generated Array JSON:';
  dsply wmsg;

  wmsg = wjsonOutput;
  dsply wmsg;

  wmsg = 'Array JSON built successfully';
  dsply wmsg;
End-Proc;

//------- Exit
Dcl-Proc exit;
  wmsg = 'End JSONEX08G';
  dsply wmsg;
  *inlr = *on;
End-Proc;
