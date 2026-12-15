// Slang 202c makes a missing return in a non-void function an error on every target,
// while Slang 2026 and earlier keep the target-dependent warning/error split.

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target hlsl
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target metal
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target cpp
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target cuda
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target slang-vm
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target spirv
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target glsl
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target wgsl
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_202C): -std 202c -entry computeMain -stage compute -target hlsl -disable-non-essential-validations

//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_2026_SUPP): -std 2026 -entry computeMain -stage compute -target hlsl
//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK_2026_NOT_SUPP): -std 2026 -entry computeMain -stage compute -target spirv

RWStructuredBuffer<int> o;

//CHECK_2026_SUPP: warning E41010
//CHECK_2026_NOT_SUPP: warning E41010
//CHECK_2026_NOT_SUPP: error E41009
//CHECK_2026_NOT_SUPP: non-void function must return in all cases for target 'spirv'
int f(int x)
/*CHECK_202C:
    ^ error E41009
    ^ non-void function must return in all cases for Slang 202c or later
*/
{
    if (x > 0)
        return 1;
}

// A function whose end is unreachable needs no `return` there.
int g(int x)
{
    for (;;)
    {
        if (x > 0)
            return x;
        x++;
    }
}

[numthreads(1, 1, 1)]
void computeMain()
{
    o[0] = f(-1) + g(-1);
}
