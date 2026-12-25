dcl-c F01        x'31';
dcl-c F02        x'32';
dcl-c F03        x'33';
dcl-c F04        x'34';
dcl-c F05        x'35';
dcl-c F06        x'36';
dcl-c F07        x'37';
dcl-c F08        x'38';
dcl-c F09        x'39';
dcl-c F10        x'3A';
dcl-c F11        x'3B';
dcl-c F12        x'3C';
dcl-c F13        x'B1';
dcl-c F14        x'B2';
dcl-c F15        x'B3';
dcl-c F16        x'B4';
dcl-c F17        x'B5';
dcl-c F18        x'B6';
dcl-c F19        x'B7';
dcl-c F20        x'B8';
dcl-c F21        x'B9';
dcl-c F22        x'BA';
dcl-c F24        x'BC';
dcl-c ENTER      x'F1';
dcl-c HELP       x'F3';
dcl-c PRINT      x'F6';

dcl-f displayfile workstn sfile(SFLDta:Rrn) indds(WkStnInd) infds(fileinfo);

dcl-s Rrn          zoned(4:0) inz;

dcl-ds WkStnInd;
  ProcessSCF     ind        pos(21);
  ReprintScf     ind        pos(22);
  Error          ind        pos(25);
  PageDown       ind        pos(30);
  PageUp         ind        pos(31);
  SflEnd         ind        pos(40);
  SflBegin       ind        pos(41);
  NoRecord       ind        pos(60);
  SflDspCtl      ind        pos(85);
  SflClr         ind        pos(75);
  SflDsp         ind        pos(95);
end-ds;

dcl-ds FILEINFO;
  FUNKEY         char(1)    pos(369);
end-ds;
