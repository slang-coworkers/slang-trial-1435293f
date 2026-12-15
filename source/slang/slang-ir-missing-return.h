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
/// Some code gen targets allow missing returns while some do not. The lowering-time check warns
/// about every missing return, and the link-time check additionally reports an error when the
/// target does not support missing returns. The link-time check emits no warnings, so a function
/// is not warned about twice.

/// Warns about each `missingReturn` terminator left in a module at the end of IR lowering.
void checkForMissingReturnsAfterLowering(IRModule* module, DiagnosticSink* sink);

/// Reports an error for each `missingReturn` terminator left in a linked module, if `target`
/// does not allow missing returns.
void checkForMissingReturns(IRModule* module, DiagnosticSink* sink, CodeGenTarget target);

} // namespace Slang
