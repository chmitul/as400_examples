**FREE


Ctl-Opt Main(JSONEX06G) option(*nodebugio:*srcstmt) dftactgrp(*No);
ctl-opt BndDir('CASBNDDIR':'QC2LE');

//------- Global Variables
Dcl-S wjsonOutput varchar(32766);
Dcl-S wmsg Varchar(52);
Dcl-S wid Packed(3:0);
Dcl-S wname Varchar(50);
Dcl-S tCCSID Zoned(10);
Dcl-S rc Int(10);
Dcl-S VarLen Int(10);
Dcl-C JSON_BUF_SIZE 32766;


/include cascopybk,yajl_h

//------- Main Procedure
Dcl-Proc JSONEX06G;
  Dcl-Pi *N;
  End-Pi;

  wmsg = 'Step 10.1: YAJL Simple JSON';
  dsply wmsg;

  buildSimpleJsonYajl();

  exit();
End-Proc;

//------- Build Simple JSON using YAJL
Dcl-Proc buildSimpleJsonYajl;
  // Hardcoded values
  wid = 101;
  wname = 'John Smith';

  wmsg = 'Building JSON with YAJL...';
  dsply wmsg;

  // Initialize YAJL generator (*off = no pretty print)
  yajl_genOpen(*off);

  // Begin main object
  yajl_beginObj();

  // Add simple fields
  yajl_addChar('id' : %char(wid));
  yajl_addChar('name' : wname);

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

  wmsg = 'Generated JSON:';
  dsply wmsg;

  wmsg = wjsonOutput;
  dsply wmsg;

  wmsg = 'JSON built successfully with YAJL';
  dsply wmsg;
End-Proc;

//------- Exit
Dcl-Proc exit;
  wmsg = 'End JSONEX101';
  dsply wmsg;
  *inlr = *on;
End-Proc;
