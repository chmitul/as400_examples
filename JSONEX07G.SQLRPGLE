**FREE

Ctl-Opt Main(JSONEX07G) option(*nodebugio:*srcstmt) dftactgrp(*No);
ctl-opt BndDir('CASBNDDIR':'QC2LE');

//------- Global Variables
Dcl-S wjsonOutput Varchar(32766);
Dcl-S wmsg Varchar(52);
Dcl-S wid Packed(3:0);
Dcl-S wname Varchar(50);
Dcl-S wstreet Varchar(50);
Dcl-S wcity Varchar(30);
Dcl-S tCCSID Zoned(10);
Dcl-S rc Int(10);
Dcl-S VarLen Int(10);

//------- Constants
Dcl-C JSON_BUF_SIZE 32766;


//------- Include Copybooks
/include cascopybk,yajl_h

//------- Main Procedure
Dcl-Proc JSONEX07G;
  Dcl-Pi *N;
  End-Pi;

  wmsg = 'Step 10.2: YAJL Nested JSON';
  dsply wmsg;

  buildNestedJsonYajl();

  exit();
End-Proc;

//------- Build Nested JSON using YAJL
Dcl-Proc buildNestedJsonYajl;
  // Hardcoded values
  wid = 102;
  wname = 'Jane Doe';
  wstreet = '456 Oak Ave';
  wcity = 'Springfield';

  wmsg = 'Building nested JSON with YAJL...';
  dsply wmsg;

  // Initialize YAJL generator (*off = no pretty print)
  yajl_genOpen(*off);

  // Begin main object
  yajl_beginObj();

  // Add simple fields at root level
  yajl_addChar('id' : %char(wid));
  yajl_addChar('name' : wname);

  // Begin nested address object
  yajl_beginObj('address');
  yajl_addChar('street' : wstreet);
  yajl_addChar('city' : wcity);
  yajl_endObj();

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

  wmsg = 'Generated Nested JSON:';
  dsply wmsg;

  wmsg = wjsonOutput;
  dsply wmsg;

  wmsg = 'Nested JSON built successfully';
  dsply wmsg;
End-Proc;

//------- Exit
Dcl-Proc exit;
  wmsg = 'End JSONEX07G';
  dsply wmsg;
  *inlr = *on;
End-Proc;
