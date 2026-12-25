**FREE
Ctl-Opt Main(JSONEX03G) option(*nodebugio:*srcstmt) dftactgrp(*no);

dcl-s wjsonstring varchar(1000) ;
dcl-s wschoolname varchar(50) ;
dcl-s wyearLevel packed(4:0);
dcl-s wid packed(3:0);
dcl-s wname varchar(25) ;

Dcl-Proc JSONEX03G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  parseJson() ;
  displayJson() ;
  exit() ;

End-Proc;

dcl-proc initialize ;
  dcl-pi *n ;
  end-pi;

  wjsonString = '{"schoolName":"Lincoln High School","yearLevel":2026,' +
                '"students":[' +
                '{"id":101,"sname":"John Smith"},' +
                '{"id":102,"sname":"Jane Doe"},' +
                '{"id":103,"sname":"Bob Johnson"}' +
                ']}';

end-proc;

dcl-proc parseJson;
  dcl-pi *n ;
  end-pi;

  //first parse the root level fields.

  exec sql
    select schoolName, yearLevel
    into :wschoolName, :wyearLevel
    from Json_table(:wjsonstring,
    '$' columns(
    schoolName varchar(100) path '$.schoolName',
    yearLevel numeric(4,0) path '$.yearLevel'))
    fetch first 1 row only ;

  if sqlcode = 0 ;
    // root level fields parsed successfully.
  endif ;

  exec sql
    declare  api_csr cursor for
    select id, sname
    from json_table(
    :wjsonstring,
    '$.students[*]' columns(
    id numeric(3,0) path '$.id',
    sname varchar(25) path '$.sname')) ;

  exec sql
    open api_csr ;

  if sqlcode = 0 ;
    exec sql
      fetch next from api_csr into :wid, :wname ;

    dow sqlcode = 0 ;
      dsply wid ;
      dsply wname ;

      exec sql
      fetch next from api_csr into :wid, :wname ;

    enddo ;

    exec sql
      close api_csr ;

  else ;
    // there is some issue in opening sql cursor
  endif ;


end-proc;

dcl-proc displayJson;
  dcl-pi *n ;
  end-pi;

  dsply wschoolname ;
  dsply wyearLevel ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;
