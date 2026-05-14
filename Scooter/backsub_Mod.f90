MODULE BackSub_Mod

  IMPLICIT NONE

  INTERFACE BackSub
     MODULE PROCEDURE BackSub_sngl, BackSub_dble
  END INTERFACE BackSub

CONTAINS

  SUBROUTINE BackSub_sngl( N, Rv1, Rv2, Rv4, b )
    INTEGER, INTENT( IN    ) :: N
    COMPLEX, INTENT( IN    ) :: Rv1( N ), Rv2( N ), Rv4( N )
    COMPLEX, INTENT( INOUT ) :: b( N )
    INTEGER :: i

    DO i = 2, N
       b( i ) = b( i ) - Rv4( i ) * b( i - 1 )
    END DO

    b( N ) = b( N ) * Rv1( N )

    IF ( N >= 2 ) THEN
       DO i = N - 1, 1, -1
          b( i ) = ( b( i ) - b( i + 1 ) * Rv2( i ) ) * Rv1( i )
       END DO
    END IF
  END SUBROUTINE BackSub_sngl

  SUBROUTINE BackSub_dble( N, Rv1, Rv2, Rv4, b )
    INTEGER,          INTENT( IN    ) :: N
    COMPLEX (KIND=8), INTENT( IN    ) :: Rv1( N ), Rv2( N ), Rv4( N )
    COMPLEX (KIND=8), INTENT( INOUT ) :: b( N )
    INTEGER :: i

    DO i = 2, N
       b( i ) = b( i ) - Rv4( i ) * b( i - 1 )
    END DO

    b( N ) = b( N ) * Rv1( N )

    IF ( N >= 2 ) THEN
       DO i = N - 1, 1, -1
          b( i ) = ( b( i ) - b( i + 1 ) * Rv2( i ) ) * Rv1( i )
       END DO
    END IF
  END SUBROUTINE BackSub_dble

END MODULE BackSub_Mod