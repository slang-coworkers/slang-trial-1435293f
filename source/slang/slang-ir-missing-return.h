// slang-ir-missing-return.h
#pragma once

namespace Slang
{
class DiagnosticSink;
struct IRModule;
enum class CodeGenTarget;

/// Missing returns are checked twice: once per module at the end of IR lowering, before any code
/// gen target is known, and once during linking, with the code gen target.
///
/// Slang 202c and later require a non-void function to return on every reachable path, so the
/// lowering-time check of a module written in those language versions reports an error for each
/// function the module defines. Earlier versions leave the decision to the target: the
/// lowering-time check only warns, and the link-time check additionally reports an error when the
/// target does not support missing returns. The link-time check emits no warnings, so a function
/// is not warned about twice.

/// Reports each `missingReturn` terminator left in a module at the end of IR lowering.
///
/// A terminator that lowering emitted for a function of this module is an error when
/// `isMissingReturnAnError` is true. Any other one is a warning, reported only when
/// `diagnoseWarnings` is true. The other ones are those of `[__unsafeForceInlineEarly]` functions
/// that prelinking cloned from imported modules; each of them was diagnosed under the language
/// version of its own module when that module was lowered.
void checkForMissingReturnsAfterLowering(
    IRModule* module,
    DiagnosticSink* sink,
    bool isMissingReturnAnError,
    bool diagnoseWarnings);

/// Reports an error for each `missingReturn` terminator left in a linked module, if `target`
/// does not allow missing returns.
void checkForMissingReturns(IRModule* module, DiagnosticSink* sink, CodeGenTarget target);

} // namespace Slang
