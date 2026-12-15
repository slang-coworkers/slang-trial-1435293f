// The Slang 202c missing-return rule applies to the module that defines a function, not to the
// module that calls it: a 202c module may import a Slang 2026 function that lacks a `return`,
// and that function keeps its 2026 warning. This holds even for an `[__unsafeForceInlineEarly]`
// function, whose body is cloned into this module and inlined here before this module's
// missing-return check runs.

//TEST:SIMPLE(filecheck=CHECK): -entry computeMain -stage compute -target hlsl

#language slang 202c

import "missing-return-2026-lib";

RWStructuredBuffer<int> o;

[numthreads(1, 1, 1)]
void computeMain()
{
    o[0] = legacyMissingReturn(-1) + legacyInlinedMissingReturn(-1);
}

// The library's own check warns about both of its functions.
// CHECK-NOT: E41009
// CHECK: warning[E41010]: non-void function does not return in all cases
// CHECK-NEXT: missing-return-2026-lib.slang
// CHECK: warning[E41010]: non-void function does not return in all cases
// CHECK-NEXT: missing-return-2026-lib.slang

// This module's check sees the inlined copy of the library function at the call site. It is
// still the 2026 warning, not the 202c error.
// CHECK: warning[E41010]: non-void function does not return in all cases
// CHECK-NEXT: missing-return-202c-import-2026.slang
// CHECK-NOT: E41009
