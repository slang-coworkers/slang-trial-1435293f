// A function returning a non-copyable type such as `HitObject` writes its result through a
// return destination, so its IR result type is `void`. Slang 202c still requires it to return
// on every path; earlier language versions only warn that the result is never written.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -disable-non-essential-validations
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_2026): -std 2026

HitObject makeHit(int x)
/*CHECK_202C:
          ^^^^^^^ error E41009
          ^^^^^^^ non-void function must return in all cases for Slang 202c or later
*/
{
    if (x > 0)
        return HitObject.MakeNop();
}
/*CHECK_2026:
^ warning E41018
^ returning without initializing out parameter
*/

// A function whose end is unreachable needs no `return` there.
HitObject loopHit(int x)
{
    for (;;)
    {
        if (x > 0)
            return HitObject.MakeNop();
        x++;
    }
}
