**FREE

Ctl-Opt Main(BNDMATH) DftActGrp(*No) ActGrp(*New) BndDir('MISMLC/MLCBND');

dcl-pr BNDADD packed(9:2) extproc('BNDADD');
  var1 packed(9:2) const;
  var2 packed(9:2) const;
end-pr;

dcl-pr BNDMULT packed(9:2) extproc('BNDMULT');
  var1 packed(9:2) const;
  var2 packed(9:2) const;
end-pr;

dcl-s var1 packed(9:2) inz(10) ;
dcl-s var2 packed(9:2) inz(10);
dcl-s result packed(9:2) inz(0) ;

Dcl-Proc BNDMATH;
  Dcl-Pi *N;
  End-Pi;

  result = BNDMULT(var1:var2) ;
  dsply result ;
  result = BNDADD(var1:var2) ;
  dsply result ;

End-Proc;
