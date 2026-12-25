**FREE
Ctl-Opt Main(APIEX01)
        Option(*NoDebugIO:*SrcStmt)
        DftActGrp(*No);

Dcl-S wapiUrl       VarChar(256);
Dcl-S wresponseBody SQLTYPE(CLOB:5000);
Dcl-S werrorMsg     VarChar(50);

Dcl-Proc APIEX01;
  Dcl-Pi *N;
  End-Pi;

  initialize();
  callApi();
  exit();
  start() ;

End-Proc;

//--------------- Perform basic initialization
Dcl-Proc initialize;
  Dcl-Pi *N;
  End-Pi;

  wapiUrl = 'https://jsonplaceholder.typicode.com/posts/1';
  wresponseBody = *Blanks;
  werrorMsg = *Blanks;

End-Proc;

//---------------- Call the API
Dcl-Proc callApi;
  Dcl-Pi *N;
  End-Pi;

  Exec SQL
    SELECT QSYS2.HTTP_GET(:wapiUrl)
      INTO :wresponseBody
      FROM SYSIBM.SYSDUMMY1;

  If SQLCODE = 0;
    Dsply 'API Call Success';
  //  Dsply %Subst(wresponseBody:1:200);
  Else;
    werrorMsg = 'HTTP GET failed';
    Dsply werrorMsg;
  //  Dsply %Char(SQLCODE);
  EndIf;

End-Proc;

//-------------------- Exit
Dcl-Proc exit;
  Dcl-Pi *N;
  End-Pi;

  *InLR = *On;
  Return;

End-Proc;
