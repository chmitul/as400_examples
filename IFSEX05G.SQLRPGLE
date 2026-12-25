**FREE
Ctl-Opt Main(IFSEX05G) DftActGrp(*No) Option(*SrcStmt);

Dcl-C MAX_LINES 5;

Dcl-S wfilepath  Varchar(256);
Dcl-S wobjtype   Varchar(10);
Dcl-S wlines     Varchar(40) Dim(MAX_LINES);
Dcl-S wline      Varchar(40);
Dcl-S widx       Int(10);
Dcl-S wwritten   Int(10);

Dcl-Proc IFSEX05G;
  Dcl-Pi *N;
  End-Pi;

  wfilepath = '/home/MICHAWDA/names.txt';

  wlines(1) = 'Alice Johnson';
  wlines(2) = 'Bob Smith';
  wlines(3) = 'Carol White';
  wlines(4) = 'David Brown';
  wlines(5) = 'Eve Davis';

  // File must NOT exist (SQLCODE 100 = safe to create)
  Exec Sql
    Select Object_Type
      Into :wobjtype
      From Table(Qsys2.Ifs_Object_Statistics(:wfilepath))
      Fetch First 1 Row Only;

  If sqlcode = 0;
    Dsply 'File already exists - not overwritten';
    *InLR = *On;
    Return;
  EndIf;

  If sqlcode <> 100;
    Dsply ('Existence check failed. SQLCODE=' + %Char(sqlcode));
    *InLR = *On;
    Return;
  EndIf;

  // Each call appends one line; END_OF_LINE ends the line with LF
  For widx = 1 To MAX_LINES;
    wline = wlines(widx);

    Exec Sql
      Call Qsys2.Ifs_Write(
        :wfilepath,
        :wline,
        0,
        'APPEND',
        'LF');

    If sqlcode <> 0;
      Dsply ('Write failed. SQLCODE=' + %Char(sqlcode));
      Leave;
    EndIf;

    wwritten += 1;
  EndFor;

  Dsply ('Lines written: ' + %Char(wwritten));

  *InLR = *On;
  Return;
End-Proc;
