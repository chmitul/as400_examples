**FREE
Ctl-Opt noMain;

Dcl-Proc BNDMULT export;
  Dcl-Pi *N packed(9:2);
    var1 packed(9:2) const ;
    var2 packed(9:2) const ;
  End-Pi;

  return %dech(var1 * var2 : 9 : 2);

End-Proc;
