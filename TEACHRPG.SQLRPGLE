       ctl-opt option(*NODEBUGIO : *SRCSTMT) ;

       dcl-f TEACHDSPF  workstn sfile(TEACHSFL:RRN) indds(ds1) ;
       dcl-f teacher    usage(*input) ;

       dcl-ds  ds1 ;
          exit   ind pos(03) ;
          sfldsp ind pos(30) ;
          sflctl ind pos(31) ;
          sflclr ind pos(32) ;
          sflend ind pos(33) ;
       end-ds ;

       dcl-s  rrn  packed(4:0) ;

      //******************************************************
      // Main line

         exsr  $clear ;
         exsr  $load ;
         exsr  $show ;

         *inlr = *on ;

      //******************************************************
       Begsr $clear ;

         sflclr = *on ;
         rrn = 0 ;
         write teasflctl ;
         sflclr = *off ;

       endsr ;
      //******************************************************
       Begsr  $load ;

         read teacher ;
         dow not %eof(teacher) ;
           dtid = TEACHID ;
           dtname = TEACHNAM ;
           rrn = rrn + 1 ;
           if rrn > 9999 ;
              leave ;
           endif ;
           write teachsfl ;
           read teacher ;

           if %eof(teacher) ;
             sflend = *on ;
           endif ;

         enddo ;
       endsr ;
      //*********************************************
       begsr $show ;
         dow exit = *off ;
           sfldsp = *on ;
           sflctl = *on ;
           if rrn < 1 ;
              sfldsp = *off ;
           endif ;
           write header ;
           write footer ;
           exfmt teasflctl ;
         enddo ;
       endsr ;

