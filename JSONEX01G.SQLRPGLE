**FREE
Ctl-Opt Main(JSONEX01G) option(*nodebugio:*srcstmt) dftactgrp(*no);

dcl-s wstring varchar(1000) ;
dcl-s wid packed(5:0) ;
dcl-s wname varchar(25);
dcl-s wemail varchar(50) ;
dcl-s wmsg varchar(52) ;

Dcl-Proc JSONEX01G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  parseJson() ;
  displayJson() ;
  Exit() ;

End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wname = *blanks ;
  wid = *zeros ;
  wemail = *blanks ;
  wstring = '{"id":101,"name":"John Smith","email":"john@school.com"}';

end-proc;

dcl-proc parseJson;
  dcl-pi *n ;
  end-pi;

  exec sql
    select *
    into :wid,:wname,:wemail
    from Json_table(:wstring,
    '$' columns (
      wid numeric(5,0) path '$.id',
      wname varchar(25) path '$.name',
      wemail varchar(50) path '$.email'
    ) ) fetch first 1 row only ;

end-proc;

dcl-proc displayJson;
  dcl-pi *n ;
  end-pi;

  wmsg = 'Id is : ' + %char(wid) ;
  dsply wmsg ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;


