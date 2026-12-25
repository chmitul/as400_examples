       Ctl-opt option(*srcstmt : *nodebugio) ;

       dcl-f LASTUDSPF  workstn sfile(stusfl:rrn) ;
       dcl-f STUMSTSM01 usage(*input:*output) keyed ;

       dcl-s rrn zoned(4:0) inz ;



       exsr clrsfl ;
       exsr loadsfl ;
       exsr dspsfl ;

       *inlr = *on ;
       return ;

       begsr clrsfl ;

          rrn = 0 ;
          *in91 = *on ;   // slf clear
          write stusflctl ;
          *in91 = *off ;  // slf clear

       endsr ;


       Begsr LoadSfl ;

          setll *loval STUMSTSM01 ;
          read STUMSTSM01 ;
          dow not %eof(STUMSTSM01) ;
            rrn = rrn + 1 ;
            DSTUID =  SMSTUID  ;
            DSTUNM =  SMSTUNAM ;
            DSTUAD =  SMGRADE  ;
            DSTUGR =  SMSTUCTY ;
            DSTUPH =  SMPHONNO ;
            if rrn > 9999 ;
              leave ;
            endif ;
            write stusfl ;
            read stumstsm01 ;
            if %eof(stumstsm01) ;
               *in90 = *ON ;   // sfl end
            else ;
               *in90 = *Off;
            endif ;
          enddo ;
        endsr ;


       begsr dspsfl ;

         *in92 = *on ; //DSPCTL
         *in93 = *on ;  //sfldsp

         if rrn = 0 ;
            *IN92 = *off ;
         endif ;

         dow *in03 = *off ;
           write footer ;
           exfmt stusflctl ;
         enddo ;

       endsr ;
