**FREE
Ctl-Opt Main(EX05G);

dcl-f Ex05D workstn ;
dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;
dcl-s currentId packed(2:0) ;
dcl-s recCount packed(3:0) ;
dcl-s maxRecords packed(3:0) ;

Dcl-Proc EX05G;
  Dcl-Pi *N;
  End-Pi;

  exec sql
    select count(*) into :maxRecords
    from mismlc/teacher
    fetch first 1 row only ;

  currentId = 1 ;
  recCount = 0 ;

  dou *IN03 = '1' ;

    exec sql
      select * into :wid,:wname
      from mismlc/teacher
      where teachid = :currentId
      fetch first 1 row only ;

    if sqlcode = 0 ;
      did = wid ;
      dname = wname ;
      recCount =  currentId ;
      write headr ;
      write footr ;
      exfmt datar ;

      if *in04 = '1' ;
        currentId = currentId + 1 ;
        if currentId > maxRecords ;
          currentid = maxRecords;
        endif ;
      elseif *in05 = '1' ;
        currentid = currentId - 1 ;
        if currentId < 1 ;
          currentId = 1 ;
        endif ;
      endif ;
    else ;
      dsply 'No records are found to display';
      leave ;
    endif;
  enddo ;

  if *in03 = '1' ;
    close Ex05D ;
    *inlr = *on ;
    return ;
  endif ;


End-Proc;
